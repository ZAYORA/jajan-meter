import 'dart:async';

import '../data/jajan_source.dart';
import '../models/jajan.dart';
import '../models/kategori.dart';
import '../models/target_hemat.dart';
import '../models/user_lencana.dart';

/// Hanya dipakai entrypoint demo dan tes. Tidak terhubung ke Firebase.
class DemoJajanSource implements JajanSource {
  DemoJajanSource({DateTime? date, String nama = 'Vaka', bool gelap = false}) {
    final day = date ?? DateTime.now();

    _profile = {
      'jatah_harian': 100000,
      'nama_panggilan': nama,
      'tema': gelap ? 'gelap' : 'terang',
    };

    _items = [
      Jajan(
        id: 'demo-makan',
        nominal: 20000,
        kategori: 'Makan',
        kategoriId: 'demo-cat-makan',
        alasan: 'Lapar',
        tanggal: DateTime(day.year, day.month, day.day, 12, 15),
        catatan: 'Nasi Ayam',
      ),
      Jajan(
        id: 'demo-kopi',
        nominal: 25000,
        kategori: 'Kopi',
        kategoriId: 'demo-cat-kopi',
        alasan: 'Teman belajar',
        tanggal: DateTime(day.year, day.month, day.day, 10, 30),
        catatan: 'Kopi Susu',
      ),
      Jajan(
        id: 'demo-transport',
        nominal: 10000,
        kategori: 'Transport',
        kategoriId: 'demo-cat-transport',
        alasan: 'Ke kampus',
        tanggal: DateTime(day.year, day.month, day.day, 7, 45),
        catatan: 'Ojek ke Kampus',
      ),
    ];

    _categories = [
      for (final entry in {
        'makan': 'Makan',
        'kopi': 'Kopi',
        'transport': 'Transport',
        'lainnya': 'Lainnya',
      }.entries)
        Kategori(id: 'demo-cat-${entry.key}', nama: entry.value),
    ];
  }

  late List<Jajan> _items;
  late List<Kategori> _categories;
  late Map<String, dynamic> _profile;
  final List<UserLencana> _unlockedBadges = [];
  late final List<TargetHemat> _targets = [
    TargetHemat(
      id: 'demo-target-1',
      userId: 'demo',
      namaTarget: 'Sepatu Olahraga',
      targetNominal: 350000,
      nominalTerkumpul: 120000,
      tenggat: DateTime.now().add(const Duration(days: 21)),
      status: 'berjalan',
    ),
  ];

  final _jajanEvents = StreamController<List<Jajan>>.broadcast();
  final _categoryEvents = StreamController<List<Kategori>>.broadcast();
  final _userEvents = StreamController<Map<String, dynamic>?>.broadcast();
  final _badgeEvents = StreamController<List<UserLencana>>.broadcast();
  final _targetEvents = StreamController<List<TargetHemat>>.broadcast();

  int _next = 0;

  @override
  Stream<List<Jajan>> streamJajan() => Stream.multi((controller) {
    final sub = _jajanEvents.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.add(List.of(_items));
    controller.onCancel = sub.cancel;
  });

  @override
  Stream<List<Kategori>> streamKategori() => Stream.multi((controller) {
    final sub = _categoryEvents.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.add(List.of(_categories));
    controller.onCancel = sub.cancel;
  });

  @override
  Stream<Map<String, dynamic>?> streamPengguna() => Stream.multi((controller) {
    final sub = _userEvents.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.add(Map.of(_profile));
    controller.onCancel = sub.cancel;
  });

  @override
  Stream<List<UserLencana>> streamUserLencana() => Stream.multi((controller) {
    final sub = _badgeEvents.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.add(List.of(_unlockedBadges));
    controller.onCancel = sub.cancel;
  });

  @override
  Stream<List<TargetHemat>> streamTargetHemat() => Stream.multi((controller) {
    final sub = _targetEvents.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.add(List.of(_targets));
    controller.onCancel = sub.cancel;
  });

