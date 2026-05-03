import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../modelos/evento_ticketmaster.dart';

/// Construye los marcadores del usuario y de los eventos en el mapa.
List<Marker> construirMarcadores({
  required Position? usuario,
  required List<EventoTicketmaster> eventos,
  required void Function(EventoTicketmaster evento) alTocarEvento,
}) {
  final marcadores = <Marker>[];

  if (usuario != null) {
    marcadores.add(
      Marker(
        point: LatLng(usuario.latitude, usuario.longitude),
        width: 50,
        height: 50,
        child: const Icon(
          Icons.my_location,
          color: Color.fromARGB(255, 243, 33, 75),
          size: 40,
        ),
      ),
    );
  }

  for (final evento in eventos) {
    final punto = evento.ubicacionVenue;
    if (punto == null) continue;

    marcadores.add(
      Marker(
        point: punto,
        width: 50,
        height: 50,
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 40,
          ),
          onPressed: () => alTocarEvento(evento),
        ),
      ),
    );
  }

  return marcadores;
}
