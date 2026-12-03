import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/lencana.dart';
import '../models/user_lencana.dart';

class LencanaRepository {
  LencanaRepository({String? uid}) : _sessionUid = uid;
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

  CollectionReference<Map<String, dynamic>> get _userLencanaCollection =>
      _firestore.collection('users').doc(_uid).collection('user_lencana');

  CollectionReference<Map<String, dynamic>> get _masterLencanaCollection =>
      _firestore.collection('lencana');

  Stream<List<UserLencana>> streamUserLencana() {
    return _userLencanaCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserLencana.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<List<Lencana>> ambilDaftarLencana() async {
    try {
      final snap = await _masterLencanaCollection.orderBy('syarat').get();
      if (snap.docs.isEmpty) {
        return daftarLencanaDefault;
      }
      return snap.docs
          .map((doc) => Lencana.fromMap(doc.id, doc.data()))
          .toList();
    } catch (_) {
      return daftarLencanaDefault;
    }
  }

  Future<void> bukaLencana(String lencanaId) async {
    if (lencanaId.trim().isEmpty) return;
    final uid = _uid;
    final ref = _userLencanaCollection.doc(lencanaId);
    final data = UserLencana(
      id: lencanaId,
      userId: uid,
      lencanaId: lencanaId,
    ).toCreateMap();
    await ref.set(data, SetOptions(merge: true));
  }
}