  @override
  Future<String> tambahJajan(Jajan value) async {
    final id = 'demo-added-${++_next}';

    _items.add(
      Jajan(
        id: id,
        nominal: value.nominal,
        kategori: value.kategori,
        kategoriId: value.kategoriId,
        alasan: value.alasan,
        tanggal: value.tanggal,
        catatan: value.catatan,
      ),
    );

    _jajanEvents.add(List.of(_items));
    return id;
  }

  @override
  Future<void> ubahJajan(Jajan value) async {
    final i = _items.indexWhere((j) => j.id == value.id);

    if (i < 0) {
      throw StateError('Transaksi tidak ditemukan.');
    }

    _items[i] = value;
    _jajanEvents.add(List.of(_items));
  }

  @override
  Future<void> hapusJajan(String id) async {
    _items.removeWhere((j) => j.id == id);
    _jajanEvents.add(List.of(_items));
  }

  @override
  Future<String> tambahKategori(String nama) async {
    final id = 'demo-cat-${++_next}';

    _categories.add(Kategori(id: id, nama: nama));

    _categoryEvents.add(List.of(_categories));
    return id;
  }

  @override
  Future<void> setJatahHarian(int nilai) async {
    _profile['jatah_harian'] = nilai;
    _profile['jatah_harian_diubah_pada'] = DateTime.now();
    _userEvents.add(Map.of(_profile));
  }

  @override
  Future<void> setNamaPanggilan(String nama) async {
    _profile['nama_panggilan'] = nama.trim();
    _userEvents.add(Map.of(_profile));
  }

  @override
  Future<void> setTema(String tema) async {
    _profile['tema'] = tema;
    _userEvents.add(Map.of(_profile));
  }

  @override
  Future<void> setAvatar(String avatarId) async {
    _profile['avatar'] = avatarId;
    _userEvents.add(Map.of(_profile));
  }

  @override
  Future<void> setTabunganOtomatisTerakhir(String kunciHari) async {
    _profile['tabungan_otomatis_terakhir'] = kunciHari;
    _userEvents.add(Map.of(_profile));
  }

  @override
  Future<void> simpanStreak({
    required int streakSekarang,
    required int streakTerbaik,
  }) async {
    _profile['streak_sekarang'] = streakSekarang;
    _profile['streak_terbaik'] = streakTerbaik;
    _userEvents.add(Map.of(_profile));
  }

  @override
  Future<void> catatHariAktif(String tanggalKey) async {
    final existing = List<String>.from(
      (_profile['hari_aktif'] as List?) ?? const [],
    );
    if (!existing.contains(tanggalKey)) {
      existing.add(tanggalKey);
      _profile['hari_aktif'] = existing;
      _userEvents.add(Map.of(_profile));
    }
  }

  @override
  Future<void> bukaLencana(String lencanaId) async {
    if (_unlockedBadges.any((b) => b.lencanaId == lencanaId)) return;
    _unlockedBadges.add(
      UserLencana(
        id: lencanaId,
        userId: 'demo',
        lencanaId: lencanaId,
        diperolehPada: DateTime.now(),
      ),
    );
    _badgeEvents.add(List.of(_unlockedBadges));
  }

  @override
  Future<String> tambahTargetHemat(TargetHemat value) async {
    final id = 'demo-target-${++_next}';
    _targets.add(value.copyWith(id: id, userId: 'demo'));
    _targetEvents.add(List.of(_targets));
    return id;
  }

  @override
  Future<void> ubahTargetHemat(TargetHemat value) async {
    final i = _targets.indexWhere((t) => t.id == value.id);
    if (i < 0) throw StateError('Target tidak ditemukan.');
    _targets[i] = value;
    _targetEvents.add(List.of(_targets));
  }

  @override
  Future<void> hapusTargetHemat(String id) async {
    _targets.removeWhere((t) => t.id == id);
    _targetEvents.add(List.of(_targets));
  }

  Future<void> dispose() async {
    await _jajanEvents.close();
    await _categoryEvents.close();
    await _userEvents.close();
    await _badgeEvents.close();
    await _targetEvents.close();
  }
}
