import 'package:cloud_firestore/cloud_firestore.dart';

class RiwayatModel {
  final String id;
  final String uid;
  final String prediction;
  final String riskLevel;
  final double confidence;
  final String bodyPart;
  final String recommendation;
  final String? imageUrl;
  final Timestamp? createdAt;

  const RiwayatModel({
    required this.id,
    required this.uid,
    required this.prediction,
    required this.riskLevel,
    required this.confidence,
    required this.bodyPart,
    required this.recommendation,
    this.imageUrl,
    this.createdAt,
  });

  factory RiwayatModel.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();

    return RiwayatModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      prediction: data['prediction'] ?? '-',
      riskLevel: data['riskLevel'] ?? 'Risiko Rendah',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
      bodyPart: data['bodyPart'] ?? '-',
      recommendation: data['recommendation'] ?? '-',
      imageUrl: data['imageUrl'] as String?,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'prediction': prediction,
      'riskLevel': riskLevel,
      'confidence': confidence,
      'bodyPart': bodyPart,
      'recommendation': recommendation,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
    };
  }
}