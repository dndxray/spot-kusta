class ScanSession {
  final String imagePath;

  final String? nik;
  final String? namaLengkap;
  final String? jenisKelamin;
  final String? usia;
  final String? alamat;


  final String? riskLabel; 
  final double? confidence; 
  final String? riskLevel; 

  const ScanSession({
    required this.imagePath,
    this.nik,
    this.namaLengkap,
    this.jenisKelamin,
    this.usia,
    this.alamat,
    this.riskLabel,
    this.confidence,
    this.riskLevel,
  });

  ScanSession copyWith({
    String? nik,
    String? namaLengkap,
    String? jenisKelamin,
    String? usia,
    String? alamat,
    String? riskLabel,
    double? confidence,
    String? riskLevel,
  }) {
    return ScanSession(
      imagePath: imagePath,
      nik: nik ?? this.nik,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      usia: usia ?? this.usia,
      alamat: alamat ?? this.alamat,
      riskLabel: riskLabel ?? this.riskLabel,
      confidence: confidence ?? this.confidence,
      riskLevel: riskLevel ?? this.riskLevel,
    );
  }
}