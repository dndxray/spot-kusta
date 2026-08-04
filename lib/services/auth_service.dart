import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<AppUser> register({
    required String nama,
    required String email,
    required String password,
    String? nomorTelepon,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;
      await credential.user!.updateDisplayName(nama);

      final appUser = AppUser(
        uid: uid,
        nama: nama,
        email: email.trim(),
        nomorTelepon: nomorTelepon,
      );

      await _firestore.collection('users').doc(uid).set(appUser.toMap());

      return appUser;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }


  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final doc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (!doc.exists) {
        throw const AuthFailure(
          'Profil pengguna tidak ditemukan. Hubungi admin.',
        );
      }

      return AppUser.fromMap(doc.id, doc.data()!);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  Future<AppUser> getCurrentUserProfile() async {
  final user = _auth.currentUser;

  if (user == null) {
    throw const AuthFailure('Pengguna belum login.');
  }

  final doc = await _firestore
      .collection('users')
      .doc(user.uid)
      .get();

  if (!doc.exists) {
    throw const AuthFailure('Data pengguna tidak ditemukan.');
  }

  return AppUser.fromMap(doc.id, doc.data()!);
}

  Future<void> logout() => _auth.signOut();

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapError(e));
    }
  }

  String _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
      default:
        return 'Terjadi kesalahan: ${e.message ?? e.code}';
    }
  }
}