import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const Color primaryBlue = Color(0xff1560D4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(50),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.grey.shade300,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    "Tentang SpotKusta",
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: primaryBlue,
                        size: 48,
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      "SpotKusta",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      "Kenali • Cegah • Tangani",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        "Versi 1.0.0",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 28),
                            _buildCard(
                icon: Icons.info_outline,
                title: "Tentang SpotKusta",
                content:
                    "SpotKusta adalah aplikasi edukasi kesehatan yang dirancang untuk meningkatkan pengetahuan masyarakat mengenai penyakit kusta. Aplikasi ini menyediakan informasi yang mudah dipahami, membantu mengenali gejala awal, memberikan edukasi pencegahan, serta memudahkan pengguna menemukan fasilitas kesehatan yang menangani kusta.",
              ),

              _buildCard(
                icon: Icons.flag_outlined,
                title: "Visi",
                content:
                    "Meningkatkan kesadaran masyarakat terhadap penyakit kusta melalui teknologi digital sehingga deteksi dini dan penanganan dapat dilakukan lebih cepat.",
              ),

              _buildCard(
                icon: Icons.track_changes_outlined,
                title: "Misi",
                content:
                    "• Menyediakan informasi yang akurat mengenai penyakit kusta.\n"
                    "• Membantu masyarakat menemukan fasilitas kesehatan terdekat.\n"
                    "• Mendukung penyebaran edukasi kesehatan yang mudah diakses kapan saja.\n"
                    "• Mengurangi stigma terhadap penderita kusta melalui edukasi.",
              ),

              _buildCard(
                icon: Icons.star_outline,
                title: "Fitur Utama",
                content:
                    "📖 Edukasi mengenai penyakit kusta\n\n"
                    "🗺️ Peta fasilitas kesehatan terdekat\n\n"
                    "📍 Lokasi pengguna secara real-time\n\n"
                    "📝 Riwayat aktivitas pengguna\n\n"
                    "👤 Manajemen akun pengguna",
              ),

              _buildCard(
                icon: Icons.verified_outlined,
                title: "Sumber Informasi",
                content:
                    "Seluruh materi edukasi dalam SpotKusta disusun berdasarkan referensi dari sumber kesehatan terpercaya dan bertujuan sebagai media edukasi. Informasi pada aplikasi tidak menggantikan diagnosis maupun konsultasi langsung dengan tenaga kesehatan profesional.",
              ),

              _buildCard(
                icon: Icons.security_outlined,
                title: "Privasi Pengguna",
                content:
                    "SpotKusta menghargai privasi setiap pengguna. Informasi pribadi disimpan secara aman dan hanya digunakan untuk mendukung fungsi aplikasi sesuai dengan Kebijakan Privasi yang berlaku.",
              ),

              _buildCard(
                icon: Icons.support_agent_outlined,
                title: "Kontak",
                content:
                    "📧 support@spotkusta.com\n"
                    "🌐 www.spotkusta.com\n"
                    "📍 Indonesia",
              ),

              const SizedBox(height: 20),

              Text(
                "© 2026 SpotKusta\nAll Rights Reserved",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 30),
                          ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: primaryBlue,
              size: 24,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.6,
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