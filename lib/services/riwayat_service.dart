import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/riwayat_model.dart';

class RiwayatServiceException implements Exception {
  final String message;

  const RiwayatServiceException(this.message);

  @override
  String toString() => message;
}

class RiwayatService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  RiwayatService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw const RiwayatServiceException(
        'Pengguna belum login.',
      );
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore
          .collection('users')
          .doc(_uid)
          .collection('riwayat');

  Future<List<RiwayatModel>> getAllRiwayat() async {
    try {
      final snapshot = await _collection
          .orderBy(
            'createdAt',
            descending: true,
          )
          .get();

      return snapshot.docs
          .map(
            (doc) => RiwayatModel.fromDoc(doc),
          )
          .toList();
    } catch (_) {
      throw const RiwayatServiceException(
        'Gagal mengambil riwayat.',
      );
    }
  }

  Future<List<RiwayatModel>> getRiwayatTerbaru({
    int limit = 2,
  }) async {
    try {
      final snapshot = await _collection
          .orderBy(
            'createdAt',
            descending: true,
          )
          .limit(limit)
          .get();

      return snapshot.docs
          .map(
            (doc) => RiwayatModel.fromDoc(doc),
          )
          .toList();
    } catch (_) {
      throw const RiwayatServiceException(
        'Gagal mengambil riwayat terbaru.',
      );
    }
  }

  Future<RiwayatModel?> getRiwayatById(
    String id,
  ) async {
    try {
      final doc = await _collection.doc(id).get();

      if (!doc.exists) return null;

      return RiwayatModel.fromDoc(
        doc as QueryDocumentSnapshot<Map<String, dynamic>>,
      );
    } catch (_) {
      throw const RiwayatServiceException(
        'Riwayat tidak ditemukan.',
      );
    }
  }

  Stream<List<RiwayatModel>> watchRiwayat() {
    return _collection
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => RiwayatModel.fromDoc(doc),
              )
              .toList(),
        );
  }

  Future<void> deleteRiwayat(
    String id,
  ) async {
    try {
      await _collection.doc(id).delete();
    } catch (_) {
      throw const RiwayatServiceException(
        'Gagal menghapus riwayat.',
      );
    }
  }

  Future<List<RiwayatModel>> getRiwayatByRisk(
    String riskLevel,
  ) async {
    try {
      final snapshot = await _collection
          .where(
            'riskLevel',
            isEqualTo: riskLevel,
          )
          .orderBy(
            'createdAt',
            descending: true,
          )
          .get();

      return snapshot.docs
          .map(
            (doc) => RiwayatModel.fromDoc(doc),
          )
          .toList();
    } catch (_) {
      throw const RiwayatServiceException(
        'Gagal mengambil riwayat.',
      );
    }
  }
}