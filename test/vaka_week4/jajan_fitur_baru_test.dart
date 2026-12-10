import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_meter/models/jajan.dart';
import 'package:jajan_meter/models/target_hemat.dart';
import 'package:jajan_meter/providers/jajan_provider.dart';
import 'package:jajan_meter/utils/csv_jajan.dart';

import 'fake_jajan_source.dart';

Future<void> flush() => Future<void>.delayed(Duration.zero);

TargetHemat target(String id, {int target = 500000, int terkumpul = 0}) =>
    TargetHemat(
      id: id,
      namaTarget: 'Sepatu $id',
      targetNominal: target,
      nominalTerkumpul: terkumpul,
      tenggat: DateTime(2027, 1, 1),
    );

void main() {
  late FakeJajanSource source;
  late JajanProvider p;
  late DateTime sekarang;

  setUp(() {
    sekarang = DateTime(2026, 12, 9, 15);
    source = FakeJajanSource();
    p = JajanProvider(
      source: source,
      now: () => sekarang,
      autoRefreshClock: false,
    );
  });

  tearDown(() async {
    p.dispose();
    await source.dispose();
  });

  Future<void> load() async {
    await p.mulai();
    await flush();
  }

  group('tabungan otomatis sisa jatah', () {
    // Hari ini 9 Des 2026, jatah Rp100.000 (lihat FakeJajanSource.profile).
    Jajan belanja(String id, int nominal, DateTime waktu) => Jajan(
      id: id,
      nominal: nominal,
      kategori: 'Makan',
      kategoriId: 'food',
      alasan: 'Lapar',
      tanggal: waktu,
    );

    setUp(() {
      source.targets = [target('t1'), target('t2')];
    });

    test('pertama kali hanya menyalakan fitur, tidak menabung hari lampau', () async {
      source.profile.remove('tabungan_otomatis_terakhir');
      await load();
      await flush();

      expect(source.profile['tabungan_otomatis_terakhir'], '2026-12-08');
      expect(source.targets.every((t) => t.nominalTerkumpul == 0), isTrue);
    });

    test('hari berganti: sisa jatah kemarin masuk ke target tenggat terdekat', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-08';
      source.items = [belanja('a', 30000, DateTime(2026, 12, 9, 12))];
      await load();
      await flush();
      expect(source.targets.first.nominalTerkumpul, 0);

      sekarang = DateTime(2026, 12, 10, 0, 1);
      p.refreshClock();
      await flush();
      await flush();

      expect(source.targets.firstWhere((t) => t.id == 't1').nominalTerkumpul, 70000);
      expect(source.targets.firstWhere((t) => t.id == 't2').nominalTerkumpul, 0);
      expect(source.profile['tabungan_otomatis_terakhir'], '2026-12-09');
      expect(p.hasilTabunganOtomatis?.nominal, 70000);
      expect(p.hasilTabunganOtomatis?.namaTarget, 'Sepatu t1');
    });

    test('hari yang sama tidak pernah ditabung dua kali', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-08';
      await load();
      sekarang = DateTime(2026, 12, 10, 0, 1);
      p.refreshClock();
      await flush();
      await flush();
      final setelahPertama = source.targets.first.nominalTerkumpul;
      expect(setelahPertama, 100000);

      p.refreshClock();
      await p.mulai();
      await flush();
      await flush();

      expect(source.targets.first.nominalTerkumpul, setelahPertama);
    });

    test('aplikasi lama tidak dibuka: hari yang terlewat dijumlahkan', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-05';
      source.items = [belanja('a', 40000, DateTime(2026, 12, 7, 12))];
      sekarang = DateTime(2026, 12, 9, 8); // sisa 6, 7, 8 Des
      await load();
      await flush();
      await flush();

      // 6 Des: 100.000, 7 Des: 60.000, 8 Des: 100.000
      expect(source.targets.first.nominalTerkumpul, 260000);
      expect(source.profile['tabungan_otomatis_terakhir'], '2026-12-08');
      expect(p.hasilTabunganOtomatis?.hari, 3);
    });

    test('belanja melebihi jatah tidak mengurangi tabungan', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-08';
      source.items = [belanja('a', 150000, DateTime(2026, 12, 9, 12))];
      await load();
      sekarang = DateTime(2026, 12, 10, 0, 1);
      p.refreshClock();
      await flush();
      await flush();

      expect(source.targets.first.nominalTerkumpul, 0);
      expect(source.profile['tabungan_otomatis_terakhir'], '2026-12-09');
    });

    test('target ditandai tercapai dan target berikutnya dipakai besok', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-08';
      source.targets = [target('t1', target: 80000), target('t2')];
      await load();
      sekarang = DateTime(2026, 12, 10, 0, 1);
      p.refreshClock();
      await flush();
      await flush();

      expect(source.targets.firstWhere((t) => t.id == 't1').status, 'tercapai');
      expect(p.targetTabunganOtomatis?.id, 't2');
    });

    test('tanpa target: penanda maju, hari itu tidak dikejar nanti', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-08';
      source.targets = [];
      await load();
      sekarang = DateTime(2026, 12, 10, 0, 1);
      p.refreshClock();
      await flush();
      await flush();

      expect(source.profile['tabungan_otomatis_terakhir'], '2026-12-09');
      expect(p.hasilTabunganOtomatis, isNull);
    });

    test('gagal menulis target: penanda dikembalikan agar dicoba lagi', () async {
      source.profile['tabungan_otomatis_terakhir'] = '2026-12-08';
      await load();
      sekarang = DateTime(2026, 12, 10, 0, 1);
      // Penanda berhasil ditulis, penulisan target gagal.
      source.failTargetWrite = true;
      p.refreshClock();
      await flush();
      await flush();

      expect(source.targets.first.nominalTerkumpul, 0);
      expect(source.profile['tabungan_otomatis_terakhir'], '2026-12-08');

      source.failTargetWrite = false;
      p.refreshClock();
      await p.mulai();
      await flush();
      await flush();
      expect(source.targets.first.nominalTerkumpul, 100000);
    });
  });

  group('impor jajan', () {
    BarisImporJajan baris(int nominal, {String alasan = 'Lapar'}) =>
        BarisImporJajan(
          nominal: nominal,
          kelompok: 'makan',
          alasan: alasan,
          tanggal: DateTime(2026, 12, 9, 12, 15),
        );

    test('menyimpan baris baru dan melewati duplikat', () async {
      source.items = [
        Jajan(
          id: 'ada',
          nominal: 20000,
          kategori: 'Makan',
          kategoriId: 'food',
          alasan: 'lapar',
          tanggal: DateTime(2026, 12, 9, 12, 15),
        ),
      ];
      await load();

      final hasil = await p.imporJajan([
        baris(20000), // sama dengan data yang sudah ada (alasan tak peka huruf)
        baris(15000),
        baris(15000), // duplikat di dalam berkas yang sama
        baris(5000, alasan: 'Haus'),
      ]);
      await flush();

      expect(hasil.ditambah, 2);
      expect(hasil.dilewati, 2);
      expect(hasil.berhenti, isFalse);
      expect(p.daftarJajan, hasLength(3));
    });

    test('impor ulang berkas yang sama tidak menggandakan data', () async {
      await load();
      final data = [baris(1000), baris(2000, alasan: 'Haus')];

      final pertama = await p.imporJajan(data);
      await flush();
      final kedua = await p.imporJajan(data);
      await flush();

      expect(pertama.ditambah, 2);
      expect(kedua.ditambah, 0);
      expect(kedua.dilewati, 2);
      expect(p.daftarJajan, hasLength(2));
    });

    test('berhenti dan melaporkan sisa bila penyimpanan gagal', () async {
      await load();
      source.failWrite = true;

      final hasil = await p.imporJajan([baris(1000), baris(2000, alasan: 'B')]);

      expect(hasil.berhenti, isTrue);
      expect(hasil.ditambah, 0);
      expect(hasil.belumDiproses, 2);
    });
  });

  group('avatar', () {
    test('menyimpan avatar yang dikenal', () async {
      await load();
      expect(p.avatarId, isNull);

      expect(await p.setAvatar('jambul'), isTrue);
      await flush();

      expect(p.avatarId, 'jambul');
    });

    test('menolak id avatar yang tidak dikenal', () async {
      await load();

      expect(await p.setAvatar('tidak-ada'), isFalse);
      expect(p.avatarId, isNull);
      expect(source.profile.containsKey('avatar'), isFalse);
    });

    test('id avatar tersimpan yang tidak dikenal diperlakukan sebagai kosong', () async {
      source.profile['avatar'] = 'sudah-dihapus';
      await load();
      expect(p.avatarId, isNull);
    });
  });
}
