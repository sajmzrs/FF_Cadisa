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

import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '/auth/firebase_auth/auth_util.dart';

const _limite = 5;
const _maximoBytes = 5 * 1024 * 1024;

class FotoBorradorCadisa {
  const FotoBorradorCadisa(this.nombre, this.bytes, this.tipo);

  final String nombre;
  final Uint8List bytes;
  final String tipo;
}

_FotosCotizacionCadisaState? _selectorActual;

List<FotoBorradorCadisa> tomarFotosBorradorCadisa(String uid) {
  final selector = _selectorActual;
  if (selector == null || uid.isEmpty || selector._uid != uid) return [];
  return List.of(selector._fotos);
}

Reference _fotoRef(String uid, String solicitud, String archivo) =>
    FirebaseStorage.instance.ref('solicitudes_fotos/$uid/$solicitud/$archivo');

Future<List<String>> guardarFotosSolicitudCadisa(
  String uid,
  String solicitud,
  List<FotoBorradorCadisa> fotos,
) async {
  final adjuntos = <String>[];
  for (final foto in fotos) {
    final archivo = '${adjuntos.length + 1}';
    await _fotoRef(uid, solicitud, archivo).putData(
      foto.bytes,
      SettableMetadata(contentType: foto.tipo),
    );
    adjuntos.add(archivo);
  }
  return adjuntos;
}

String? _tipoFoto(Uint8List bytes) {
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    return 'image/png';
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  return null;
}

class FotosCotizacionCadisa extends StatefulWidget {
  const FotosCotizacionCadisa({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  State<FotosCotizacionCadisa> createState() => _FotosCotizacionCadisaState();
}

class _FotosCotizacionCadisaState extends State<FotosCotizacionCadisa> {
  final _uid = currentUserUid;
  final _fotos = <FotoBorradorCadisa>[];
  bool _seleccionando = false;
  String? _mensaje;

  @override
  void initState() {
    super.initState();
    _selectorActual = this;
  }

  @override
  void dispose() {
    if (identical(_selectorActual, this)) _selectorActual = null;
    super.dispose();
  }

  Future<void> _elegir() async {
    setState(() {
      _seleccionando = true;
      _mensaje = null;
    });
    try {
      final archivos = await openFiles(acceptedTypeGroups: [
        const XTypeGroup(
          label: 'Fotos PNG y JPEG',
          extensions: ['png', 'jpg', 'jpeg'],
          mimeTypes: ['image/png', 'image/jpeg'],
          uniformTypeIdentifiers: ['public.png', 'public.jpeg'],
        ),
      ]);
      final nuevas = <FotoBorradorCadisa>[];
      var omitidas = false;
      for (final archivo in archivos) {
        if (nuevas.length + _fotos.length >= _limite ||
            await archivo.length() > _maximoBytes) {
          omitidas = true;
          continue;
        }
        final bytes = await archivo.readAsBytes();
        final tipo = _tipoFoto(bytes);
        if (tipo == null || bytes.length > _maximoBytes) {
          omitidas = true;
          continue;
        }
        nuevas.add(FotoBorradorCadisa(archivo.name, bytes, tipo));
      }
      if (mounted) {
        setState(() {
          _fotos.addAll(nuevas);
          if (omitidas)
            _mensaje =
                'Podés adjuntar hasta 5 fotos JPG o PNG de 5 MB cada una.';
        });
      }
    } catch (_) {
      if (mounted) setState(() => _mensaje = 'No se pudieron abrir las fotos.');
    } finally {
      if (mounted) setState(() => _seleccionando = false);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              onPressed:
                  _seleccionando || _uid.isEmpty || _fotos.length >= _limite
                      ? null
                      : _elegir,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label:
                  Text(_seleccionando ? 'Abriendo fotos…' : 'Adjuntar fotos'),
            ),
            Text(
                _mensaje ??
                    '${_fotos.length} de 5 fotos · JPG o PNG, hasta 5 MB por foto',
                style: FlutterFlowTheme.of(context).bodySmall),
            if (_fotos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final foto in _fotos)
                      Stack(
                        children: [
                          Image.memory(foto.bytes,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              cacheWidth: 144,
                              semanticLabel: foto.nombre,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox(width: 72, height: 72)),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Material(
                              color: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _seleccionando
                                    ? null
                                    : () => setState(() {
                                          _fotos.remove(foto);
                                          _mensaje = null;
                                        }),
                                child: Semantics(
                                  label: 'Quitar ${foto.nombre}',
                                  button: true,
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.close, size: 18),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      );
}

class FotosSolicitudCadisa extends StatelessWidget {
  const FotosSolicitudCadisa({
    super.key,
    required this.uid,
    required this.solicitud,
    required this.archivos,
  });

  final String uid;
  final String solicitud;
  final Object? archivos;

  @override
  Widget build(BuildContext context) {
    final lista = archivos;
    if (lista is! List) return const SizedBox.shrink();
    final fotos = [
      for (final numero in const ['1', '2', '3', '4', '5'])
        if (lista.contains(numero)) numero,
    ];
    if (fotos.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fotos del área',
              style: FlutterFlowTheme.of(context).titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final foto in fotos)
                _FotoGuardada(
                  key: ValueKey('$uid/$solicitud/$foto'),
                  referencia: _fotoRef(uid, solicitud, foto),
                  numero: foto,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FotoGuardada extends StatefulWidget {
  const _FotoGuardada(
      {super.key, required this.referencia, required this.numero});

  final Reference referencia;
  final String numero;

  @override
  State<_FotoGuardada> createState() => _FotoGuardadaState();
}

class _FotoGuardadaState extends State<_FotoGuardada> {
  late Future<Uint8List?> _foto = widget.referencia.getData(_maximoBytes);

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
        future: _foto,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox.square(
                dimension: 76,
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ));
          }
          final bytes = snapshot.data;
          if (bytes == null) {
            return IconButton(
              onPressed: () => setState(
                  () => _foto = widget.referencia.getData(_maximoBytes)),
              tooltip: 'Reintentar foto ${widget.numero}',
              icon: const Icon(Icons.broken_image_outlined),
            );
          }
          return InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => Dialog(
                child: Stack(
                  children: [
                    InteractiveViewer(
                        child: Image.memory(bytes, fit: BoxFit.contain)),
                    Positioned(top: 0, right: 0, child: CloseButton()),
                  ],
                ),
              ),
            ),
            child: Image.memory(bytes,
                width: 76,
                height: 76,
                fit: BoxFit.cover,
                cacheWidth: 152,
                semanticLabel: 'Abrir foto ${widget.numero}',
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined)),
          );
        },
      );
}
