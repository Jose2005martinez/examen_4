
class AppConfig {
  AppConfig._();

  static const String ticketmasterApiKey =
      'u6jkZEjVmqVj9Bsxxc6wGxVCxShZOxpP';

  static const String ticketmasterEventsUrl =
      'https://app.ticketmaster.com/discovery/v2/events.json';

  /// Radio de búsqueda de eventos alrededor del usuario.
  static const int radioKm = 10;

  static const String openStreetMapTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const String userAgentPackageName = 'com.tu_dominio.app';

  /// Centro por defecto del mapa (Bogotá) cuando aún no hay GPS ni búsqueda.
  static const double mapaDefaultLat = 4.6097;
  static const double mapaDefaultLon = -74.0817;
  static const double mapaZoomSinUbicacion = 5;
  static const double mapaZoomConUbicacion = 13;

  /// Nominatim exige un User-Agent identificable (uso moderado).
  static const String nominatimUserAgent =
      'MapasEventosUni/1.0 (mapas-flutter; educativo)';
}
