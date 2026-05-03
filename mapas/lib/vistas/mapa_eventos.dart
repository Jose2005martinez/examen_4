import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../configuraciones/app_config.dart';
import '../controllerss/mapa_eventos_controller.dart';
import '../marcador/mapas_marcadores.dart';
import '../modelos/evento_ticketmaster.dart';

class MapaEventos extends StatefulWidget {
  const MapaEventos({super.key});

  @override
  State<MapaEventos> createState() => _MapaEventosState();
}

class _MapaEventosState extends State<MapaEventos> {
  late final MapaEventosController _controller;
  late final MapController _mapController;
  final TextEditingController _busquedaController = TextEditingController();

  // Lista expandida con emojis de banderas y ciudades clave
  final List<Map<String, String>> _ciudadesOpciones = [
    {'nombre': 'Medellín', 'display': '🇨🇴 Medellín'},
    {'nombre': 'Bogotá', 'display': '🇨🇴 Bogotá'},
    {'nombre': 'Cali', 'display': '🇨🇴 Cali'},
    {'nombre': 'Barranquilla', 'display': '🇨🇴 Barranquilla'},
    {'nombre': 'Cartagena', 'display': '🇨🇴 Cartagena'},
    {'nombre': 'Pereira', 'display': '🇨🇴 Pereira'},
    {'nombre': 'Bucaramanga', 'display': '🇨🇴 Bucaramanga'},
    {'nombre': 'New York', 'display': '🇺🇸 New York'},
    {'nombre': 'Miami', 'display': '🇺🇸 Miami'},
    {'nombre': 'Los Angeles', 'display': '🇺🇸 Los Angeles'},
    {'nombre': 'Madrid', 'display': '🇪🇸 Madrid'},
    {'nombre': 'Barcelona', 'display': '🇪🇸 Barcelona'},
    {'nombre': 'Mexico City', 'display': '🇲🇽 Ciudad de México'},
    {'nombre': 'Buenos Aires', 'display': '🇦🇷 Buenos Aires'},
    {'nombre': 'Santiago', 'display': '🇨🇱 Santiago'},
    {'nombre': 'Lima', 'display': '🇵🇪 Lima'},
    {'nombre': 'London', 'display': '🇬🇧 Londres'},
    {'nombre': 'Paris', 'display': '🇫🇷 París'},
    {'nombre': 'Tokyo', 'display': '🇯🇵 Tokio'},
  ];

  // Cambiamos _ciudadSeleccionada para que sea String
  String? _valorSeleccionado;

  /// Evita que un GPS tardío quite el centro tras una búsqueda por ciudad.
  bool _usuarioBuscoCiudad = false;

