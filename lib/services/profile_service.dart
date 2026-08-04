import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileServiceException implements Exception {
  final String message;
  const ProfileServiceException(this.message);

  @override
  String toString() => message;
}

class ProfileService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ProfileService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,_auth = auth ?? FirebaseAuth.instance;
  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ProfileServiceException('Tidak ada pengguna yang login.');
    }
    return user.uid;
  }
  Future<void> updateProfile({
    String? nama,
    String? nomorTelepon,
    String? nik,
    String? alamat,
  }) async {
    final updates = <String, dynamic>{};
    if (nama != null) updates['nama'] = nama;
    if (nomorTelepon != null) updates['nomorTelepon'] = nomorTelepon;
    if (nik != null) updates['nik'] = nik;
    if (alamat != null) updates['alamat'] = alamat;

    if (updates.isEmpty) return;

    try {
      await _firestore.collection('users').doc(_uid).update(updates);
      if (nama != null) {
        await _auth.currentUser?.updateDisplayName(nama);
      }
    } catch (e) {
      throw ProfileServiceException('Gagal memperbarui profil: $e');
    }
  }
  Future<void> updateFotoProfil(String localPath) async {
    try {
      await _firestore.collection('users').doc(_uid).update({
        'fotoLokalPath': localPath,
      });
    } catch (e) {
      throw ProfileServiceException('Gagal memperbarui foto profil: $e');
    }
  }

  Future<Map<String, int>> getStatistik() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('riwayat')
        .get();

    final now = DateTime.now();
    var bulanIni = 0;
    var risikoTinggi = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
      final label = data['label'] as String?;
      final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;

      if (createdAt != null &&
          createdAt.year == now.year &&
          createdAt.month == now.month) {
        bulanIni++;
      }
      if (label == 'indikasi' && confidence >= 0.7) {
        risikoTinggi++;
      }
    }

    return {
      'totalScan': snapshot.docs.length,
      'bulanIni': bulanIni,
      'risikoTinggi': risikoTinggi,
    };
  }
  Future<void> hapusSemuaRiwayat() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('riwayat')
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}