import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/scan_session.dart';
class DetectResultPage extends StatelessWidget {
  final ScanSession session;
  const DetectResultPage({super.key, required this.session});
  bool get _isIndication => session.riskLabel == "kusta";
  @override
  Widget build(BuildContext context) {
    final percentage = ((session.confidence ?? 0.5) * 100).toStringAsFixed(0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
           
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.go('/home'),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const Text(
                        'Hasil Analisis',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                    },
                    icon: const Icon(Icons.share_outlined),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xffBFDBFE), Colors.white],
                    stops: [0.0, 0.3],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPhotoWithResultCard(percentage),
                      const SizedBox(height: 46),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildExplanationCard(),
                            const SizedBox(height: 20),
                            _buildNextStepsCard(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoWithResultCard(String percentage) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          child: SizedBox(
            width: double.infinity,
            height: 320,
            child: Image.file(
              File(session.imagePath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey.shade300,
                child: const Icon(Icons.image_outlined, size: 48, color: Colors.grey),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -40,
          left: 24,
          right: 24,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 16),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xffCA8A04),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'KEMUNGKINAN\nTERDAMPAK',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xffF6C445),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'RISIKO ${session.riskLevel?.toUpperCase() ?? "-"}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExplanationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xff2563EB)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mengapa hasil ini muncul?',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Algoritma kami mendeteksi beberapa pola pada foto kulit yang Anda unggah, seperti perubahan warna, tekstur, dan area yang berpotensi mengarah pada gejala awal kusta.',
            style: TextStyle(fontSize: 13.5, height: 1.4, color: Colors.black87),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xffEDF3FF),
              borderRadius: BorderRadius.circular(14),
              border: const Border(left: BorderSide(color: Color(0xff2563EB), width: 3)),
            ),
            child: const Text(
              '*Hasil ini bersifat deteksi dini secara visual dan bukan merupakan diagnosis medis final.',
              style: TextStyle(
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextStepsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xffEDF3FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_services_outlined, color: Color(0xff2563EB)),
              SizedBox(width: 8),
              Text(
                'Langkah Selanjutnya',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _isIndication
                ? 'Pantau area kulit selama 2 minggu. Jika bercak bertambah luas, mati rasa, atau muncul keluhan lain, segera lakukan pemeriksaan ke fasilitas kesehatan.'
                : 'Tidak ditemukan indikasi yang signifikan. Tetap lakukan pemantauan kondisi kulit secara berkala dan jaga kebersihan kulit.',
            style: const TextStyle(fontSize: 13.5, height: 1.4, color: Colors.black87),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () => context.go('/hospital'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff1560D4),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Cari Fasilitas Kesehatan Terdekat',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}