  /// Solo un intento de centrar en el GPS inicial al arrancar.
  bool _centradoInicialGpsHecho = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _controller = MapaEventosController();
    _controller.addListener(_onControllerChanged);
    _controller.iniciar();
  }

  void _onControllerChanged() {
    setState(() {});
    _intentarCentrarMapaEnGpsInicial();
  }

  void _intentarCentrarMapaEnGpsInicial() {
    if (_controller.cargando) return;
    if (_usuarioBuscoCiudad || _centradoInicialGpsHecho) return;

    final u = _controller.ubicacionActual;
    if (u == null) {
      _centradoInicialGpsHecho = true;
      return;
    }

    _centradoInicialGpsHecho = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _usuarioBuscoCiudad) return;
      _mapController.move(
        LatLng(u.latitude, u.longitude),
        AppConfig.mapaZoomConUbicacion,
      );
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    _mapController.dispose();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _buscarCiudad() async {
    FocusScope.of(context).unfocus();
    final texto = _busquedaController.text.trim();
    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe una ciudad o lugar.')),
      );
      return;
    }

    final centro = await _controller.buscarEventosPorCiudad(texto);
    if (!mounted) return;

    if (centro != null) {
      _usuarioBuscoCiudad = true;
      _mapController.move(centro, AppConfig.mapaZoomConUbicacion);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró ese lugar. Prueba otro nombre.'),
        ),
      );
    }
  }

  Future<void> _irAMiUbicacion() async {
    FocusScope.of(context).unfocus();
    final pos = await _controller.irAUbicacionActual();
    if (!mounted) return;

    if (pos != null) {
      _usuarioBuscoCiudad = false;
      _mapController.move(
        LatLng(pos.latitude, pos.longitude),
        AppConfig.mapaZoomConUbicacion,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activa el GPS y concede permisos de ubicación.'),
        ),
      );
    }
  }

  void _mostrarInfoEvento(EventoTicketmaster evento) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                evento.nombre,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(height: 30),
              Text(
                ' Fecha: ${evento.fecha}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                '⏰ Horario: ${evento.hora}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                '🎟️ Estado: ${evento.estado}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cerrar',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ubicacion = _controller.ubicacionActual;
    final marcadores = construirMarcadores(
      usuario: ubicacion,
      eventos: _controller.eventos,
      alTocarEvento: _mostrarInfoEvento,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Eventos Cercanos',
          style: TextStyle(color: Color.fromARGB(255, 193, 14, 14)),
        ),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Material(
              elevation: 3,
              shadowColor: const Color.fromARGB(66, 5, 221, 217),
              borderRadius: BorderRadius.circular(28),
              color: const Color.fromARGB(255, 4, 182, 22),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Icon(
                      Icons.filter_alt_outlined,
                      color: Colors.blue.shade700,
                      size: 22,
                    ),
                  ),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        hint: Text(
                          'Seleccionar ciudad...',
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontSize: 15,
                          ),
                        ),
                        value: _valorSeleccionado,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 4,
                          ),
                        ),
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.red,
                        ), // Flecha Roja
                        items: _ciudadesOpciones.map((ciudad) {
                          return DropdownMenuItem<String>(
                            value:
                                ciudad['nombre'], // Envía el nombre limpio a la búsqueda
                            child: Text(
                              ciudad['display']!, // Muestra el nombre con la bandera
                              style: TextStyle(color: Colors.blue.shade900),
                            ),
                          );
                        }).toList(),
                        onChanged: (nuevoValor) {
                          if (nuevoValor != null) {
                            setState(() {
                              _valorSeleccionado = nuevoValor;
                              _busquedaController.text = nuevoValor;
                            });
                            _buscarCiudad(); // Se ejecuta solo al elegir
                          }
                        },
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Buscar',
                    onPressed: _controller.cargando ? null : _buscarCiudad,
                    icon: Icon(
                      Icons.search,
                      color: _controller.cargando
                          ? const Color.fromARGB(255, 231, 14, 14)
                          : Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(
                      AppConfig.mapaDefaultLat,
                      AppConfig.mapaDefaultLon,
                    ),
                    initialZoom: AppConfig.mapaZoomSinUbicacion,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: AppConfig.openStreetMapTileUrl,
                      userAgentPackageName: AppConfig.userAgentPackageName,
                    ),
                    MarkerLayer(markers: marcadores),
                  ],
                ),

                /// Ir a ubicación actual (inferior izquierda)
                Positioned(
                  left: 16,
                  bottom: 24,
                  child: Material(
                    elevation: 4,
                    shadowColor: Colors.black38,
                    shape: const CircleBorder(),
                    color: Colors.white,
                    clipBehavior: Clip.antiAlias,
                    child: IconButton(
                      tooltip: 'Mi ubicación',
                      icon: Icon(
                        Icons.my_location,
                        color: const Color.fromARGB(255, 223, 5, 34),
                      ),
                      onPressed: _controller.cargando ? null : _irAMiUbicacion,
                    ),
                  ),
                ),

                if (_controller.cargando)
                  Container(
                    color: Colors.white.withValues(alpha: 0.75),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
