import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingService {
  static const String _baseUrl =
    "https://nominatim.openstreetmap.org/search";

  Future<LatLng?> searchLocation(String query) async {
    if (query.trim().isEmpty) return null;
    final uri = Uri.parse(
      "$_baseUrl?q=${Uri.encodeComponent(query)}&format=jsonv2&limit=1",
    );
    final response = await http.get(
      uri,
      headers: {
        "User-Agent": "SpotKusta/1.0",
      },
    );
    if (response.statusCode != 200) {
      throw Exception("Gagal mencari lokasi");
    }
    final List data = jsonDecode(response.body);
    if (data.isEmpty) {
      return null;
    }
    return LatLng(
      double.parse(data[0]["lat"]),
      double.parse(data[0]["lon"]),
    );
  }
}