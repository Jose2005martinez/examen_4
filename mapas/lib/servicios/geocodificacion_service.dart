import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../configuraciones/app_config.dart';

/// Geocodificación de ciudades/lugares con la API pública Nominatim
class GeocodificacionService {
  Future<LatLng?> buscarLugar(String consulta) async {
    final q = consulta.trim();
    if (q.isEmpty) return null;

    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search'
      '?q=${Uri.encodeComponent(q)}'
      '&format=json'
      '&limit=1',
    );

    try {
      final response = await http.get(
        uri,
        headers: {'User-Agent': AppConfig.nominatimUserAgent},
      );
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      if (data is! List || data.isEmpty) return null;

      final first = data.first;
      if (first is! Map<String, dynamic>) return null;

      final lat = double.tryParse(first['lat']?.toString() ?? '');
      final lon = double.tryParse(first['lon']?.toString() ?? '');
      if (lat == null || lon == null) return null;

      return LatLng(lat, lon);
    } catch (_) {
      return null;
    }
  }
}
