import 'package:latlong2/latlong.dart';

/// Representa un evento devuelto por la API de Ticketmaster.
class EventoTicketmaster {
  EventoTicketmaster(this._json);

  final Map<String, dynamic> _json;

  Map<String, dynamic> get raw => _json;

  String get nombre => _json['name'] as String? ?? 'Evento sin nombre';

  String get fecha {
    final start = _json['dates']?['start'];
    if (start == null) return 'Sin fecha';
    return start['localDate'] as String? ?? 'Sin fecha';
  }

  String get hora {
    final start = _json['dates']?['start'];
    if (start == null) return 'Sin hora';
    return start['localTime'] as String? ?? 'Sin hora';
  }

  String get estado {
    final status = _json['status'];
    if (status == null) return 'Desconocido';
    return status['code'] as String? ?? 'Desconocido';
  }

  /// Coordenadas del primer venue del evento, si existen.
  LatLng? get ubicacionVenue {
    final venues = _json['_embedded']?['venues'];
    if (venues is! List || venues.isEmpty) return null;
    final first = venues[0];
    if (first is! Map) return null;
    final location = first['location'];
    if (location is! Map) return null;
    final lat = double.tryParse(location['latitude']?.toString() ?? '') ?? 0;
    final lon = double.tryParse(location['longitude']?.toString() ?? '') ?? 0;
    return LatLng(lat, lon);
  }
}
