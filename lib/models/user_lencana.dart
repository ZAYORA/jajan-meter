import 'package:cloud_firestore/cloud_firestore.dart';

import 'lencana.dart';

class UserLencana {
  const UserLencana({
    required this.id,
    required this.userId,
    required this.lencanaId,
    this.diperolehPada,
  });

  final String id;
  final String userId;
  final String lencanaId;
  final DateTime? diperolehPada;

  Map<String, dynamic> toCreateMap() {
    return {
      'user_id': userId,
      'lencana_id': lencanaId,
      'diperoleh_pada': FieldValue.serverTimestamp(),
    };
  }

  factory UserLencana.fromMap(String id, Map<String, dynamic> map) {
    return UserLencana(
      id: id,
      userId: map['user_id'] as String? ?? '',
      lencanaId: map['lencana_id'] as String? ?? id,
      diperolehPada: parseFirestoreDate(map['diperoleh_pada']),
    );
  }
}
