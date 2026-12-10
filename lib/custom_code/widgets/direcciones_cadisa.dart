// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:geolocator/geolocator.dart';
import '/auth/firebase_auth/auth_util.dart';

DocumentReference<Map<String, dynamic>>? libretaCadisaActual() {
  if (currentUserUid.isEmpty) return null;
  return FirebaseFirestore.instance
      .collection('direcciones')
      .doc(currentUserUid);
}

String textoDireccionCadisa(Map<String, dynamic> datos) => [
      for (final campo in ['provincia', 'canton', 'senas'])
        if (datos[campo] is String && (datos[campo] as String).isNotEmpty)
          datos[campo] as String,
      if (datos['ubicacion'] is GeoPoint) ...[
        'Ubicación ${(datos['ubicacion'] as GeoPoint).latitude.toStringAsFixed(6)}, '
            '${(datos['ubicacion'] as GeoPoint).longitude.toStringAsFixed(6)}',
      ],
    ].join(' · ');

class DireccionesCadisa extends StatefulWidget {
  const DireccionesCadisa({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  State<DireccionesCadisa> createState() => _DireccionesCadisaState();
}

class _DireccionesCadisaState extends State<DireccionesCadisa> {
  late final _libreta = libretaCadisaActual();
  late final _principal = _libreta?.snapshots();
  late final _direcciones =
      _libreta?.collection('entradas').orderBy('creadaEn').snapshots();
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _provincia = TextEditingController();
  final _canton = TextEditingController();
  final _senas = TextEditingController();
  GeoPoint? _ubicacion;
  bool _guardando = false;
  bool _ubicando = false;
  String? _mensaje;

  @override
  void dispose() {
    _nombre.dispose();
    _provincia.dispose();
    _canton.dispose();
    _senas.dispose();
    super.dispose();
  }

  Future<void> _ubicar() async {
    setState(() {
      _ubicando = true;
      _mensaje = null;
    });
    try {
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        throw StateError('El permiso de ubicación está desactivado.');
      }
      final punto = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(timeLimit: Duration(seconds: 12)),
      );
      if (mounted)
        setState(() => _ubicacion = GeoPoint(punto.latitude, punto.longitude));
    } catch (_) {
      if (mounted) {
        setState(() => _mensaje =
            'No se pudo obtener la ubicación. Podés escribir la dirección.');
      }
    } finally {
      if (mounted) setState(() => _ubicando = false);
    }
  }

  Future<void> _guardar() async {
    final libreta = _libreta;
    if (libreta == null ||
        _guardando ||
        _ubicando ||
        !_formulario.currentState!.validate()) return;
    final nueva = libreta.collection('entradas').doc();
    final datos = {
      'nombre': _nombre.text.trim(),
      'provincia': _provincia.text.trim(),
      'canton': _canton.text.trim(),
      'senas': _senas.text.trim(),
      if (_ubicacion != null) 'ubicacion': _ubicacion,
      'creadaEn': FieldValue.serverTimestamp(),
    };
    setState(() {
      _guardando = true;
      _mensaje = null;
    });
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final actual = (await tx.get(libreta)).data();
        tx.set(nueva, datos);
        if (actual == null) tx.set(libreta, {'principalId': nueva.id});
      });
      if (!mounted) return;
      for (final campo in [_nombre, _provincia, _canton, _senas]) {
        campo.clear();
      }
      setState(() {
        _ubicacion = null;
        _mensaje = 'Dirección guardada.';
      });
    } on FirebaseException {
      if (mounted)
        setState(() => _mensaje = 'No se pudo guardar la dirección.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _marcar(String id) async {
    try {
      await _libreta!.set({'principalId': id});
      if (mounted)
        setState(() => _mensaje = 'Dirección principal actualizada.');
    } on FirebaseException {
      if (mounted)
        setState(() => _mensaje = 'No se pudo marcar la dirección principal.');
    }
  }

  Widget _campo(TextEditingController controller, String etiqueta, int limite,
      {required bool obligatorio}) {
    return TextFormField(
      controller: controller,
      maxLength: limite,
      enabled: !_guardando,
      decoration: InputDecoration(
          labelText: etiqueta,
          counterText: '',
          border: const OutlineInputBorder()),
      validator: (valor) => obligatorio && (valor ?? '').trim().isEmpty
          ? 'Completá este campo'
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Scaffold(
        backgroundColor: tema.primaryBackground,
        appBar: AppBar(
          title: const Text('Mis direcciones'),
          backgroundColor: tema.secondaryBackground,
          foregroundColor: tema.primaryText,
        ),
        body: _libreta == null
            ? const Center(
                child: Text('Iniciá sesión para consultar tus direcciones.'))
            : SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: _principal,
                      builder: (context, principal) =>
                          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: _direcciones,
                        builder: (context, direcciones) {
                          if (principal.hasError || direcciones.hasError)
                            return const Text(
                                'No se pudieron cargar tus direcciones.');
                          if (!principal.hasData || !direcciones.hasData)
                            return const LinearProgressIndicator();
                          final id = principal.data?.data()?['principalId'];
                          final docs = direcciones.data!.docs;
                          if (docs.isEmpty)
                            return const Text(
                                'Aún no tenés direcciones guardadas.');
                          return Column(
                            children: [
                              for (final direccion in docs)
                                Card(
                                  color: tema.secondaryBackground,
                                  child: ListTile(
                                    leading: Icon(Icons.place_outlined,
                                        color: tema.primary),
                                    title: Text(
                                        direccion.data()['nombre'] as String),
                                    subtitle: Text(
                                        textoDireccionCadisa(direccion.data())),
                                    trailing: direccion.id == id
                                        ? const Chip(label: Text('Principal'))
                                        : IconButton(
                                            tooltip: 'Marcar como principal',
                                            icon: const Icon(Icons.star_border),
                                            onPressed: () =>
                                                _marcar(direccion.id),
                                          ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Agregar dirección', style: tema.titleMedium),
                    const SizedBox(height: 10),
                    Form(
                      key: _formulario,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _campo(_nombre, 'Nombre (casa, oficina, bodega)', 60,
                              obligatorio: true),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                  child: _campo(_provincia, 'Provincia', 80,
                                      obligatorio: _ubicacion == null)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _campo(_canton, 'Cantón', 80,
                                      obligatorio: _ubicacion == null)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _campo(_senas, 'Señas exactas', 500,
                              obligatorio: _ubicacion == null),
                          OutlinedButton.icon(
                            onPressed: _guardando || _ubicando ? null : _ubicar,
                            icon: const Icon(Icons.my_location),
                            label: Text(_ubicando
                                ? 'Buscando ubicación…'
                                : 'Usar mi ubicación actual'),
                          ),
                          if (_ubicacion != null)
                            TextButton(
                              onPressed: _guardando
                                  ? null
                                  : () => setState(() => _ubicacion = null),
                              child: const Text('Ubicación lista. Quitar'),
                            ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: tema.primary),
                            onPressed:
                                _guardando || _ubicando ? null : _guardar,
                            child: Text(_guardando
                                ? 'Guardando…'
                                : 'Guardar dirección'),
                          ),
                          if (_mensaje != null) Text(_mensaje!),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
