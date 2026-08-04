import 'package:cloud_firestore/cloud_firestore.dart';

class EdukasiModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String isi;
  final String gambarUrl;
  final String kategori;
  final Timestamp? createdAt;

  EdukasiModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.isi,
    required this.gambarUrl,
    required this.kategori,
    this.createdAt,
  });

  factory EdukasiModel.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return EdukasiModel(
      id: id,
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      isi: data['isi'] ?? '',
      gambarUrl: data['gambarUrl'] ?? '',
      kategori: data['kategori'] ?? '',
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'deskripsi': deskripsi,
      'isi': isi,
      'gambarUrl': gambarUrl,
      'kategori': kategori,
      'createdAt': createdAt,
    };
  }
}