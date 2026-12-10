import 'dart:async';

import 'package:jajan_meter/data/jajan_source.dart';
import 'package:jajan_meter/models/jajan.dart';
import 'package:jajan_meter/models/kategori.dart';
import 'package:jajan_meter/models/target_hemat.dart';
import 'package:jajan_meter/models/user_lencana.dart';

class FakeJajanSource implements JajanSource {
  List<Jajan> items = [];
  List<Kategori> categories = [
    Kategori(id: 'food', nama: 'Makan'),
    Kategori(id: 'coffee', nama: 'Kopi'),
    Kategori(id: 'transport', nama: 'Transport'),
    Kategori(id: 'other', nama: 'Lainnya'),
  ];
  Map<String, dynamic> profile = {
    'jatah_harian': 100000,
    'nama_panggilan': 'Vaka',
    'tema': 'terang',
  };
  final jajanEvents = StreamController<List<Jajan>>.broadcast();
  final categoryEvents = StreamController<List<Kategori>>.broadcast();
  final userEvents = StreamController<Map<String, dynamic>?>.broadcast();
  bool failRead = false, failWrite = false, failTargetWrite = false;
  int writes = 0, categoryWrites = 0, cancelled = 0;
  Completer<void>? holdWrite, holdCategory;
  @override
  Stream<List<Jajan>> streamJajan() => Stream.multi((sink) {
    final sub = jajanEvents.stream.listen(sink.add, onError: sink.addError);
    if (failRead) {
      sink.addError(StateError('read failure'));
    } else {
      sink.add(List.of(items));
    }
    sink.onCancel = () {
      cancelled++;
      return sub.cancel();
    };
  });
  @override
  Stream<List<Kategori>> streamKategori() => Stream.multi((sink) {
    final sub = categoryEvents.stream.listen(sink.add, onError: sink.addError);
    sink.add(List.of(categories));
    sink.onCancel = () {
      cancelled++;
      return sub.cancel();
    };
  });
  @override
  Stream<Map<String, dynamic>?> streamPengguna() => Stream.multi((sink) {
    final sub = userEvents.stream.listen(sink.add, onError: sink.addError);
    sink.add(Map.of(profile));
    sink.onCancel = () {
      cancelled++;
      return sub.cancel();
    };
  });
  void emit() => jajanEvents.add(List.of(items));
  void emitProfile() => userEvents.add(Map.of(profile));
  Future<void> _check() async {
    if (holdWrite != null) await holdWrite!.future;
    if (failWrite) throw StateError('write failure');
  }

  @override
  Future<String> tambahJajan(Jajan j) async {
    writes++;
    await _check();
    final id = 'new-$writes';
    items.add(
      Jajan(
        id: id,
        nominal: j.nominal,
        kategori: j.kategori,
        kategoriId: j.kategoriId,
        alasan: j.alasan,
        tanggal: j.tanggal,
        catatan: j.catatan,
      ),
    );
    emit();
    return id;
  }

  @override
  Future<void> ubahJajan(Jajan j) async {
    writes++;
    await _check();
    final i = items.indexWhere((old) => old.id == j.id);
    if (i < 0) throw StateError('missing');
    items[i] = j;
    emit();
  }

  @override
  Future<void> hapusJajan(String id) async {
    writes++;
    await _check();
    items.removeWhere((j) => j.id == id);
    emit();
  }

  @override
  Future<String> tambahKategori(String nama) async {
    categoryWrites++;
    if (holdCategory != null) await holdCategory!.future;
    final id = 'category-$categoryWrites';
    categories.add(Kategori(id: id, nama: nama));
    // Sengaja tidak emit: menguji cache ID sementara sebelum stream menyusul.
    return id;
  }

  @override
  Future<void> setJatahHarian(int nilai) async {
    await _check();
    profile['jatah_harian'] = nilai;
    profile['jatah_harian_diubah_pada'] = DateTime.now();
    emitProfile();
  }

  @override
  Future<void> setNamaPanggilan(String nama) async {
    await _check();
    profile['nama_panggilan'] = nama.trim();
    emitProfile();
  }

  List<UserLencana> badges = [];
  final badgeEvents = StreamController<List<UserLencana>>.broadcast();

  @override
  Stream<List<UserLencana>> streamUserLencana() => Stream.multi((sink) {
    final sub = badgeEvents.stream.listen(sink.add, onError: sink.addError);
    sink.add(List.of(badges));
    sink.onCancel = sub.cancel;
  });

  @override
  Future<void> setTema(String tema) async {
    await _check();
    profile['tema'] = tema;
    emitProfile();
  }

  @override
  Future<void> setAvatar(String avatarId) async {
    await _check();
    profile['avatar'] = avatarId;
    emitProfile();
  }

  @override
  Future<void> setTabunganOtomatisTerakhir(String kunciHari) async {
    await _check();
    profile['tabungan_otomatis_terakhir'] = kunciHari;
    emitProfile();
  }

  @override
  Future<void> simpanStreak({
    required int streakSekarang,
    required int streakTerbaik,
  }) async {
    profile['streak_sekarang'] = streakSekarang;
    profile['streak_terbaik'] = streakTerbaik;
  }

  @override
  Future<void> catatHariAktif(String tanggalKey) async {
    final existing = List<String>.from(
      (profile['hari_aktif'] as List?) ?? const [],
    );
    if (!existing.contains(tanggalKey)) {
      existing.add(tanggalKey);
      profile['hari_aktif'] = existing;
    }
  }

  @override
  Future<void> bukaLencana(String lencanaId) async {
    if (badges.any((b) => b.lencanaId == lencanaId)) return;
    badges.add(
      UserLencana(
        id: lencanaId,
        userId: 'test',
        lencanaId: lencanaId,
        diperolehPada: DateTime.now(),
      ),
    );
    badgeEvents.add(List.of(badges));
  }

  List<TargetHemat> targets = [];
  final targetEvents = StreamController<List<TargetHemat>>.broadcast();
  int _nextTarget = 0;

  @override
  Stream<List<TargetHemat>> streamTargetHemat() => Stream.multi((sink) {
    final sub = targetEvents.stream.listen(sink.add, onError: sink.addError);
    sink.add(List.of(targets));
    sink.onCancel = sub.cancel;
  });

  @override
  Future<String> tambahTargetHemat(TargetHemat value) async {
    await _check();
    final id = 'target-${++_nextTarget}';
    targets.add(value.copyWith(id: id, userId: 'test'));
    targetEvents.add(List.of(targets));
    return id;
  }

  @override
  Future<void> ubahTargetHemat(TargetHemat value) async {
    await _check();
    if (failTargetWrite) throw StateError('target write failure');
    final i = targets.indexWhere((t) => t.id == value.id);
    if (i < 0) throw StateError('missing');
    targets[i] = value;
    targetEvents.add(List.of(targets));
  }

  @override
  Future<void> hapusTargetHemat(String id) async {
    await _check();
    targets.removeWhere((t) => t.id == id);
    targetEvents.add(List.of(targets));
  }

  Future<void> dispose() async {
    await jajanEvents.close();
    await categoryEvents.close();
    await userEvents.close();
    await badgeEvents.close();
    await targetEvents.close();
  }
}
