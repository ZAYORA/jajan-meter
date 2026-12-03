// lib/utils/calculator.dart

class JajanCalculator {
  /// 1. Menghitung Total Pengeluaran Hari Ini
  static int hitungTotalHariIni(List listJajan, String hariIni) {
    int total = 0;
    for (var item in listJajan) {
      if (item is Map && item['hari'] == hariIni) {
        total += (item['nominal'] as num?)?.toInt() ?? 0;
      }
    }
    return total;
  }

  /// 2. Menghitung Sisa Jatah Harian
  static int hitungSisaJatah(int jatahHarian, int totalHariIni) {
    return jatahHarian - totalHariIni;
  }

  /// 3. Menghitung Persentase Terpakai (Maksimal 100%)
  static double hitungPersenTerpakai(int totalHariIni, int jatahHarian) {
    if (jatahHarian <= 0) return 0.0;
    double persen = (totalHariIni / jatahHarian) * 100;
    return persen > 100 ? 100.0 : persen;
  }

  /// 4. Peringatan Aktif jika sisa jatah <= 20% dari jatah harian
  static bool isPeringatanAktif(int sisaJatah, int jatahHarian) {
    if (jatahHarian <= 0) return false;
    return (sisaJatah / jatahHarian) <= 0.20;
  }

  /// 5. Status Target (Tercapai atau Terlampaui)
  static String getStatusTarget(int totalHariIni, int jatahHarian) {
    return totalHariIni <= jatahHarian ? "Tercapai" : "Terlampaui";
  }

  /// 6. Menghitung Rekap Mingguan (Sesuai Proposal Tabel 3.10)
  static Map<String, dynamic> hitungRekapMingguan(List listJajanMingguIni) {
    if (listJajanMingguIni.isEmpty) {
      return {
        'total': 0,
        'hariTerboros': '-',
        'kategoriTerbanyak': '-',
        'alasanTerbanyak': '-',
      };
    }

    int total = 0;
    Map<String, int> totalPerHari = {};
    Map<String, int> totalPerKategori = {};
    Map<String, int> totalPerAlasan = {};

    for (var jajan in listJajanMingguIni) {
      if (jajan is Map) {
        int nominal = (jajan['nominal'] as num?)?.toInt() ?? 0;
        String hari = jajan['hari'] as String? ?? '-';
        String kategori = jajan['kategori'] as String? ?? '-';
        String alasan = jajan['alasan'] as String? ?? '';

        total += nominal;
        totalPerHari[hari] = (totalPerHari[hari] ?? 0) + nominal;
        totalPerKategori[kategori] =
            (totalPerKategori[kategori] ?? 0) + nominal;

        if (alasan.isNotEmpty) {
          totalPerAlasan[alasan] = (totalPerAlasan[alasan] ?? 0) + nominal;
        }
      }
    }

    String hariTerboros = totalPerHari.isNotEmpty
        ? totalPerHari.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : '-';

    String kategoriTerbanyak = totalPerKategori.isNotEmpty
        ? totalPerKategori.entries
              .reduce((a, b) => a.value > b.value ? a : b)
              .key
        : '-';

    String alasanTerbanyak = totalPerAlasan.isNotEmpty
        ? totalPerAlasan.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : '-';

    return {
      'total': total,
      'hariTerboros': hariTerboros,
      'kategoriTerbanyak': kategoriTerbanyak,
      'alasanTerbanyak': alasanTerbanyak,
    };
  }

  /// 7. Menghitung Streak Konsistensi Hemat Harian.
  ///
  /// Aturan:
  /// - Jatah harian harus > 0 agar streak aktif.
  /// - Hari dihitung berhasil jika pengguna aktif pada hari tersebut
  ///   (membuka aplikasi / tercatat di `hariAktif` ATAU ada transaksi di
  ///   `totalPerTanggal`) DAN total pengeluaran hari itu <= `jatahHarian`.
  /// - Jika pengguna tidak membuka aplikasi / tidak ada aktivitas pada suatu
  ///   hari, atau pengeluaran > `jatahHarian`, streak mati (menjadi 0).
  /// - Jika keesokan harinya pengguna membuka aplikasi dan pengeluaran <=
  ///   `jatahHarian`, streak menyala kembali mulai dari 1.
  static HasilStreak hitungStreak({
    required Map<String, int> totalPerTanggal,
    required int jatahHarian,
    required DateTime hariIni,
    Set<String> hariAktif = const {},
    DateTime? tanggalAkunDibuat,
    int bestStreakTersimpan = 0,
  }) {
    final today = DateTime(hariIni.year, hariIni.month, hariIni.day);
    final keyToday = _kunciTanggal(today);
    final totalHariIni = totalPerTanggal[keyToday] ?? 0;

    if (jatahHarian <= 0) {
      return HasilStreak(
        currentStreak: 0,
        bestStreak: bestStreakTersimpan,
        streakMenyala: false,
        hariIniAman: false,
      );
    }

    DateTime start = today;
    if (tanggalAkunDibuat != null) {
      final created = DateTime(
        tanggalAkunDibuat.year,
        tanggalAkunDibuat.month,
        tanggalAkunDibuat.day,
      );
      if (created.isBefore(start)) start = created;
    }

    for (final key in [...totalPerTanggal.keys, ...hariAktif]) {
      final parsed = _parseKunciTanggal(key);
      if (parsed != null && parsed.isBefore(start)) {
        start = parsed;
      }
    }

    // Batasi rentang maksimal agar tetap ringan pada data historis ekstrem.
    final earliestAllowed = DateTime(today.year - 10, today.month, today.day);
    if (start.isBefore(earliestAllowed)) {
      start = earliestAllowed;
    }

    var running = 0;
    var best = bestStreakTersimpan;

    for (
      var d = start;
      !d.isAfter(today);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      final key = _kunciTanggal(d);
      final aktif =
          hariAktif.contains(key) || totalPerTanggal.containsKey(key);
      final total = totalPerTanggal[key] ?? 0;
      if (aktif && total <= jatahHarian) {
        running++;
        if (running > best) best = running;
      } else {
        running = 0;
      }
    }

    final hariIniAktif =
        hariAktif.contains(keyToday) || totalPerTanggal.containsKey(keyToday);

    return HasilStreak(
      currentStreak: running,
      bestStreak: best,
      streakMenyala: running > 0,
      hariIniAman: hariIniAktif && totalHariIni <= jatahHarian,
    );
  }

  static String _kunciTanggal(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parseKunciTanggal(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }
}

class HasilStreak {
  const HasilStreak({
    required this.currentStreak,
    required this.bestStreak,
    required this.streakMenyala,
    required this.hariIniAman,
  });

  final int currentStreak;
  final int bestStreak;
  final bool streakMenyala;
  final bool hariIniAman;
}
