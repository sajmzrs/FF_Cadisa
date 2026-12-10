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

import '/components/rating_chip_widget.dart';
import '/flutter_flow/flutter_flow_widgets.dart';

class CalificacionServicioCadisa extends StatefulWidget {
  const CalificacionServicioCadisa({
    super.key,
    this.width,
    this.height,
    required this.solicitudId,
    required this.titulo,
  });

  final double? width;
  final double? height;
  final String solicitudId;
  final String titulo;

  @override
  State<CalificacionServicioCadisa> createState() =>
      _CalificacionServicioCadisaState();
}

class _CalificacionServicioCadisaState
    extends State<CalificacionServicioCadisa> {
  static const aspectos = [
    'Puntualidad',
    'Amabilidad',
    'Calidad',
    'Limpieza final',
    'Precio'
  ];
  final _comentario = TextEditingController();
  final _marcados = <String>{};
  var _estrellas = 0;
  var _guardando = false;
  String? _error;

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_estrellas == 0 || _guardando) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    final referencia = FirebaseFirestore.instance
        .collection('calificaciones')
        .doc(widget.solicitudId);
    try {
      await FirebaseFirestore.instance.runTransaction((transaccion) async {
        if ((await transaccion.get(referencia)).exists) return;
        transaccion.set(referencia, {
          'solicitudId': widget.solicitudId,
          'estrellas': _estrellas,
          'aspectos': _marcados.toList(),
          'comentario': _comentario.text.trim(),
          'creadaEn': FieldValue.serverTimestamp(),
        });
      });
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException {
      if (mounted) {
        setState(() =>
            _error = 'No se pudo guardar la calificación. Volvé a intentarlo.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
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
          backgroundColor: tema.secondaryBackground,
          foregroundColor: tema.primaryText,
          title: const Text('Calificar servicio'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ListTile(
                leading: Icon(Icons.cleaning_services_outlined,
                    color: tema.secondary),
                title: Text(widget.titulo, style: tema.titleMedium),
                subtitle:
                    Text('SOL-${widget.solicitudId}', style: tema.bodySmall),
                tileColor: tema.secondaryBackground,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(height: 24),
              Center(
                  child: Text('¿Cómo fue tu experiencia?',
                      style: tema.titleMedium)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var numero = 1; numero <= 5; numero++)
                    IconButton(
                      tooltip: numero == 1 ? '1 estrella' : '$numero estrellas',
                      color: tema.secondary,
                      icon: Icon(numero <= _estrellas
                          ? Icons.star
                          : Icons.star_border),
                      onPressed: _guardando
                          ? null
                          : () => setState(() => _estrellas = numero),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text('¿Qué te gustó?', style: tema.bodyMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final aspecto in aspectos)
                    InkWell(
                      borderRadius: BorderRadius.circular(100),
                      onTap: _guardando
                          ? null
                          : () => setState(() {
                                if (!_marcados.remove(aspecto))
                                  _marcados.add(aspecto);
                              }),
                      child: RatingChipWidget(
                          label: aspecto,
                          selected: _marcados.contains(aspecto)),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _comentario,
                enabled: !_guardando,
                minLines: 3,
                maxLines: 5,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Comentario opcional',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null)
                Text(_error!, style: TextStyle(color: tema.error)),
              const SizedBox(height: 12),
              FFButtonWidget(
                onPressed: _estrellas == 0 || _guardando ? null : _enviar,
                text: _guardando ? 'Guardando…' : 'Enviar calificación',
                options: FFButtonOptions(
                  height: 48,
                  color: tema.primary,
                  disabledColor: tema.alternate,
                  textStyle: tema.titleSmall
                      .override(color: tema.info, letterSpacing: 0),
                  elevation: 0,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
