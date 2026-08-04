import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String nama;
  final String email;
  final String? nomorTelepon;
  final String? nik;
  final String? fotoLokalPath;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.nama,
    required this.email,
    this.nomorTelepon,
    this.nik,
    this.fotoLokalPath,
    this.createdAt,
  });

  factory AppUser.fromMap(
    String uid,
    Map<String, dynamic> map,
  ) {
    return AppUser(
      uid: uid,
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      nomorTelepon: map['nomorTelepon'],
      nik: map['nik'],
      fotoLokalPath: map['fotoLokalPath'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'email': email,
      'nomorTelepon': nomorTelepon,
      'nik': nik,
      'fotoLokalPath': fotoLokalPath,
      'createdAt': createdAt,
    };
  }

  AppUser copyWith({
    String? nama,
    String? email,
    String? nomorTelepon,
    String? nik,
    String? fotoLokalPath,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      nomorTelepon: nomorTelepon ?? this.nomorTelepon,
      nik: nik ?? this.nik,
      fotoLokalPath: fotoLokalPath ?? this.fotoLokalPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'AppUser('
        'uid: $uid, '
        'nama: $nama, '
        'email: $email'
        ')';
  }
}