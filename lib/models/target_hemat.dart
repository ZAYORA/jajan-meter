import 'package:cloud_firestore/cloud_firestore.dart';

import 'lencana.dart';

class TargetHemat {
  const TargetHemat({
    this.id = '',
    this.userId = '',
    required this.namaTarget,
    required this.targetNominal,
    this.nominalTerkumpul = 0,
    required this.tenggat,
    this.status = 'berjalan',
    this.sisaDitabungTanggal,
    this.sisaDitabung = 0,
  });

  final String id;
  final String userId;
  final String namaTarget;
  final int targetNominal;
  final int nominalTerkumpul;
  final DateTime tenggat;
  final String status;

  /// Kunci hari (yyyy-MM-dd) terakhir sisa jatah harian ditabung ke target ini.
  /// Dipakai agar sisa jatah hanya bisa ditabung sekali per hari.
  final String? sisaDitabungTanggal;

  /// Nominal sisa jatah yang ditabung pada [sisaDitabungTanggal].
  final int sisaDitabung;

  bool get tercapai =>
      status == 'tercapai' ||
      (targetNominal > 0 && nominalTerkumpul >= targetNominal);

  double get progres =>
      targetNominal > 0 ? (nominalTerkumpul / targetNominal).clamp(0.0, 1.0) : 0;

  int get sisaNominal =>
      (targetNominal - nominalTerkumpul).clamp(0, targetNominal);

  TargetHemat copyWith({
    String? id,
    String? userId,
    String? namaTarget,
    int? targetNominal,
    int? nominalTerkumpul,
    DateTime? tenggat,
    String? status,
    String? sisaDitabungTanggal,
    int? sisaDitabung,
  }) {
    return TargetHemat(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaTarget: namaTarget ?? this.namaTarget,
      targetNominal: targetNominal ?? this.targetNominal,
      nominalTerkumpul: nominalTerkumpul ?? this.nominalTerkumpul,
      tenggat: tenggat ?? this.tenggat,
      status: status ?? this.status,
      sisaDitabungTanggal: sisaDitabungTanggal ?? this.sisaDitabungTanggal,
      sisaDitabung: sisaDitabung ?? this.sisaDitabung,
    );
  }

  Map<String, dynamic> toCreateMap(String uid) {
    return {
      'user_id': uid,
      'nama_target': namaTarget.trim(),
      'target_nominal': targetNominal,
      'nominal_terkumpul': nominalTerkumpul,
      'tenggat': Timestamp.fromDate(tenggat),
      'status': status,
      if (sisaDitabungTanggal != null) ...{
        'sisa_ditabung_tanggal': sisaDitabungTanggal,
        'sisa_ditabung_nominal': sisaDitabung,
      },
      'dibuat_pada': FieldValue.serverTimestamp(),
      'diubah_pada': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'nama_target': namaTarget.trim(),
      'target_nominal': targetNominal,
      'nominal_terkumpul': nominalTerkumpul,
      'tenggat': Timestamp.fromDate(tenggat),
      'status': status,
      if (sisaDitabungTanggal != null) ...{
        'sisa_ditabung_tanggal': sisaDitabungTanggal,
        'sisa_ditabung_nominal': sisaDitabung,
      },
      'diubah_pada': FieldValue.serverTimestamp(),
    };
  }

  factory TargetHemat.fromMap(String id, Map<String, dynamic> map) {
    final targetRaw = map['target_nominal'];
    final terkumpulRaw = map['nominal_terkumpul'];
    final targetNominal = targetRaw is num
        ? targetRaw.toInt()
        : int.tryParse(targetRaw?.toString() ?? '') ?? 0;
    final nominalTerkumpul = terkumpulRaw is num
        ? terkumpulRaw.toInt()
        : int.tryParse(terkumpulRaw?.toString() ?? '') ?? 0;

    final sisaRaw = map['sisa_ditabung_nominal'];

    return TargetHemat(
      id: id,
      userId: map['user_id'] as String? ?? '',
      namaTarget: map['nama_target'] as String? ?? '',
      targetNominal: targetNominal,
      nominalTerkumpul: nominalTerkumpul,
      tenggat: parseFirestoreDate(map['tenggat']) ?? DateTime.now(),
      status: map['status'] as String? ?? 'berjalan',
      sisaDitabungTanggal: map['sisa_ditabung_tanggal'] as String?,
      sisaDitabung: sisaRaw is num ? sisaRaw.toInt() : 0,
    );
  }
}
