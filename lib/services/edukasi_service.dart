import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/edukasi_model.dart';
class EdukasiServiceException implements Exception {
  final String message;

  const EdukasiServiceException(this.message);

  @override
  String toString() => message;
}

class EdukasiService {
  final FirebaseFirestore _firestore;

  EdukasiService({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _edukasiCollection =>
    _firestore.collection('edukasi');
  Future<List<EdukasiModel>> getAllArtikel() async {
    try {
      final snapshot = await _edukasiCollection
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map(
            (doc) => EdukasiModel.fromMap(
              doc.id,
              doc.data(),
            ),
          )
          .toList();
    } catch (e) {
      throw EdukasiServiceException(
        'Gagal mengambil daftar artikel.',
      );
    }
  }


  Future<List<EdukasiModel>> getArtikelTerbaru({
    int limit = 2,
  }) async {
    try {
      final snapshot = await _edukasiCollection
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map(
            (doc) => EdukasiModel.fromMap(
              doc.id,
              doc.data(),
            ),
          )
          .toList();
    } catch (e) {
      throw EdukasiServiceException(
        'Gagal mengambil artikel terbaru.',
      );
    }
  }

  Future<EdukasiModel?> getArtikelById(
    String id,
  ) async {
    try {
      final doc = await _edukasiCollection.doc(id).get();

      if (!doc.exists) {
        return null;
      }

      return EdukasiModel.fromMap(
        doc.id,
        doc.data()!,
      );
    } catch (e) {
      throw EdukasiServiceException(
        'Gagal mengambil detail artikel.',
      );
    }
  }

  Future<List<EdukasiModel>> getArtikelByKategori(
    String kategori,
  ) async {
    try {
      final snapshot = await _edukasiCollection
          .where('kategori', isEqualTo: kategori)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map(
            (doc) => EdukasiModel.fromMap(
              doc.id,
              doc.data(),
            ),
          )
          .toList();
    } catch (e) {
      throw EdukasiServiceException(
        'Gagal mengambil artikel berdasarkan kategori.',
      );
    }
  }

  Future<List<EdukasiModel>> searchArtikel(
    String keyword,
  ) async {
    final allArtikel = await getAllArtikel();

    final search = keyword.toLowerCase();

    return allArtikel.where((artikel) {
      return artikel.judul.toLowerCase().contains(search) ||
          artikel.deskripsi.toLowerCase().contains(search);
    }).toList();
  }
}