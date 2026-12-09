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

  group('tabung sisa jatah', () {
    setUp(() {
      source.items = [
        Jajan(
          id: 'a',
          nominal: 30000,
          kategori: 'Makan',
          kategoriId: 'food',
          alasan: 'Lapar',
          tanggal: DateTime(2026, 12, 9, 12),
        ),
      ];
      source.targets = [target('t1'), target('t2')];
    });

    test('menabung seluruh sisa jatah hari ini ke target yang dipilih', () async {
      await load();
      expect(p.sisaJatahBisaDitabung, 70000);
      expect(p.sisaHariIniSudahDitabung, isFalse);

      expect(await p.tabungSisaJatah('t1'), isTrue);
      await flush();

      final t1 = source.targets.firstWhere((t) => t.id == 't1');
      expect(t1.nominalTerkumpul, 70000);
      expect(t1.sisaDitabung, 70000);
      expect(t1.sisaDitabungTanggal, '2026-12-09');
      expect(source.targets.firstWhere((t) => t.id == 't2').nominalTerkumpul, 0);
      expect(p.sisaHariIniSudahDitabung, isTrue);
      expect(p.targetSisaHariIni?.id, 't1');
    });

    test('hanya sekali per hari, bahkan ke target lain', () async {
      await load();
      expect(await p.tabungSisaJatah('t1'), isTrue);
      await flush();

      expect(await p.tabungSisaJatah('t2'), isFalse);
      expect(p.actionError, contains('sudah ditabung'));
      expect(source.targets.firstWhere((t) => t.id == 't2').nominalTerkumpul, 0);
    });

    test('kembali bisa ditabung setelah tengah malam', () async {
      await load();
      expect(await p.tabungSisaJatah('t1'), isTrue);
      await flush();
      expect(p.sisaHariIniSudahDitabung, isTrue);

      sekarang = DateTime(2026, 12, 10, 0, 1);
      p.refreshClock();

      expect(p.sisaHariIniSudahDitabung, isFalse);
      expect(p.sisaJatahBisaDitabung, 100000);
      expect(await p.tabungSisaJatah('t1'), isTrue);
      await flush();
      expect(
        source.targets.firstWhere((t) => t.id == 't1').nominalTerkumpul,
        170000,
      );
    });

    test('target ditandai tercapai bila terpenuhi', () async {
      source.targets = [target('t1', target: 50000, terkumpul: 10000)];
      await load();

      expect(await p.tabungSisaJatah('t1'), isTrue);
      await flush();

      final t1 = source.targets.single;
      expect(t1.status, 'tercapai');
      expect(await p.tabungSisaJatah('t1'), isFalse);
    });

    test('ditolak bila sisa jatah habis atau jatah belum diatur', () async {
      source.items.add(
        Jajan(
          id: 'b',
          nominal: 80000,
          kategori: 'Kopi',
          kategoriId: 'coffee',
          alasan: 'Ngantuk',
          tanggal: DateTime(2026, 12, 9, 13),
        ),
      );
      await load();
      expect(p.sisaJatahBisaDitabung, 0);
      expect(await p.tabungSisaJatah('t1'), isFalse);
      expect(p.actionError, contains('Tidak ada sisa jatah'));
      expect(source.targets.first.nominalTerkumpul, 0);

      source.profile['jatah_harian'] = 0;
      source.emitProfile();
      await flush();
      expect(await p.tabungSisaJatah('t1'), isFalse);
      expect(p.actionError, contains('jatah harian'));
    });

    test('mengedit target tidak menghapus penanda tabungan hari ini', () async {
      await load();
      expect(await p.tabungSisaJatah('t1'), isTrue);
      await flush();

      final asli = p.daftarTargetHemat.firstWhere((t) => t.id == 't1');
      await p.simpanTargetHemat(
        original: asli,
        namaTarget: 'Sepatu baru',
        targetNominal: 600000,
        nominalTerkumpul: asli.nominalTerkumpul,
        tenggat: asli.tenggat,
      );
      await flush();

      expect(p.sisaHariIniSudahDitabung, isTrue);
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

      expect(await p.setAvatar('kucing'), isTrue);
      await flush();

      expect(p.avatarId, 'kucing');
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
