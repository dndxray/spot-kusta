import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../models/user_model.dart';
import '../../services/home_service.dart';
import '../../services/profile_service.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final HomeService _homeService = HomeService();
  final ProfileService _profileService = ProfileService();
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService(); 

  AppUser? _user;
  Map<String, int>? _statistik;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      _homeService.getCurrentUserProfile(),
      _profileService.getStatistik(),
    ]);

    if (!mounted) return;
    setState(() {
      _user = results[0] as AppUser?;
      _statistik = results[1] as Map<String, int>;
      _isLoading = false;
    });
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xffF7F8FA),
    body: Stack(
      children: [
        SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      120, 
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Profil',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildAvatar(context),
                        const SizedBox(height: 14),
                        Text(
                          _user?.nama ?? 'Pengguna',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _user?.email ?? '-',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildStatsCard(),
                        const SizedBox(height: 20),
                        _buildMenuCard(context),
                        const SizedBox(height: 16),
                        _buildLogoutCard(context),
                      ],
                    ),
                  ),
                ),
      ),

      Positioned(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
        child: const BottomNavBar(currentIndex: 3),
      ),
    ],
    ),
  );
}

  Widget _buildAvatar(BuildContext context) {
    final initial = (_user?.nama.isNotEmpty ?? false) ? _user!.nama[0].toUpperCase() : '?';
    final fotoPath = _user?.fotoLokalPath;
    final hasFoto = fotoPath != null && File(fotoPath).existsSync();

    return Stack(
      children: [
        CircleAvatar(
          radius: 56,
          backgroundColor: const Color(0xffDCE9FF),
          backgroundImage: hasFoto ? FileImage(File(fotoPath)) : null,
          child: hasFoto
              ? null
              : Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff2563EB),
                  ),
                ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () => _showFotoPicker(context),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Icon(Icons.edit_outlined, size: 16, color: Colors.black87),
            ),
          ),
        ),
      ],
    );
  }

  void _showFotoPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Ganti Foto Profil', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: Color(0xff2563EB)),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndSaveFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined, color: Color(0xff2563EB)),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndSaveFoto(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndSaveFoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: source, imageQuality: 85);
      if (xfile == null) return;

      final savedPath = await _storageService.savePhoto(xfile.path);
      await _profileService.updateFotoProfil(savedPath);

      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengganti foto: $e')),
      );
    }
  }

  Widget _buildStatsCard() {
    final totalScan = _statistik?['totalScan'] ?? 0;
    final bulanIni = _statistik?['bulanIni'] ?? 0;
    final risikoTinggi = _statistik?['risikoTinggi'] ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _statItem('$totalScan', 'Total Scan'),
          _verticalDivider(),
          _statItem('$bulanIni', 'Bulan Ini'),
          _verticalDivider(),
          _statItem('$risikoTinggi', 'Risiko Tinggi'),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xff2563EB),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 36, color: Colors.grey.shade200);
  }

  Widget _buildMenuCard(BuildContext context) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      children: [
        _menuItem(
          icon: Icons.person_outline,
          title: 'Informasi Akun',
          subtitle: 'Kelola informasi akun Anda',
          onTap: () => context.push('/profile/account'),
        ),
        _menuDivider(),
        _menuItem(
          icon: Icons.notifications_none_rounded,
          title: 'Notifikasi',
          subtitle: 'Pengaturan notifikasi',
          onTap: () => context.push('/profile/notifications'),
        ),
        _menuDivider(),
        _menuItem(
          icon: Icons.info_outline,
          title: 'Tentang SpotKusta',
          subtitle: 'Versi 1.0.0',
          onTap: () => context.push('/profile/about'),
        ),
        _menuDivider(),
        _menuItem(
          icon: Icons.shield_outlined,
          title: 'Privasi & Keamanan',
          subtitle: 'Kelola privasi dan keamanan data',
          onTap: () => context.push('/profile/privacy'),
          isLast: true,
        ),
      ],
    ),
  );
}

  Widget _menuDivider() {
    return Divider(height: 1, color: Colors.grey.shade100, indent: 66, endIndent: 16);
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xffDCE9FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xff2563EB), size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        onTap: () => _showLogoutConfirmation(context),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xffFEE2E2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.logout, color: Color(0xffDC2626), size: 22),
        ),
        title: const Text(
          'Keluar',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5, color: Color(0xffDC2626)),
        ),
        subtitle: Text('Keluar dari akun Anda', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu masuk kembali untuk menggunakan aplikasi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xffDC2626)),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _authService.logout();
              if (!context.mounted) return;
              context.go('/');
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}