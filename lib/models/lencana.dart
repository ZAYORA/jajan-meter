import 'package:cloud_firestore/cloud_firestore.dart';

class Lencana {
  const Lencana({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.ikon,
    required this.syarat,
  });

  final String id;
  final String nama;
  final String deskripsi;
  final String ikon;
  final int syarat;

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'deskripsi': deskripsi,
      'ikon': ikon,
      'syarat': syarat,
    };
  }

  factory Lencana.fromMap(String id, Map<String, dynamic> map) {
    final syaratRaw = map['syarat'];
    final syarat = syaratRaw is num
        ? syaratRaw.toInt()
        : int.tryParse(syaratRaw?.toString() ?? '') ?? 0;

    return Lencana(
      id: id,
      nama: map['nama'] as String? ?? '',
      deskripsi: map['deskripsi'] as String? ?? '',
      ikon: map['ikon'] as String? ?? 'emoji_events',
      syarat: syarat,
    );
  }
}

const List<Lencana> daftarLencanaDefault = [
  Lencana(
    id: 'hemat_3',
    nama: 'Pemula Hemat',
    deskripsi: 'Jaga pengeluaran di bawah jatah 3 hari berturut-turut.',
    ikon: 'local_fire_department',
    syarat: 3,
  ),
  Lencana(
    id: 'hemat_7',
    nama: 'Penjaga Dompet',
    deskripsi: 'Konsisten hemat selama 7 hari berturut-turut.',
    ikon: 'workspace_premium',
    syarat: 7,
  ),
  Lencana(
    id: 'hemat_14',
    nama: 'Master Hemat',
    deskripsi: '14 hari berturut-turut tidak melebihi jatah harian.',
    ikon: 'emoji_events',
    syarat: 14,
  ),
  Lencana(
    id: 'hemat_30',
    nama: 'Legenda Hemat',
    deskripsi: '30 hari penuh menjaga jatah jajan dengan disiplin.',
    ikon: 'military_tech',
    syarat: 30,
  ),
];

/// Mengonversi objek Lencana dari Firestore jika suatu saat dipakai dengan Timestamp.
DateTime? parseFirestoreDate(Object? raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw);
  if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
  return null;
}
