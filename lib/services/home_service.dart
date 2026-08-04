import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/edukasi_model.dart';
import 'edukasi_service.dart';

class RiwayatItem {
  final String id;
  final String label; 
  final double confidence;
  final String bagianTubuh;
  final DateTime createdAt;

  const RiwayatItem({
    required this.id,
    required this.label,
    required this.confidence,
    required this.bagianTubuh,
    required this.createdAt,
  });

  factory RiwayatItem.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return RiwayatItem(
      id: doc.id,
      label: data['label'] as String? ?? 'tidak_indikasi',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
      bagianTubuh: data['bagianTubuh'] as String? ?? '-',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class HomeService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final EdukasiService _edukasiService = EdukasiService();

  HomeService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Tidak ada pengguna yang login.');
    }
    return user.uid;
  }

  Future<AppUser?> getCurrentUserProfile() async {
    final doc = await _firestore.collection('users').doc(_uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  Future<String> getDisplayName() async {
    final doc = await _firestore.collection('users').doc(_uid).get();
    return doc.data()?['nama'] as String? ?? 'Pengguna';
  }

  Future<List<RiwayatItem>> getRiwayatTerbaru({int limit = 3}) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('riwayat')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map(RiwayatItem.fromDoc).toList();
  }
    Future<List<EdukasiModel>> getArtikelTerbaru({
  int limit = 2,
  }) async {
    return _edukasiService.getArtikelTerbaru(
      limit: limit,
    );
  }

  Future<void> simpanRiwayat({
    required String label,
    required double confidence,
    required String bagianTubuh,
    String? imagePath,
  }) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('riwayat')
        .add({
      'label': label,
      'confidence': confidence,
      'bagianTubuh': bagianTubuh,
      'imagePath': imagePath,
      'createdAt': FieldValue.serverTimestamp(),
    });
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
      final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;

      if (createdAt != null &&
          createdAt.year == now.year &&
          createdAt.month == now.month) {
        bulanIni++;
      }
      if (confidence >= 0.7) {
        risikoTinggi++;
      }
    }

    return {
      'totalScan': snapshot.docs.length,
      'bulanIni': bulanIni,
      'risikoTinggi': risikoTinggi,
    };
  }
}