import 'dart:convert';
import 'package:http/http.dart' as http;

class HospitalServiceException implements Exception {
  final String message;
  const HospitalServiceException(this.message);

  @override
  String toString() => message;
}

class Hospital {
  final String id;
  final String name;
  final double lat;
  final double lon;
  final String? address;
  final String type;
  final String? phone;
  final bool openNow24h;

  const Hospital({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.type,
    this.address,
    this.phone,
    this.openNow24h = false,
  });

  factory Hospital.fromOverpassElement(Map<String, dynamic> element) {
    final tags = (element['tags'] as Map<String, dynamic>?) ?? {};

    final lat = (element['lat'] ?? element['center']?['lat']) as num?;
    final lon = (element['lon'] ?? element['center']?['lon']) as num?;

    final addressParts = [
      tags['addr:street'],
      tags['addr:housenumber'],
      tags['addr:subdistrict'],
      tags['addr:city'],
    ].whereType<String>().where((s) => s.trim().isNotEmpty);

    return Hospital(
      id: '${element['type']}/${element['id']}',
      name: (tags['name'] as String?) ?? 'Fasilitas Kesehatan',
      lat: lat?.toDouble() ?? 0.0,
      lon: lon?.toDouble() ?? 0.0,
      type: tags['amenity'] as String? ?? 'hospital',
      address: addressParts.isEmpty ? null : addressParts.join(', '),
      phone: tags['phone'] as String? ?? tags['contact:phone'] as String?,
      openNow24h: tags['opening_hours'] == '24/7',
    );
  }
}
class HospitalService {
  static const _endpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];

  Future<List<Hospital>> searchNearby({
    required double lat,
    required double lon,
    double radiusMeters = 3000,
  }) async {

    final query = '''
      [out:json][timeout:15];
      (
        node["amenity"="hospital"](around:$radiusMeters,$lat,$lon);
        way["amenity"="hospital"](around:$radiusMeters,$lat,$lon);
        node["amenity"="clinic"](around:$radiusMeters,$lat,$lon);
        way["amenity"="clinic"](around:$radiusMeters,$lat,$lon);
      );
      out center tags;
    ''';

    http.Response? response;
    Object? lastError;

    for (final endpoint in _endpoints) {
      try {
        response = await http
            .post(
              Uri.parse(endpoint),
              headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
                'User-Agent': 'SpotKusta/1.0 (Flutter app)',
              },
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 15));
        if (response.statusCode == 200) break;
      } catch (e) {
        lastError = e;
        continue; 
      }
    }

    if (response == null || response.statusCode != 200) {
      throw HospitalServiceException(
        'Gagal menghubungi server peta. Cek koneksi internet: ${lastError ?? "server sedang sibuk"}',
      );
    }

    final Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw HospitalServiceException('Gagal membaca respons server peta: $e');
    }

    final elements = (data['elements'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    final hospitals = elements
        .map(Hospital.fromOverpassElement)
        .where((h) => h.lat != 0.0 && h.lon != 0.0)
        .toList();

    return hospitals;
  }
}