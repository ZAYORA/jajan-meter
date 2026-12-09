import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_meter/models/jajan.dart';
import 'package:jajan_meter/utils/csv_jajan.dart';

Jajan _jajan({
  int nominal = 20000,
  String kategori = 'Makan',
  String alasan = 'Lapar',
  String? catatan,
  DateTime? tanggal,
}) => Jajan(
  id: 'x',
  nominal: nominal,
  kategori: kategori,
  alasan: alasan,
  catatan: catatan,
  tanggal: tanggal ?? DateTime(2026, 12, 9, 12, 15),
);

void main() {
  group('CsvJajan.encode', () {
    test('menulis baris judul lalu data terurut dari yang terlama', () {
      final csv = CsvJajan.encode([
        _jajan(nominal: 5000, tanggal: DateTime(2026, 12, 10, 8, 0)),
        _jajan(nominal: 20000, catatan: 'Nasi ayam'),
      ]);
      expect(csv.split('\n'), [
        'tanggal,nominal,kategori,alasan,catatan',
        '2026-12-09 12:15,20000,Makan,Lapar,Nasi ayam',
        '2026-12-10 08:00,5000,Makan,Lapar,',
      ]);
    });

    test('memberi tanda kutip pada koma, kutip, dan baris baru', () {
      final csv = CsvJajan.encode([
        _jajan(alasan: 'Lapar, banget', catatan: 'Kata "enak"\nlagi'),
      ]);
      expect(
        csv.split('\n').skip(1).join('\n'),
        '2026-12-09 12:15,20000,Makan,"Lapar, banget","Kata ""enak""\nlagi"',
      );
    });
  });

  group('CsvJajan.parse', () {
    test('hasil encode bisa dibaca kembali tanpa perubahan', () {
      final asli = [
        _jajan(alasan: 'Lapar, banget', catatan: 'Kata "enak"\nlagi'),
        _jajan(
          nominal: 12500,
          kategori: 'Kopi',
          alasan: 'Ngantuk',
          tanggal: DateTime(2026, 12, 11, 9, 30),
        ),
      ];
      final hasil = CsvJajan.parse(CsvJajan.encode(asli));

      expect(hasil.galat, isEmpty);
      expect(hasil.baris, hasLength(2));
      expect(hasil.baris[0].nominal, 20000);
      expect(hasil.baris[0].kelompok, 'makan');
      expect(hasil.baris[0].alasan, 'Lapar, banget');
      expect(hasil.baris[0].catatan, 'Kata "enak"\nlagi');
      expect(hasil.baris[0].tanggal, DateTime(2026, 12, 9, 12, 15));
      expect(hasil.baris[1].kelompok, 'kopi');
      expect(hasil.baris[1].catatan, isNull);
    });

    test('menerima CRLF, BOM, urutan kolom bebas, dan format rupiah', () {
      const csv =
          '﻿alasan,Nominal,tanggal,kategori\r\n'
          'Lapar,"Rp25.000",2026-12-09,Ojek\r\n';
      final hasil = CsvJajan.parse(csv);

      expect(hasil.galat, isEmpty);
      expect(hasil.baris.single.nominal, 25000);
      expect(hasil.baris.single.kelompok, 'transport');
      expect(hasil.baris.single.tanggal, DateTime(2026, 12, 9));
    });

    test('kategori tidak dikenal masuk ke lainnya', () {
      final hasil = CsvJajan.parse(
        'tanggal,nominal,kategori,alasan\n2026-12-09 10:00,1000,Buku,Tugas',
      );
      expect(hasil.baris.single.kelompok, 'lainnya');
    });

    test('baris bermasalah dilaporkan dengan nomor baris, sisanya tetap valid', () {
      const csv =
          'tanggal,nominal,kategori,alasan\n'
          '2026-12-09 10:00,1000,Makan,Lapar\n'
          'bukan-tanggal,1000,Makan,Lapar\n'
          '2026-12-09 10:00,abc,Makan,Lapar\n'
          '2026-12-09 10:00,0,Makan,Lapar\n'
          '2026-12-09 10:00,1000,Makan,\n';
      final hasil = CsvJajan.parse(csv);

      expect(hasil.baris, hasLength(1));
      expect(hasil.galat, hasLength(4));
      expect(hasil.galat[0], startsWith('Baris 3:'));
      expect(hasil.galat[1], startsWith('Baris 4:'));
      expect(hasil.galat[2], startsWith('Baris 5:'));
      expect(hasil.galat[3], startsWith('Baris 6:'));
    });

    test('menolak nominal desimal agar tidak salah baca', () {
      final hasil = CsvJajan.parse(
        'tanggal,nominal,kategori,alasan\n2026-12-09 10:00,25000.50,Makan,Lapar',
      );
      expect(hasil.baris, isEmpty);
      expect(hasil.galat, hasLength(1));
    });

    test('kolom wajib hilang menghasilkan satu pesan galat', () {
      final hasil = CsvJajan.parse('tanggal,nominal\n2026-12-09,1000');
      expect(hasil.baris, isEmpty);
      expect(hasil.galat.single, contains('kategori'));
      expect(hasil.galat.single, contains('alasan'));
    });

    test('teks kosong dan hanya baris judul dilaporkan', () {
      expect(CsvJajan.parse('').galat, isNotEmpty);
      expect(
        CsvJajan.parse('tanggal,nominal,kategori,alasan\n').galat,
        isNotEmpty,
      );
    });

    test('lebih dari batas baris ditolak', () {
      final buffer = StringBuffer('tanggal,nominal,kategori,alasan');
      for (var i = 0; i <= CsvJajan.maksBaris; i++) {
        buffer.write('\n2026-12-09 10:00,1000,Makan,Lapar $i');
      }
      final hasil = CsvJajan.parse(buffer.toString());
      expect(hasil.baris, isEmpty);
      expect(hasil.galat.single, contains('${CsvJajan.maksBaris}'));
    });
  });
}
