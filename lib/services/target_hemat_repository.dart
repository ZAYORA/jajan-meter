import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/target_hemat.dart';

class TargetHematRepository {
  TargetHematRepository({String? uid}) : _sessionUid = uid;
  final String? _sessionUid;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    if (_sessionUid != null && user.uid != _sessionUid) {
      throw StateError('Sesi akun sudah berubah.');
    }

    return _sessionUid ?? user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(_uid).collection('target_hemat');

  Stream<List<TargetHemat>> streamTargetHemat() {
    return _collection.orderBy('tenggat').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => TargetHemat.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<String> tambahTargetHemat(TargetHemat target) async {
    if (target.namaTarget.trim().isEmpty) {
      throw Exception('Nama target tidak boleh kosong.');
    }
    if (target.targetNominal <= 0) {
      throw Exception('Nominal target harus lebih dari 0.');
    }
    if (target.nominalTerkumpul < 0) {
      throw Exception('Nominal terkumpul tidak boleh negatif.');
    }

    final doc = await _collection.add(target.toCreateMap(_uid));
    return doc.id;
  }

  Future<void> ubahTargetHemat(TargetHemat target) async {
    if (target.id.isEmpty) {
      throw Exception('ID target tidak ditemukan.');
    }
    if (target.namaTarget.trim().isEmpty) {
      throw Exception('Nama target tidak boleh kosong.');
    }
    if (target.targetNominal <= 0) {
      throw Exception('Nominal target harus lebih dari 0.');
    }
    if (target.nominalTerkumpul < 0) {
      throw Exception('Nominal terkumpul tidak boleh negatif.');
    }

    await _collection.doc(target.id).update(target.toUpdateMap());
  }

  Future<void> hapusTargetHemat(String id) async {
    if (id.isEmpty) {
      throw Exception('ID target tidak ditemukan.');
    }
    await _collection.doc(id).delete();
  }
}
