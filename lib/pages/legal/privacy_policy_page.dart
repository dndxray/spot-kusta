import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  static const Color primaryBlue = Color(0xff2563EB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Kebijakan Privasi",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),

              const SizedBox(height: 24),

              _section(
                icon: Icons.folder_shared_outlined,
                title: "1. Data yang Kami Kumpulkan",
                content:
                    "SpotKusta dapat mengumpulkan informasi yang Anda berikan secara langsung, seperti nama, alamat email, foto profil (jika digunakan), serta data riwayat penggunaan aplikasi. Kami juga dapat memperoleh informasi lokasi apabila Anda memberikan izin akses lokasi.",
              ),

              _section(
                icon: Icons.settings_suggest_outlined,
                title: "2. Penggunaan Data",
                content:
                    "Informasi yang dikumpulkan digunakan untuk proses autentikasi akun, menampilkan fitur aplikasi, membantu menemukan fasilitas kesehatan terdekat, menyimpan riwayat aktivitas, serta meningkatkan kualitas layanan SpotKusta.",
              ),

              _section(
                icon: Icons.location_on_outlined,
                title: "3. Informasi Lokasi",
                content:
                    "Aplikasi dapat menggunakan lokasi perangkat untuk menampilkan posisi pengguna dan mencari fasilitas kesehatan di sekitar. Data lokasi hanya digunakan ketika pengguna memberikan izin dan tidak digunakan untuk melacak aktivitas pengguna di luar penggunaan aplikasi.",
              ),

              _section(
                icon: Icons.cloud_outlined,
                title: "4. Penyimpanan Data",
                content:
                    "Data akun disimpan menggunakan layanan Firebase Authentication dan Cloud Firestore dengan mekanisme keamanan yang disediakan oleh platform tersebut. Kami berupaya menjaga keamanan data pengguna dari akses yang tidak sah.",
              ),

              _section(
                icon: Icons.lock_outline,
                title: "5. Keamanan Informasi",
                content:
                    "Kami menerapkan langkah-langkah yang wajar untuk melindungi informasi pengguna. Namun, tidak ada sistem penyimpanan maupun transmisi data melalui internet yang dapat dijamin sepenuhnya aman.",
              ),

              _section(
                icon: Icons.share_outlined,
                title: "6. Pembagian Data",
                content:
                    "SpotKusta tidak menjual ataupun memperdagangkan data pribadi pengguna kepada pihak lain. Informasi hanya dapat dibagikan apabila diwajibkan oleh peraturan perundang-undangan atau untuk memenuhi kewajiban hukum yang berlaku.",
              ),

              _section(
                icon: Icons.manage_accounts_outlined,
                title: "7. Hak Pengguna",
                content:
                    "Pengguna berhak memperbarui informasi akun, mengubah data pribadi, maupun menghapus akun sesuai dengan fitur yang tersedia pada aplikasi. Pengguna juga dapat menghentikan penggunaan layanan kapan saja.",
              ),

              _section(
                icon: Icons.update_outlined,
                title: "8. Perubahan Kebijakan",
                content:
                    "Kebijakan Privasi ini dapat diperbarui sewaktu-waktu untuk mengikuti perkembangan layanan maupun perubahan regulasi. Perubahan akan berlaku sejak dipublikasikan pada aplikasi.",
              ),

              const SizedBox(height: 28),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: primaryBlue.withOpacity(.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      color: primaryBlue,
                      size: 34,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Dengan menggunakan aplikasi SpotKusta, Anda menyetujui pengumpulan dan penggunaan data sesuai dengan Kebijakan Privasi ini.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Saya Mengerti",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: const [
          Icon(
            Icons.privacy_tip_outlined,
            color: Colors.white,
            size: 54,
          ),
          SizedBox(height: 14),
          Text(
            "Kebijakan Privasi",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Privasi Anda penting bagi kami. Pelajari bagaimana SpotKusta mengumpulkan, menggunakan, dan melindungi data pengguna.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          SizedBox(height: 18),
          Text(
            "Terakhir diperbarui: Juli 2026",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          )
        ],
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: primaryBlue.withOpacity(.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: primaryBlue,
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    height: 1.6,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}