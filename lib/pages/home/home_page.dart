import 'package:flutter/material.dart';

import '../hospital/hospital_page.dart';
import '../edukasi/edukasi_page.dart';
import '../profile/profile_page.dart';
import '../../models/user_model.dart';
import '../../services/home_service.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../models/edukasi_model.dart';
import '../edukasi/edukasi_detail_page.dart';
import 'package:go_router/go_router.dart';
import '../history/history_page.dart';
import '../detect/detect_photo_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeService _homeService = HomeService();
  AppUser? _user;
  List<EdukasiModel> _artikelTerbaru = [];
  List<RiwayatItem> _riwayatTerbaru = [];
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadData();
  }

Future<void> _loadData() async {
  try {
    debugPrint("USER...");
    final user = await _homeService.getCurrentUserProfile();
    debugPrint("ARTIKEL...");
    final artikel = await _homeService.getArtikelTerbaru(limit: 2);
    debugPrint("RIWAYAT...");
    final riwayat = await _homeService.getRiwayatTerbaru(limit: 2
    );
    debugPrint("SELESAI");
    if (!mounted) return;
    setState(() {
      _user = user;
      _artikelTerbaru = artikel;
      _riwayatTerbaru = riwayat;
      _isLoading = false;
    });
  } catch (e, s) {
    debugPrint("HOME ERROR: $e");
    debugPrintStack(stackTrace: s);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff79BCE9),
                  Colors.white,
                ],
                stops: [0.0, 0.6],
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20,16,20,120,),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      _buildScanCard(context),
                      const SizedBox(height: 36),
                      _buildSectionTitle('Rekomendasi RS Terdekat'),
                      const SizedBox(height: 12),
                      _buildHospitalCard(context),
                      const SizedBox(height: 24),
                      _buildEducationHeader(context),
                      const SizedBox(height: 12),
                      _buildEducationList(context),
                      const SizedBox(height: 24),
                      _buildSectionTitle('Pemeriksaan Terakhir'),
                      const SizedBox(height: 12),
                      _buildLastCheck(context),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: const BottomNavBar(currentIndex: 0),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final nama = _user?.nama ?? 'Pengguna';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, $nama',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Semoga sehat hari ini!',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              context.push('/profile/notifications');
            },
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildScanCard(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 190,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff1776F7), Color(0xff1776F7)],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff2563EB).withOpacity(0.25),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned(
                  right: 20,
                  top: -20,
                  bottom: 0,
                  child: ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Colors.transparent, Colors.white],
                      stops: [0.0, 0.4],
                    ).createShader(rect),
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      'assets/images/kusta.png',
                      width: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Deteksi Dini Kusta',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Periksa bercak\nkulitmu sekarang',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Deteksi lebih cepat,\npenanganan lebih tepat.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: -22,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(36),
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DetectPhotoPage(),
                  ),
                );
              },
              icon: const Icon(Icons.camera_alt_outlined, color: Color(0xff2563EB), size: 20),
              label: const Text(
                'Mulai Scan',
                style: TextStyle(
                  color: Color(0xff2563EB),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildHospitalCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HospitalPage()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1B8235), width: 4.2),
              ),
              child: const Icon(Icons.add, color: Color(0xFF1B8235), size: 30),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fasilitas Kesehatan Terdekat',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Temukan rumah sakit dan klinik spesialis kusta di sekitarmu.',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionTitle('Edukasi Kusta'),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EdukasiPage()),
            );
          },
          child: const Text(
            'Lihat Semua',
            style: TextStyle(color: Color(0xff2563EB), fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

 Widget _buildEducationList(BuildContext context) {
  if (_artikelTerbaru.isEmpty) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF3F4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        "Belum ada artikel edukasi.",
      ),
    );
  }

  return SizedBox(
    height: 185,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: _artikelTerbaru.length,
      separatorBuilder: (_, __) =>
          const SizedBox(width: 16),
      itemBuilder: (context, index) {
        final artikel = _artikelTerbaru[index];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EdukasiDetailPage(
                  artikel: artikel,
                ),
              ),
            );
          },
          child: Container(
            width: 205,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all( color: const Color(0xFF676565), width: 0.2,  ),
             
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: Image.asset(
                    artikel.gambarUrl,
                    width: double.infinity,
                    height: 95,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Container(
                      height: 95,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_not_supported,
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artikel.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        artikel.deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.3,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
  Widget _buildLastCheck(BuildContext context) {
    if (_riwayatTerbaru.isEmpty) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HistoryPage()),
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF3F4F6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.history, color: Colors.grey),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Belum ada riwayat pemeriksaan. Yuk mulai scan pertamamu!',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      );
    }

    final terakhir = _riwayatTerbaru.first;
    final persen = (terakhir.confidence * 100).toStringAsFixed(0);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HistoryPage()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF3F4F6),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: terakhir.label == 'indikasi'
                  ? Colors.orange.withOpacity(0.15)
                  : Colors.green.withOpacity(0.15),
              child: Text(
                '$persen%',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    terakhir.bagianTubuh,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    terakhir.label == 'indikasi' ? 'Terindikasi' : 'Tidak terindikasi',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}