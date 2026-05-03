import 'dart:convert';

import 'package:http/http.dart' as http;

import '../configuraciones/app_config.dart';
import '../modelos/evento_ticketmaster.dart';

/// Consumo de la API Discovery de Ticketmaster.
class TicketmasterService {
  Future<List<EventoTicketmaster>> buscarEventosCercanos({
    required double latitud,
    required double longitud,
  }) async {
    final url = Uri.parse(
      '${AppConfig.ticketmasterEventsUrl}'
      '?apikey=${AppConfig.ticketmasterApiKey}'
      '&latlong=$latitud,$longitud'
      '&radius=${AppConfig.radioKm}'
      '&unit=km',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) return [];

      final data = json.decode(response.body) as Map<String, dynamic>;
      final embedded = data['_embedded'];
      if (embedded == null) return [];

      final events = embedded['events'];
      if (events is! List) return [];

      return events
          .whereType<Map<String, dynamic>>()
          .map(EventoTicketmaster.new)
          .toList();
    } catch (e) {
      // ignore: avoid_print
      print('Error consumiendo la API: $e');
      return [];
    }
  }
}
