import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/scan_session.dart';
import '../../widgets/step_indicator.dart';
import 'dart:io';
import '../../services/tflite_ml_service.dart';

class DetectDataPage extends StatefulWidget {
  final ScanSession session;

  const DetectDataPage({super.key, required this.session});

  @override
  State<DetectDataPage> createState() => _DetectDataPageState();
}

class _DetectDataPageState extends State<DetectDataPage> {
  final _formKey = GlobalKey<FormState>();
  final _nikController = TextEditingController();
  final _namaController = TextEditingController();
  final _usiaController = TextEditingController();
  final _alamatController = TextEditingController();
  String? _jenisKelamin;

  bool _isAnalyzing = false;

  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    _usiaController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _submitAndAnalyze() async {
    if (!_formKey.currentState!.validate()) return;
    if (_jenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jenis kelamin wajib dipilih')),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    final updatedSession = widget.session.copyWith(
      nik: _nikController.text.trim(),
      namaLengkap: _namaController.text.trim(),
      jenisKelamin: _jenisKelamin,
      usia: _usiaController.text.trim(),
      alamat: _alamatController.text.trim(),
    );
  try {
  final ml = TfliteMlService();

  final result = await ml.predictImageFile(
    File(widget.session.imagePath),
  );

  final resultSession = updatedSession.copyWith(
    riskLabel: result.label,
    confidence: result.confidence,
    riskLevel: result.riskLevel,
  );

  ml.dispose();

  if (!mounted) return;

  setState(() => _isAnalyzing = false);

  context.go(
    '/detect/result',
    extra: resultSession,
  );
} catch (e) {
  if (!mounted) return;

  setState(() => _isAnalyzing = false);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text("Analisis gagal: $e"),
    ),
  );
}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.go('/home'),
                        icon: const Icon(Icons.close),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Data Pasien',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const StepIndicator(currentStep: 2),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPrivacyNotice(),
                      const SizedBox(height: 20),

                      _buildFieldLabel('Nomor Induk Kependudukan (NIK)'),
                      _buildTextField(
                        controller: _nikController,
                        hint: 'Masukkan 16 digit NIK',
                        keyboardType: TextInputType.number,
                        maxLength: 16,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'NIK wajib diisi';
                          }
                          if (value.trim().length != 16) {
                            return 'NIK harus 16 digit';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Nama Lengkap'),
                      _buildTextField(
                        controller: _namaController,
                        hint: 'Masukkan Nama Lengkap',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama lengkap wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Jenis Kelamin'),
                                _buildGenderDropdown(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Usia (Tahun)'),
                                _buildTextField(
                                  controller: _usiaController,
                                  hint: 'Contoh: 20',
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Wajib diisi';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Alamat Lengkap'),
                      _buildTextField(
                        controller: _alamatController,
                        hint: 'Masukkan Alamat Lengkap',
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Alamat wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isAnalyzing ? null : _submitAndAnalyze,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1560D4),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isAnalyzing
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Lanjut ke Analisis',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffEAF1FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xff1560D4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lock_outline, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privasi Data Medis',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 4),
                Text(
                  'Seluruh data Anda dienkripsi secara end-to-end. Kami berkomitmen menjaga kerahasiaan riwayat kesehatan Anda sesuai standar medis nasional.',
                  style: TextStyle(fontSize: 12.5, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
          color: Color(0xFF424242),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
      style: const TextStyle(color: Color(0xFF424242)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFF878787),
          fontSize: 13.5,
        ),
        counterText: '',
        filled: true,
        fillColor: const Color(0xffF3F4F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xff1560D4), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _jenisKelamin,
      style: const TextStyle(color: Color(0xFF424242), fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Pilih jenis kelamin',
        hintStyle: const TextStyle(
          color: Color(0xFF878787),
          fontSize: 13,
        ),
        filled: true,
        fillColor: const Color(0xffF3F4F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
        DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
      ],
      onChanged: (value) => setState(() => _jenisKelamin = value),
    );
  }
}