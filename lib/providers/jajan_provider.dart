import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/jajan_source.dart';
import '../models/jajan.dart';
import '../models/kategori.dart';
import '../models/lencana.dart';
import '../models/target_hemat.dart';
import '../models/user_lencana.dart';
import '../utils/calculator.dart';
import '../utils/csv_jajan.dart';
import '../vaka_ui/formatters.dart';
import '../vaka_ui/widgets/jajan_avatar.dart';
import 'jajan_category.dart';

enum PeriodeJajan { hari, minggu, bulan }

DateTime tanggalLokal(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

String kunciHari(DateTime value) {
  final local = tanggalLokal(value);
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

/// State satu akun. Semua layar membaca stream yang sama; nilai uang tetap int.
/// Hari memakai zona lokal perangkat. Rentang [awal, akhir) menghindari dobel
/// hitung transaksi tepat tengah malam. Minggu dimulai pada Senin.
class JajanProvider extends ChangeNotifier {
  JajanProvider({
    required this._source,
    DateTime Function()? now,
    bool autoRefreshClock = true,
  }) : _now = now ?? DateTime.now {
    _hariIni = tanggalLokal(_now());
    _tanggalFilter = _hariIni;
    if (autoRefreshClock) {
      _timer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => refreshClock(),
      );
    }
  }

  final JajanSource _source;
  final DateTime Function() _now;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _ready = <String>{};
  final _loaded = <String>{};
  final _errors = <String, String>{};
  List<Jajan> _items = [];
  List<Kategori> _kategori = [];
  List<UserLencana> _userLencana = [];
  List<TargetHemat> _targets = [];
  Map<String, dynamic> _profil = {};
  final Map<String, Kategori> _createdCategories = {};
  final Set<String> _unlockRequested = {};
  int? _lastSyncedStreak;
  int? _lastSyncedBest;
  String? _lastCheckedInDay;
  Timer? _timer;
  bool _disposed = false;
  bool _tabunganOtomatisJalan = false;
  bool _targetsDimuat = false;
  HasilTabunganOtomatis? _hasilTabunganOtomatis;
  static final _kunciHariValid = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  bool _busy = false;
  int _generation = 0;
  String? _writeError;
  late DateTime _hariIni;
  late DateTime _tanggalFilter;
  bool _ikutiHariIni = true;
  PeriodeJajan _periode = PeriodeJajan.hari;
  String? _kategoriFilter;

  List<Jajan> get daftarJajan => List.unmodifiable(_items);
  List<Kategori> get kategori => List.unmodifiable(_kategori);
  List<TargetHemat> get daftarTargetHemat => List.unmodifiable(_targets);
  bool get isLoading => _ready.length < 3;
  bool get isSaving => _busy;
  bool get hasData => _loaded.contains('transaksi');
  bool get hasProfile => _loaded.contains('profil');
  bool get isReady => _loaded.length == 3;
  bool get isEmpty => hasData && _items.isEmpty;
  String? get error => _errors.isEmpty ? null : _errors.values.join('\n');
  String? get actionError => _writeError;
  DateTime get hariIni => _hariIni;
  DateTime get sekarang => _now().toLocal();

  String get namaPanggilan {
    final namaPanggilan = _profil['nama_panggilan'];
    if (namaPanggilan is String && namaPanggilan.trim().isNotEmpty) {
      return namaPanggilan.trim();
    }
    final nama = _profil['nama'];
    if (nama is String && nama.trim().isNotEmpty) {
      return nama.trim();
    }
    return 'teman jajan';
  }

  /// Id avatar profil; null bila belum memilih atau id tidak dikenal.
  String? get avatarId {
    final value = _profil['avatar'];
    return value is String && cariAvatar(value) != null ? value : null;
  }

  int get jatahHarian {
    final value = _profil['jatah_harian'];
    return value is num && value.isFinite && value > 0 ? value.toInt() : 0;
  }

  bool get hasBudget => jatahHarian > 0;
  ThemeMode get themeMode =>
      _profil['tema'] == 'gelap' ? ThemeMode.dark : ThemeMode.light;

  Map<String, dynamic> _row(Jajan jajan, {bool namaHari = false}) => {
    'nominal': jajan.nominal,
    'hari': namaHari
        ? const [
            'Senin',
            'Selasa',
            'Rabu',
            'Kamis',
            'Jumat',
            'Sabtu',
            'Minggu',
          ][jajan.tanggal.toLocal().weekday - 1]
        : kunciHari(jajan.tanggal),
    'kategori': jajan.kategori,
    'alasan': jajan.alasan,
  };

  List<Jajan> get jajanHariIni => List.unmodifiable(
    _items.where((j) => kunciHari(j.tanggal) == kunciHari(_hariIni)),
  );

  int get totalHariIni => JajanCalculator.hitungTotalHariIni(
    _items.map((j) => _row(j)).toList(),
    kunciHari(_hariIni),
  );

  int get sisaJatah =>
      JajanCalculator.hitungSisaJatah(jatahHarian, totalHariIni);

  double get persenTerpakai =>
      JajanCalculator.hitungPersenTerpakai(totalHariIni, jatahHarian);

  double get progresTerpakai => persenTerpakai / 100;

  double get persenSisa =>
      hasBudget ? (100 - persenTerpakai).clamp(0.0, 100.0) : 0;

  double get progresSisa => persenSisa / 100;

  bool get peringatanAktif =>
      JajanCalculator.isPeringatanAktif(sisaJatah, jatahHarian);

  String get statusTarget => hasBudget
      ? JajanCalculator.getStatusTarget(totalHariIni, jatahHarian)
      : 'Belum diatur';

  Map<String, int> get _totalPerTanggal {
    final map = <String, int>{};
    for (final j in _items) {
      final k = kunciHari(j.tanggal);
      map[k] = (map[k] ?? 0) + j.nominal;
    }
    return map;
  }

  int get _savedBestStreak {
    final raw = _profil['streak_terbaik'];
    return raw is num && raw.isFinite && raw > 0 ? raw.toInt() : 0;
  }

  Set<String> get _hariAktif {
    final raw = _profil['hari_aktif'];
    final set = <String>{kunciHari(_hariIni)};
    if (raw is List) {
      for (final item in raw) {
        if (item is String && item.isNotEmpty) {
          set.add(item);
        }
      }
    }
    return set;
  }

  HasilStreak get hasilStreak => JajanCalculator.hitungStreak(
    totalPerTanggal: _totalPerTanggal,
    jatahHarian: jatahHarian,
    hariIni: _hariIni,
    hariAktif: _hariAktif,
    tanggalAkunDibuat: parseFirestoreDate(_profil['dibuat_pada']),
    bestStreakTersimpan: _savedBestStreak,
  );

  int get currentStreak => hasilStreak.currentStreak;
  int get bestStreak => hasilStreak.bestStreak;
  bool get streakMenyala => hasilStreak.streakMenyala;
  bool get hariIniAman => hasilStreak.hariIniAman;
  List<Lencana> get daftarLencana => daftarLencanaDefault;
  List<UserLencana> get userLencana => List.unmodifiable(_userLencana);

  bool lencanaTerbuka(String lencanaId) =>
      _userLencana.any((b) => b.lencanaId == lencanaId) ||
      bestStreak >=
          (daftarLencanaDefault
                  .where((l) => l.id == lencanaId)
                  .firstOrNull
                  ?.syarat ??
              999999);

  DateTime? tanggalLencanaDiperoleh(String lencanaId) => _userLencana
      .where((b) => b.lencanaId == lencanaId)
      .firstOrNull
      ?.diperolehPada;

  Lencana? get lencanaBerikutnya {
    for (final l in daftarLencanaDefault) {
      if (!lencanaTerbuka(l.id)) return l;
    }
    return null;
  }

  PeriodeJajan get periode => _periode;
  DateTime get tanggalFilter => _tanggalFilter;
  String? get kategoriFilter => _kategoriFilter;

  DateTime get awalRentang => switch (_periode) {
    PeriodeJajan.hari => _tanggalFilter,
    PeriodeJajan.minggu => DateTime(
      _tanggalFilter.year,
      _tanggalFilter.month,
      _tanggalFilter.day - (_tanggalFilter.weekday - 1),
    ),
    PeriodeJajan.bulan => DateTime(_tanggalFilter.year, _tanggalFilter.month),
  };

  DateTime get akhirRentang => switch (_periode) {
    PeriodeJajan.hari => DateTime(
      awalRentang.year,
      awalRentang.month,
      awalRentang.day + 1,
    ),
    PeriodeJajan.minggu => DateTime(
      awalRentang.year,
      awalRentang.month,
      awalRentang.day + 7,
    ),
    PeriodeJajan.bulan => DateTime(awalRentang.year, awalRentang.month + 1),
  };

  List<Jajan> _rentang(DateTime start, DateTime end) => _items.where((j) {
    final waktu = j.tanggal.toLocal();
    return !waktu.isBefore(start) && waktu.isBefore(end);
  }).toList();

  List<Jajan> get transaksiTerfilter => List.unmodifiable(
    _rentang(awalRentang, akhirRentang).where(
      (j) =>
          _kategoriFilter == null ||
          kelompokKategori(j.kategori) == _kategoriFilter,
    ),
  );

  int get totalTerfilter =>
      transaksiTerfilter.fold(0, (total, j) => total + j.nominal);

  List<Jajan> get transaksiMingguIni {
    final start = DateTime(
      _hariIni.year,
      _hariIni.month,
      _hariIni.day - (_hariIni.weekday - 1),
    );
    return List.unmodifiable(
      _rentang(start, DateTime(start.year, start.month, start.day + 7)),
    );
  }

  Map<String, dynamic> get rekapMingguan => Map.unmodifiable(
    JajanCalculator.hitungRekapMingguan(
      transaksiMingguIni.map((j) => _row(j, namaHari: true)).toList(),
    ),
  );

  Map<String, int> get totalPerHariMingguIni {
    final start = DateTime(
      _hariIni.year,
      _hariIni.month,
      _hariIni.day - (_hariIni.weekday - 1),
    );
    return Map.unmodifiable({
      for (var i = 0; i < 7; i++)
        kunciHari(
          DateTime(start.year, start.month, start.day + i),
        ): JajanCalculator.hitungTotalHariIni(
          transaksiMingguIni.map((j) => _row(j)).toList(),
          kunciHari(DateTime(start.year, start.month, start.day + i)),
        ),
    });
  }

  Map<String, int> _kelompok(String Function(Jajan) key) {
    final hasil = <String, int>{};
    for (final j in transaksiMingguIni) {
      hasil.update(
        key(j),
        (value) => value + j.nominal,
        ifAbsent: () => j.nominal,
      );
    }
    return Map.unmodifiable(hasil);
  }

  Map<String, int> get totalPerKategoriMingguIni =>
      _kelompok((j) => j.kategori);

  Map<String, int> get totalPerAlasanMingguIni => _kelompok((j) => j.alasan);

  Jajan? cariJajan(String id) => _items.where((j) => j.id == id).firstOrNull;

  void setFilter({PeriodeJajan? periode, DateTime? tanggal}) {
    if (periode != null) _periode = periode;
    if (tanggal != null) {
      _tanggalFilter = tanggalLokal(tanggal);
      _ikutiHariIni = _tanggalFilter == _hariIni;
    }
    _notify();
  }

  void setKategoriFilter(String? value) {
    if (value != null && !labelKategori.containsKey(value)) return;
    _kategoriFilter = value;
    _notify();
  }

  void refreshClock() {
    final today = tanggalLokal(_now());
    if (today == _hariIni || _disposed) return;
    _hariIni = today;
    if (_ikutiHariIni) _tanggalFilter = today;
    _sinkronkanStreakDanLencana();
    _notify();
    unawaited(_jalankanTabunganOtomatis());
  }

  Future<void> mulai() async {
    if (_disposed) return;
    final generation = ++_generation;
    final old = List<StreamSubscription<dynamic>>.of(_subscriptions);
    _subscriptions.clear();
    _ready.clear();
    _errors.clear();
    _targetsDimuat = false;
    _notify();

    // Jangan menahan retry pada acknowledgement pembatalan stream jaringan.
    // Generation guard di semua callback mengabaikan event stream sebelumnya.
    for (final subscription in old) {
      unawaited(subscription.cancel());
    }

    if (_disposed || generation != _generation) return;

    void listen<T>(
      String name,
      Stream<T> Function() stream,
      void Function(T) data,
    ) {
      void failed(Object e) {
        if (_disposed || generation != _generation) return;
        _ready.add(name);
        _errors[name] = 'Gagal memuat $name. ${_pesanError(e)}';
        _notify();
      }

      try {
        _subscriptions.add(
          stream().listen((value) {
            if (_disposed || generation != _generation) return;
            data(value);
            _ready.add(name);
            _loaded.add(name);
            _errors.remove(name);
            _notify();
          }, onError: failed),
        );
      } catch (e) {
        failed(e);
      }
    }

    listen('transaksi', _source.streamJajan, (data) {
      _items = List<Jajan>.of(data)
        ..sort((a, b) {
          final date = b.tanggal.compareTo(a.tanggal);
          return date == 0 ? a.id.compareTo(b.id) : date;
        });
      _sinkronkanStreakDanLencana();
      Future.microtask(_jalankanTabunganOtomatis);
    });

    listen(
      'kategori',
      _source.streamKategori,
      (data) => _kategori = List.of(data),
    );

    listen('profil', _source.streamPengguna, (data) {
      _profil = Map.of(data ?? {});
      _sinkronkanStreakDanLencana();
      Future.microtask(_jalankanTabunganOtomatis);
    });

    try {
      _subscriptions.add(
        _source.streamUserLencana().listen((data) {
          if (_disposed || generation != _generation) return;
          _userLencana = List.of(data);
          _notify();
        }, onError: (_) {}),
      );
    } catch (_) {}

    try {
      _subscriptions.add(
        _source.streamTargetHemat().listen((data) {
          if (_disposed || generation != _generation) return;
          _targets = List<TargetHemat>.of(data)
            ..sort((a, b) => a.tenggat.compareTo(b.tenggat));
          _targetsDimuat = true;
          _notify();
          Future.microtask(_jalankanTabunganOtomatis);
        }, onError: (_) {}),
      );
    } catch (_) {}
  }

  void _sinkronkanStreakDanLencana() {
    if (_disposed || !hasData || !hasProfile || !hasBudget) return;

    final todayKey = kunciHari(_hariIni);
    final rawAktif = _profil['hari_aktif'];
    final sudahAktifDiProfil = rawAktif is List && rawAktif.contains(todayKey);
    if (!sudahAktifDiProfil && _lastCheckedInDay != todayKey) {
      _lastCheckedInDay = todayKey;
      _source.catatHariAktif(todayKey).ignore();
    }

    final hasil = hasilStreak;
    final profilStreak = (_profil['streak_sekarang'] as num?)?.toInt();
    final profilBest = (_profil['streak_terbaik'] as num?)?.toInt();

    if ((profilStreak != hasil.currentStreak ||
            profilBest != hasil.bestStreak) &&
        (_lastSyncedStreak != hasil.currentStreak ||
            _lastSyncedBest != hasil.bestStreak)) {
      _lastSyncedStreak = hasil.currentStreak;
      _lastSyncedBest = hasil.bestStreak;
      _source
          .simpanStreak(
            streakSekarang: hasil.currentStreak,
            streakTerbaik: hasil.bestStreak,
          )
          .ignore();
    }

    for (final lencana in daftarLencanaDefault) {
      final sudahDiStream = _userLencana.any((b) => b.lencanaId == lencana.id);
      if (!sudahDiStream &&
          hasil.bestStreak >= lencana.syarat &&
          _unlockRequested.add(lencana.id)) {
        _source.bukaLencana(lencana.id).ignore();
      }
    }
  }

  Future<void> cobaLagi() => mulai();

  Future<T?> _write<T>(Future<T> Function() action) async {
    if (_disposed || _busy) return null;
    _busy = true;
    _writeError = null;
    _notify();

    try {
      final result = await action();
      return _disposed ? null : result;
    } catch (e) {
      if (!_disposed) _writeError = _pesanError(e);
      return null;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<String?> simpanJajan({
    Jajan? original,
    required int nominal,
    required String kelompok,
    required String alasan,
    required DateTime tanggal,
    String? catatan,
  }) => _write(() async {
    if (!isReady) {
      throw const FormatException('Tunggu data akun selesai dimuat.');
    }

    if (nominal <= 0 || nominal > 999999999999) {
      throw const FormatException(
        'Isi nominal antara Rp1 dan Rp999.999.999.999.',
      );
    }

    if (alasan.trim().isEmpty) {
      throw const FormatException('Alasan jajan wajib diisi.');
    }

    if (!labelKategori.containsKey(kelompok)) {
      throw const FormatException('Pilih kategori jajan.');
    }

    if (original != null && cariJajan(original.id) == null) {
      throw const FormatException(
        'Transaksi ini sudah dihapus. Kembali ke Riwayat.',
      );
    }

    String? idKategori;
    String namaKategori;

    if (original != null && kelompokKategori(original.kategori) == kelompok) {
      // Termasuk kategori custom/legacy: edit nominal tidak merusak identitasnya.
      idKategori = original.kategoriId;
      namaKategori = original.kategori;
    } else {
      final canonical = labelKategori[kelompok]!;
      var existing = _kategori
          .where((k) => k.nama.trim().toLowerCase() == canonical.toLowerCase())
          .firstOrNull;

      existing ??= _kategori
          .where(
            (k) =>
                kelompok != 'lainnya' && kelompokKategori(k.nama) == kelompok,
          )
          .firstOrNull;

      existing ??= _createdCategories[kelompok];

      if (existing == null) {
        final id = await _source.tambahKategori(canonical);
        existing = Kategori(id: id, nama: canonical);
        _createdCategories[kelompok] = existing;
      }

      idKategori = existing.id;
      namaKategori = existing.nama;
    }

    if (_disposed) return '';

    final value = Jajan(
      id: original?.id ?? '',
      nominal: nominal,
      kategori: namaKategori,
      kategoriId: idKategori,
      alasan: alasan.trim(),
      tanggal: tanggal,
      catatan: catatan?.trim().isEmpty ?? true ? null : catatan!.trim(),
      dibuatPada: original?.dibuatPada,
    );

    if (original == null) return _source.tambahJajan(value);

    await _source.ubahJajan(value);
    return value.id;
  });

  Future<bool> hapusJajan(String id) async =>
      await _write(() async {
        if (id.isEmpty || cariJajan(id) == null) {
          throw const FormatException('Transaksi tidak ditemukan.');
        }
        await _source.hapusJajan(id);
        return true;
      }) ??
      false;

  String _kunciDuplikat(
    DateTime tanggal,
    int nominal,
    String kelompok,
    String alasan,
  ) {
    final t = tanggal.toLocal();
    return '${t.year}-${t.month}-${t.day} ${t.hour}:${t.minute}'
        '|$nominal|$kelompok|${alasan.trim().toLowerCase()}';
  }

  /// Menyimpan baris hasil [CsvJajan.parse] satu per satu. Baris yang sama
  /// persis (menit, nominal, kategori, alasan) dengan data yang sudah ada atau
  /// dengan baris sebelumnya dilewati agar impor ulang tidak menggandakan data.
  /// Berhenti pada kegagalan pertama dan melaporkan sisanya.
  Future<HasilImpor> imporJajan(List<BarisImporJajan> baris) async {
    final sudahAda = <String>{
      for (final j in _items)
        _kunciDuplikat(
          j.tanggal,
          j.nominal,
          kelompokKategori(j.kategori),
          j.alasan,
        ),
    };
    var ditambah = 0;
    var dilewati = 0;

    for (final b in baris) {
      if (_disposed) break;
      final kunci = _kunciDuplikat(
        b.tanggal,
        b.nominal,
        b.kelompok,
        b.alasan,
      );
      if (!sudahAda.add(kunci)) {
        dilewati++;
        continue;
      }
      final id = await simpanJajan(
        nominal: b.nominal,
        kelompok: b.kelompok,
        alasan: b.alasan,
        tanggal: b.tanggal,
        catatan: b.catatan,
      );
      if (id == null) {
        return HasilImpor(
          ditambah: ditambah,
          dilewati: dilewati,
          belumDiproses: baris.length - ditambah - dilewati,
          pesanError: _writeError ?? 'Impor berhenti sebelum semua baris tersimpan.',
        );
      }
      ditambah++;
    }
    return HasilImpor(ditambah: ditambah, dilewati: dilewati);
  }

  DateTime? _jatahDiubahLokal;

  DateTime? get tanggalUbahJatahTerakhir =>
      parseFirestoreDate(_profil['jatah_harian_diubah_pada']) ??
      _jatahDiubahLokal;

  bool get bolehUbahJatahHarian {
    if (jatahHarian <= 0) return true;
    final last = tanggalUbahJatahTerakhir;
    if (last == null) return true;
    final localLast = last.toLocal();
    return localLast.year != _hariIni.year || localLast.month != _hariIni.month;
  }

  DateTime? get tanggalBisaUbahJatahBerikutnya {
    if (bolehUbahJatahHarian) return null;
    final localLast = tanggalUbahJatahTerakhir!.toLocal();
    return DateTime(localLast.year, localLast.month + 1, 1);
  }

  Future<bool> setJatahHarian(int nilai) async =>
      await _write(() async {
        if (!bolehUbahJatahHarian) {
          throw FormatException(
            'Jatah harian hanya dapat diubah sebulan sekali. Bisa diubah lagi pada ${formatTanggal(tanggalBisaUbahJatahBerikutnya!)}.',
          );
        }
        if (nilai < 0 || nilai > 999999999999) {
          throw const FormatException('Jatah harus berupa rupiah yang valid.');
        }
        await _source.setJatahHarian(nilai);
        if (nilai > 0) {
          _jatahDiubahLokal = _hariIni;
        }
        _profil = {
          ..._profil,
          'jatah_harian': nilai,
          if (nilai > 0) 'jatah_harian_diubah_pada': _hariIni,
        };
        notifyListeners();
        return true;
      }) ??
      false;

  Future<bool> setNamaPanggilan(String nama) async =>
      await _write(() async {
        final value = nama.trim();

        if (value.isEmpty) {
          throw const FormatException('Nama panggilan tidak boleh kosong.');
        }

        if (value.length > 30) {
          throw const FormatException('Nama panggilan maksimal 30 karakter.');
        }

        await _source.setNamaPanggilan(value);
        return true;
      }) ??
      false;

  Future<bool> setAvatar(String id) async =>
      await _write(() async {
        if (cariAvatar(id) == null) {
          throw const FormatException('Avatar tidak dikenal.');
        }

        await _source.setAvatar(id);
        return true;
      }) ??
      false;

  Future<bool> setTema(bool gelap) async =>
      await _write(() async {
        await _source.setTema(gelap ? 'gelap' : 'terang');
        return true;
      }) ??
      false;

  Future<String?> simpanTargetHemat({
    TargetHemat? original,
    required String namaTarget,
    required int targetNominal,
    int nominalTerkumpul = 0,
    required DateTime tenggat,
  }) => _write(() async {
    final nama = namaTarget.trim();
    if (nama.isEmpty) {
      throw const FormatException('Nama target tidak boleh kosong.');
    }
    if (nama.length > 50) {
      throw const FormatException('Nama target maksimal 50 karakter.');
    }
    if (targetNominal <= 0 || targetNominal > 999999999999) {
      throw const FormatException(
        'Nominal target harus antara Rp1 dan Rp999.999.999.999.',
      );
    }
    if (nominalTerkumpul < 0 || nominalTerkumpul > 999999999999) {
      throw const FormatException('Nominal terkumpul tidak valid.');
    }

    final status = nominalTerkumpul >= targetNominal ? 'tercapai' : 'berjalan';
    final value = TargetHemat(
      id: original?.id ?? '',
      userId: original?.userId ?? '',
      namaTarget: nama,
      targetNominal: targetNominal,
      nominalTerkumpul: nominalTerkumpul,
      tenggat: tenggat,
      status: status,
    );

    if (original == null) {
      return _source.tambahTargetHemat(value);
    }
    await _source.ubahTargetHemat(value);
    return value.id;
  });

  Future<bool> tambahTabunganTarget(String id, int nominalTambah) async =>
      await _write(() async {
        if (nominalTambah <= 0) {
          throw const FormatException('Nominal tabungan harus lebih dari Rp0.');
        }
        final target = _targets.where((t) => t.id == id).firstOrNull;
        if (target == null) {
          throw const FormatException('Target hemat tidak ditemukan.');
        }
        final baru = target.nominalTerkumpul + nominalTambah;
        final status = baru >= target.targetNominal ? 'tercapai' : 'berjalan';
        await _source.ubahTargetHemat(
          target.copyWith(nominalTerkumpul: baru, status: status),
        );
        return true;
      }) ??
      false;

  /// Target yang menerima sisa jatah otomatis: target aktif dengan tenggat
  /// terdekat. Null bila belum ada target yang belum tercapai.
  TargetHemat? get targetTabunganOtomatis =>
      _targets.where((t) => !t.tercapai).firstOrNull;

  /// Sisa jatah hari ini yang akan masuk ke tabungan pukul 00.00.
  int get sisaJatahAkanDitabung =>
      hasBudget && hasData && sisaJatah > 0 ? sisaJatah : 0;

  /// Hasil penyelesaian otomatis terakhir pada sesi ini (null bila belum ada).
  HasilTabunganOtomatis? get hasilTabunganOtomatis => _hasilTabunganOtomatis;

  /// Sisa jatah hari-hari yang sudah lewat otomatis masuk ke target. Dipanggil
  /// tiap data berubah dan tiap hari berganti. Penanda `tabungan_otomatis_terakhir`
  /// di profil mencatat hari terakhir yang sudah diselesaikan, jadi satu hari
  /// tidak pernah ditabung dua kali. Bila aplikasi tidak dibuka saat tengah
  /// malam, hari yang terlewat (maksimal 7) diselesaikan saat dibuka kembali.
  /// Penanda ditulis lebih dulu: bila penulisan target gagal, penanda
  /// dikembalikan agar dicoba lagi, dan tidak pernah sampai menabung ganda.
  Future<void> _jalankanTabunganOtomatis() async {
    if (_disposed ||
        _tabunganOtomatisJalan ||
        !hasData ||
        !hasProfile ||
        !_targetsDimuat) {
      return;
    }
    final kemarinTanggal = DateTime(
      _hariIni.year,
      _hariIni.month,
      _hariIni.day - 1,
    );
    final kemarin = kunciHari(kemarinTanggal);
    final terakhir = _profil['tabungan_otomatis_terakhir'];

    _tabunganOtomatisJalan = true;
    try {
      if (terakhir is! String || !_kunciHariValid.hasMatch(terakhir)) {
        // Pertama kali: berlaku mulai malam ini, tanpa menabung hari lampau.
        await _source.setTabunganOtomatisTerakhir(kemarin);
        return;
      }
      if (terakhir.compareTo(kemarin) >= 0) return;

      final hari = <DateTime>[];
      for (var i = 6; i >= 0; i--) {
        final d = DateTime(
          kemarinTanggal.year,
          kemarinTanggal.month,
          kemarinTanggal.day - i,
        );
        if (kunciHari(d).compareTo(terakhir) > 0) hari.add(d);
      }

      var total = 0;
      if (hasBudget) {
        for (final d in hari) {
          final pakai = JajanCalculator.hitungTotalHariIni(
            _items.map((j) => _row(j)).toList(),
            kunciHari(d),
          );
          final sisa = jatahHarian - pakai;
          if (sisa > 0) total += sisa;
        }
      }

      final target = targetTabunganOtomatis;
      await _source.setTabunganOtomatisTerakhir(kemarin);
      if (total > 0 && target != null) {
        try {
          final baru = target.nominalTerkumpul + total;
          await _source.ubahTargetHemat(
            target.copyWith(
              nominalTerkumpul: baru,
              status: baru >= target.targetNominal ? 'tercapai' : 'berjalan',
            ),
          );
          _hasilTabunganOtomatis = HasilTabunganOtomatis(
            nominal: total,
            namaTarget: target.namaTarget,
            hari: hari.length,
          );
        } catch (_) {
          await _source.setTabunganOtomatisTerakhir(terakhir);
          rethrow;
        }
      }
    } catch (e) {
      if (!_disposed) _writeError = _pesanError(e);
    } finally {
      _tabunganOtomatisJalan = false;
      if (!_disposed) _notify();
    }
  }

  Future<bool> hapusTargetHemat(String id) async =>
      await _write(() async {
        if (id.isEmpty || !_targets.any((t) => t.id == id)) {
          throw const FormatException('Target hemat tidak ditemukan.');
        }
        await _source.hapusTargetHemat(id);
        return true;
      }) ??
      false;

  String _pesanError(Object e) {
    if (e is FormatException) return e.message;

    if (e is FirebaseException) {
      return switch (e.code) {
        'permission-denied' =>
          'Akses data ditolak. Hubungi pengelola aplikasi.',
        'unauthenticated' => 'Sesi berakhir. Silakan masuk kembali.',
        'unavailable' || 'deadline-exceeded' =>
          'Koneksi bermasalah. Periksa internet dan coba lagi.',
        _ => 'Data belum berhasil diproses. Coba lagi.',
      };
    }

    return 'Data belum berhasil diproses. Periksa koneksi atau masuk kembali.';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;
    _timer?.cancel();

    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }

    _subscriptions.clear();
    _items = [];
    _kategori = [];
    _userLencana = [];
    _targets = [];
    _profil = {};
    _createdCategories.clear();
    _unlockRequested.clear();
    super.dispose();
  }
}

/// Ringkasan penyelesaian tabungan otomatis, untuk ditampilkan di UI.
class HasilTabunganOtomatis {
  const HasilTabunganOtomatis({
    required this.nominal,
    required this.namaTarget,
    required this.hari,
  });

  final int nominal;
  final String namaTarget;
  final int hari;
}
