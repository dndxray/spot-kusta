import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';

class AccountInfoPage extends StatefulWidget {
  const AccountInfoPage({super.key});

  @override
  State<AccountInfoPage> createState() => _AccountInfoPageState();
}

class _AccountInfoPageState extends State<AccountInfoPage> {
  final AuthService _authService = AuthService();

  late Future<AppUser> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = _authService.getCurrentUserProfile();
  }
    @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(snapshot.error.toString()),
            ),
          );
        }

        final user = snapshot.data!;

        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: () => context.pop(),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        "Informasi Akun",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor:
                            const Color(0xff1560D4).withOpacity(.1),
                        backgroundImage: user.fotoLokalPath != null &&
                                user.fotoLokalPath!.isNotEmpty
                            ? FileImage(File(user.fotoLokalPath!))
                            : null,
                        child: (user.fotoLokalPath == null ||
                                user.fotoLokalPath!.isEmpty)
                            ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Color(0xff1560D4),
                              )
                            : null,
                      ),

                      const SizedBox(height: 18),

                      Text(
                        user.nama,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        user.email,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xff1560D4).withOpacity(.08),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          "Pengguna SpotKusta",
                          style: TextStyle(
                            color: Color(0xff1560D4),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 35),
                const Text(
                  "Informasi Pribadi",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                _buildInfoCard(
                  children: [
                    _buildInfoTile(
                      Icons.person_outline,
                      "Nama Lengkap",
                      user.nama,
                    ),

                    _divider(),

                    _buildInfoTile(
                      Icons.email_outlined,
                      "Email",
                      user.email,
                    ),

                    _divider(),

                    _buildInfoTile(
                      Icons.phone_outlined,
                      "Nomor Telepon",
                      user.nomorTelepon ?? "-",
                    ),

                    _divider(),

                    _buildInfoTile(
                      Icons.badge_outlined,
                      "NIK",
                      user.nik ?? "-",
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                const Text(
                  "Informasi Akun",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                _buildInfoCard(
                  children: [
                    _buildInfoTile(
                      Icons.fingerprint,
                      "UID",
                      user.uid,
                    ),

                    _divider(),

                    _buildInfoTile(
                      Icons.calendar_today_outlined,
                      "Bergabung Sejak",
                      user.createdAt == null
                          ? "-"
                          : DateFormat(
                              "dd MMMM yyyy",
                              "id_ID",
                            ).format(user.createdAt!),
                    ),

                    _divider(),

                    _buildInfoTile(
                      Icons.login_outlined,
                      "Metode Login",
                      "Email & Password",
                    ),
                  ],
                ),
                const SizedBox(height: 35),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildInfoCard({
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildInfoTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xff1560D4).withOpacity(.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xff1560D4),
              size: 22,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}