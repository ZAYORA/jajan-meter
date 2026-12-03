import 'package:flutter_test/flutter_test.dart';
// Sesuaikan nama package 'jajan_meter' dengan nama project kamu jika berbeda
import 'package:jajan_meter/utils/calculator.dart';

void main() {
  group('Pengujian JajanCalculator sesuai Proposal', () {
    final jatahHarian = 50000;

    final mockDataMingguan = [
      {
        'nominal': 15000,
        'kategori': 'Kopi/minum',
        'alasan': 'Stres',
        'hari': 'Senin',
      },
      {
        'nominal': 25000,
        'kategori': 'Makan berat',
        'alasan': 'Lapar',
        'hari': 'Selasa',
      },
      {
        'nominal': 15000,
        'kategori': 'Kopi/minum',
        'alasan': 'Stres',
        'hari': 'Rabu',
      },
      {
        'nominal': 18000,
        'kategori': 'Makan berat',
        'alasan': 'Lapar',
        'hari': 'Rabu',
      },
      {
        'nominal': 12000,
        'kategori': 'Camilan',
        'alasan': 'Ikut teman',
        'hari': 'Kamis',
      },
      {
        'nominal': 20000,
        'kategori': 'Makan berat',
        'alasan': 'Lapar',
        'hari': 'Jumat',
      },
      {
        'nominal': 18000,
        'kategori': 'Makan berat',
        'alasan': 'Hadiah',
        'hari': 'Sabtu',
      },
      {
        'nominal': 12000,
        'kategori': 'Transport',
        'alasan': '',
        'hari': 'Minggu',
      },
    ];

    test('Validasi Rekap Mingguan (Total 135rb, Rabu, Makan berat, Lapar)', () {
      final rekap = JajanCalculator.hitungRekapMingguan(mockDataMingguan);

      expect(rekap['total'], 135000);
      expect(rekap['hariTerboros'], 'Rabu');
      expect(rekap['kategoriTerbanyak'], 'Makan berat');
      expect(rekap['alasanTerbanyak'], 'Lapar');
    });

    test('Validasi Peringatan Sisa Jatah <= 20%', () {
      expect(JajanCalculator.isPeringatanAktif(10000, jatahHarian), true);
      expect(JajanCalculator.isPeringatanAktif(17000, jatahHarian), false);
    });
  });

  group('Pengujian Streak JajanCalculator', () {
    test('Streak menyala berurutan jika pengeluaran <= jatah harian', () {
      final hasil = JajanCalculator.hitungStreak(
        totalPerTanggal: {
          '2026-11-01': 30000,
          '2026-11-02': 50000,
          '2026-11-03': 20000,
        },
        jatahHarian: 50000,
        hariIni: DateTime(2026, 11, 3),
      );

      expect(hasil.currentStreak, 3);
      expect(hasil.bestStreak, 3);
      expect(hasil.streakMenyala, isTrue);
      expect(hasil.hariIniAman, isTrue);
    });

    test('Streak mati (0) ketika hari ini melebihi jatah harian', () {
      final hasil = JajanCalculator.hitungStreak(
        totalPerTanggal: {
          '2026-11-01': 30000,
          '2026-11-02': 40000,
          '2026-11-03': 75000,
        },
        jatahHarian: 50000,
        hariIni: DateTime(2026, 11, 3),
      );

      expect(hasil.currentStreak, 0);
      expect(hasil.bestStreak, 2);
      expect(hasil.streakMenyala, isFalse);
      expect(hasil.hariIniAman, isFalse);
    });

    test('Streak yang mati kembali ke 1 lagi saat hari berikutnya memenuhi syarat', () {
      final hasil = JajanCalculator.hitungStreak(
        totalPerTanggal: {
          '2026-11-01': 30000,
          '2026-11-02': 40000,
          '2026-11-03': 75000, // Mati di hari ke-3
          '2026-11-04': 25000, // Memenuhi syarat lagi di hari ke-4
        },
        jatahHarian: 50000,
        hariIni: DateTime(2026, 11, 4),
      );

      expect(hasil.currentStreak, 1);
      expect(hasil.bestStreak, 2);
      expect(hasil.streakMenyala, isTrue);
      expect(hasil.hariIniAman, isTrue);
    });

    test('Streak putus jika tidak membuka aplikasi dan tidak mencatat transaksi, lalu kembali ke 1 saat buka lagi', () {
      final hasil = JajanCalculator.hitungStreak(
        totalPerTanggal: {
          '2026-11-01': 30000,
          // 2026-11-02 tidak buka aplikasi dan tidak ada transaksi -> putus
        },
        hariAktif: {
          '2026-11-01',
          // 2026-11-02 tidak ada di hariAktif
          '2026-11-03', // Hari ini buka aplikasi (meski Rp0 jajan)
        },
        jatahHarian: 50000,
        hariIni: DateTime(2026, 11, 3),
      );

      expect(hasil.currentStreak, 1);
      expect(hasil.bestStreak, 1);
      expect(hasil.streakMenyala, isTrue);
      expect(hasil.hariIniAman, isTrue);
    });
  });
}
