import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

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
          "Ketentuan Layanan",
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
                icon: Icons.app_registration,
                title: "1. Penggunaan Aplikasi",
                content:
                    "SpotKusta merupakan aplikasi edukasi yang menyediakan informasi mengenai penyakit kusta, lokasi fasilitas kesehatan, serta fitur pendukung lainnya. Aplikasi ini dibuat sebagai media informasi dan tidak dimaksudkan untuk menggantikan konsultasi, diagnosis, maupun penanganan medis oleh tenaga kesehatan profesional.",
              ),

              _section(
                icon: Icons.person_outline,
                title: "2. Akun Pengguna",
                content:
                    "Pengguna bertanggung jawab menjaga kerahasiaan akun, alamat email, dan kata sandi yang digunakan untuk mengakses aplikasi. Segala aktivitas yang terjadi melalui akun pengguna menjadi tanggung jawab pemilik akun.",
              ),

              _section(
                icon: Icons.health_and_safety_outlined,
                title: "3. Informasi Kesehatan",
                content:
                    "Seluruh informasi kesehatan yang tersedia di dalam aplikasi bertujuan untuk memberikan edukasi kepada masyarakat. Informasi tersebut tidak dapat dijadikan sebagai dasar tunggal dalam menentukan diagnosis ataupun pengobatan tanpa berkonsultasi dengan tenaga medis.",
              ),

              _section(
                icon: Icons.location_on_outlined,
                title: "4. Lokasi Fasilitas Kesehatan",
                content:
                    "Data lokasi fasilitas kesehatan ditampilkan berdasarkan sumber data yang tersedia dan dapat berubah sewaktu-waktu. SpotKusta tidak menjamin seluruh informasi lokasi selalu lengkap, akurat, maupun terbaru.",
              ),

              _section(
                icon: Icons.gpp_good_outlined,
                title: "5. Tanggung Jawab Pengguna",
                content:
                    "Pengguna setuju untuk menggunakan aplikasi secara bijaksana dan tidak melakukan tindakan yang melanggar hukum, merusak sistem, mengganggu layanan, maupun menyalahgunakan fitur yang tersedia di dalam aplikasi.",
              ),

              _section(
                icon: Icons.block_outlined,
                title: "6. Larangan Penggunaan",
                content:
                    "Pengguna dilarang menggunakan aplikasi untuk tujuan penipuan, penyebaran informasi palsu, aktivitas yang melanggar hukum, maupun tindakan lain yang dapat merugikan pengguna lain ataupun pengembang aplikasi.",
              ),

              _section(
                icon: Icons.security_outlined,
                title: "7. Pembatasan Tanggung Jawab",
                content:
                    "Pengembang SpotKusta tidak bertanggung jawab atas kerugian yang timbul akibat penggunaan informasi di dalam aplikasi tanpa melakukan konsultasi kepada tenaga kesehatan. Keputusan medis tetap menjadi tanggung jawab pengguna bersama tenaga kesehatan yang menangani.",
              ),

              _section(
                icon: Icons.update,
                title: "8. Perubahan Ketentuan",
                content:
                    "Ketentuan layanan ini dapat diperbarui sewaktu-waktu untuk meningkatkan kualitas layanan maupun menyesuaikan dengan perubahan regulasi. Perubahan akan mulai berlaku sejak dipublikasikan pada aplikasi.",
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
                      Icons.info_outline,
                      color: primaryBlue,
                      size: 34,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Dengan menggunakan aplikasi SpotKusta, Anda dianggap telah membaca, memahami, dan menyetujui seluruh Ketentuan Layanan yang berlaku.",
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
            Icons.description_outlined,
            color: Colors.white,
            size: 54,
          ),
          SizedBox(height: 14),
          Text(
            "Ketentuan Layanan",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Harap membaca ketentuan berikut sebelum menggunakan aplikasi SpotKusta.",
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