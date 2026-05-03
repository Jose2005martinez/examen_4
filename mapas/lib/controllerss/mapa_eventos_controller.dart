import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../modelos/evento_ticketmaster.dart';
import '../servicios/geocodificacion_service.dart';
import '../servicios/ticketmaster_service.dart';
import '../servicios/ubicacion_service.dart';

/// Estado y lógica de carga del mapa de eventos.
class MapaEventosController extends ChangeNotifier {
  MapaEventosController({
    UbicacionService? ubicacionService,
    TicketmasterService? ticketmasterService,
    GeocodificacionService? geocodificacionService,
  })  : _ubicacionService = ubicacionService ?? UbicacionService(),
        _ticketmasterService = ticketmasterService ?? TicketmasterService(),
        _geocodificacionService =
            geocodificacionService ?? GeocodificacionService();

  final UbicacionService _ubicacionService;
  final TicketmasterService _ticketmasterService;
  final GeocodificacionService _geocodificacionService;

  bool _cargando = true;
  Position? _ubicacionActual;
  List<EventoTicketmaster> _eventos = [];

  bool get cargando => _cargando;
  Position? get ubicacionActual => _ubicacionActual;
  List<EventoTicketmaster> get eventos => _eventos;

  Future<void> iniciar() async {
    _cargando = true;
    notifyListeners();

    _ubicacionActual = await _ubicacionService.obtenerUbicacionActual();

    if (_ubicacionActual != null) {
      _eventos = await _ticketmasterService.buscarEventosCercanos(
        latitud: _ubicacionActual!.latitude,
        longitud: _ubicacionActual!.longitude,
      );
    } else {
      _eventos = [];
    }

    _cargando = false;
    notifyListeners();
  }

  /// Recarga eventos de Ticketmaster alrededor de un punto (filtro por zona).
  Future<void> cargarEventosEn(double latitud, double longitud) async {
    _cargando = true;
    notifyListeners();

    _eventos = await _ticketmasterService.buscarEventosCercanos(
      latitud: latitud,
      longitud: longitud,
    );

    _cargando = false;
    notifyListeners();
  }

  /// Busca la ciudad en Nominatim, centra la vista en el mapa vía callback y filtra eventos.
  /// Devuelve el centro encontrado o null si no hay resultados.
  Future<LatLng?> buscarEventosPorCiudad(String consulta) async {
    final punto = await _geocodificacionService.buscarLugar(consulta);
    if (punto == null) return null;

    await cargarEventosEn(punto.latitude, punto.longitude);
    return punto;
  }

  /// Actualiza GPS y recarga eventos alrededor de la posición actual.
  Future<Position?> irAUbicacionActual() async {
    final pos = await _ubicacionService.obtenerUbicacionActual();
    if (pos == null) return null;

    _ubicacionActual = pos;
    notifyListeners();

    await cargarEventosEn(pos.latitude, pos.longitude);
    return pos;
  }
}
