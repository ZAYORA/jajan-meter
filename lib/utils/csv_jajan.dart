import '../models/jajan.dart';
import '../providers/jajan_category.dart';

/// Satu baris CSV yang sudah divalidasi dan siap disimpan sebagai jajan.
class BarisImporJajan {
  const BarisImporJajan({
    required this.nominal,
    required this.kelompok,
    required this.alasan,
    required this.tanggal,
    this.catatan,
  });

  final int nominal;

  /// Kunci pada [labelKategori]: makan, kopi, transport, atau lainnya.
  final String kelompok;
  final String alasan;
  final DateTime tanggal;
  final String? catatan;
}

class HasilParseCsv {
  const HasilParseCsv({required this.baris, required this.galat});

  final List<BarisImporJajan> baris;

  /// Pesan per baris bermasalah, misalnya "Baris 4: nominal tidak valid.".
  final List<String> galat;
}

class HasilImpor {
  const HasilImpor({
    required this.ditambah,
    required this.dilewati,
    this.belumDiproses = 0,
    this.pesanError,
  });

  final int ditambah;

  /// Baris yang sama persis dengan data yang sudah ada.
  final int dilewati;

  /// Baris yang belum sempat disimpan karena impor berhenti di tengah jalan.
  final int belumDiproses;
  final String? pesanError;

  bool get berhenti => pesanError != null;
}

/// Ekspor dan impor transaksi dalam format CSV sederhana.
/// Kolom: tanggal, nominal, kategori, alasan, catatan.
class CsvJajan {
  const CsvJajan._();

  static const kolom = ['tanggal', 'nominal', 'kategori', 'alasan', 'catatan'];
  static const maksBaris = 500;
  static const _nominalMaks = 999999999999;

  static String encode(Iterable<Jajan> items) {
    final urut = items.toList()..sort((a, b) => a.tanggal.compareTo(b.tanggal));
    final buffer = StringBuffer(kolom.join(','));
    for (final j in urut) {
      buffer
        ..write('\n')
        ..write(
          [
            _formatTanggal(j.tanggal),
            j.nominal.toString(),
            j.kategori,
            j.alasan,
            j.catatan ?? '',
          ].map(_escape).join(','),
        );
    }
    return buffer.toString();
  }

  static HasilParseCsv parse(String teks) {
    final rows = _bacaCsv(teks);
    if (rows.isEmpty) {
      return const HasilParseCsv(baris: [], galat: ['Data CSV kosong.']);
    }

    final header = rows.first.map((e) => e.trim().toLowerCase()).toList();
    final index = {for (final k in kolom) k: header.indexOf(k)};
    final hilang = [
      for (final k in const ['tanggal', 'nominal', 'kategori', 'alasan'])
        if (index[k]! < 0) k,
    ];
    if (hilang.isNotEmpty) {
      return HasilParseCsv(
        baris: const [],
        galat: [
          'Baris judul harus memuat kolom: ${kolom.join(', ')}. '
              'Kolom belum ada: ${hilang.join(', ')}.',
        ],
      );
    }

    final data = rows.skip(1).toList();
    if (data.length > maksBaris) {
      return HasilParseCsv(
        baris: const [],
        galat: ['Maksimal $maksBaris baris per impor (ada ${data.length}).'],
      );
    }

    String ambil(List<String> row, String nama) {
      final i = index[nama]!;
      return i >= 0 && i < row.length ? row[i].trim() : '';
    }

    final baris = <BarisImporJajan>[];
    final galat = <String>[];
    for (var i = 0; i < data.length; i++) {
      final row = data[i];
      final nomor = i + 2; // baris judul = baris 1
      if (row.every((e) => e.trim().isEmpty)) continue;

      final tanggal = _parseTanggal(ambil(row, 'tanggal'));
      if (tanggal == null) {
        galat.add('Baris $nomor: tanggal tidak valid (contoh 2026-12-09 14:30).');
        continue;
      }
      final nominal = _parseNominal(ambil(row, 'nominal'));
      if (nominal == null) {
        galat.add('Baris $nomor: nominal harus rupiah bulat antara 1 dan 999.999.999.999.');
        continue;
      }
      final alasan = ambil(row, 'alasan');
      if (alasan.isEmpty) {
        galat.add('Baris $nomor: alasan wajib diisi.');
        continue;
      }
      final catatan = ambil(row, 'catatan');
      baris.add(
        BarisImporJajan(
          nominal: nominal,
          kelompok: kelompokKategori(ambil(row, 'kategori')),
          alasan: alasan,
          tanggal: tanggal,
          catatan: catatan.isEmpty ? null : catatan,
        ),
      );
    }

    if (baris.isEmpty && galat.isEmpty) {
      galat.add('Tidak ada baris data di bawah baris judul.');
    }
    return HasilParseCsv(baris: baris, galat: galat);
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _formatTanggal(DateTime value) {
    final t = value.toLocal();
    return '${t.year.toString().padLeft(4, '0')}-${_two(t.month)}-${_two(t.day)} '
        '${_two(t.hour)}:${_two(t.minute)}';
  }

  static DateTime? _parseTanggal(String raw) {
    final value = DateTime.tryParse(raw.trim());
    if (value == null) return null;
    final lokal = value.toLocal();
    return lokal.year < 2000 || lokal.year > 2100 ? null : lokal;
  }

  static int? _parseNominal(String raw) {
    var s = raw.trim().toLowerCase().replaceAll('rp', '').trim();
    if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(s)) s = s.replaceAll('.', '');
    if (!RegExp(r'^\d+$').hasMatch(s)) return null;
    final v = int.tryParse(s);
    return v == null || v <= 0 || v > _nominalMaks ? null : v;
  }

  static String _escape(String value) {
    if (!value.contains(RegExp(r'[",\n\r]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  /// Pembaca CSV sesuai RFC 4180: kutip ganda, koma, dan baris baru di dalam
  /// kolom bertanda kutip tetap terbaca sebagai satu kolom.
  static List<List<String>> _bacaCsv(String teks) {
    final input = teks.startsWith('﻿') ? teks.substring(1) : teks;
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var dalamKutip = false;
    var adaIsi = false;

    void akhiriKolom() {
      row.add(field.toString());
      field.clear();
      adaIsi = true;
    }

    void akhiriBaris() {
      if (adaIsi || field.isNotEmpty) {
        akhiriKolom();
        rows.add(row);
      }
      row = <String>[];
      adaIsi = false;
    }

    for (var i = 0; i < input.length; i++) {
      final c = input[i];
      if (dalamKutip) {
        if (c == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            dalamKutip = false;
          }
        } else {
          field.write(c);
        }
        continue;
      }
      switch (c) {
        case '"':
          dalamKutip = true;
          adaIsi = true;
        case ',':
          akhiriKolom();
        case '\r':
          if (i + 1 < input.length && input[i + 1] == '\n') i++;
          akhiriBaris();
        case '\n':
          akhiriBaris();
        default:
          field.write(c);
      }
    }
    akhiriBaris();
    return rows;
  }
}
