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

import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/components/day_box_widget.dart';
import '/components/kpi_card_widget.dart';
import '/components/notification_item_widget.dart';
import '/components/quote_row_widget.dart';
import '/components/status_pill_widget.dart';
import '/components/step_bar2_widget.dart';
import '/components/summary_row_widget.dart';
import '/custom_code/widgets/fotos_cotizacion_cadisa.dart';

class FlujoSolicitudes extends StatelessWidget {
  const FlujoSolicitudes({
    super.key,
    this.width,
    this.height,
    required this.modo,
  });

  final double? width;
  final double? height;
  final String modo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: switch (modo) {
        'agenda' => const _Agenda(),
        'confirmacion' => _ConfirmacionSolicitud(
            codigo: GoRouterState.of(context).uri.queryParameters['codigo'],
          ),
        _ => _Solicitudes(admin: modo == 'admin', avisos: modo == 'avisos'),
      },
    );
  }
}

// Colores fijos del prototipo que no están en el tema.
const _borde = Color(0xFFE2E4DC);
const _fondoAzul = Color(0xFFE6EEF8);
const _fondoVerde = Color(0xFFEFF4DD);

const _diasCortos = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
const _letrasDias = ['L', 'K', 'M', 'J', 'V', 'S', 'D'];
const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];
const _mesesLargos = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Setiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

DateTime _horaCostaRica(DateTime hora) =>
    hora.toUtc().subtract(const Duration(hours: 6));

DateTime _diaCostaRica(DateTime hora) {
  final local = _horaCostaRica(hora);
  return DateTime.utc(local.year, local.month, local.day);
}

String _fechaCorta(DateTime fecha) =>
    '${_diasCortos[fecha.weekday - 1]} ${fecha.day} ${_meses[fecha.month - 1]}';

String _horario(String franja) =>
    franja == 'manana' ? '8:00 a. m. – 12:00 m. d.' : '1:00 p. m. – 5:00 p. m.';

// Formato del prototipo: ₡63 000 (miles separados por espacio).
String _colones(Object? monto) {
  final texto = NumberFormat.decimalPattern('en_US')
      .format(monto is num ? monto : 0)
      .replaceAll(',', ' ');
  return '₡$texto';
}

// Colores de la etiqueta de estado, iguales a los del prototipo.
StatusPillWidget _etiquetaEstado(String estado) {
  final (fondo, texto) = switch (estado) {
    'Cotización lista' => (_fondoAzul, const Color(0xFF2D6BB4)),
    'Confirmada' || 'En proceso' => (_fondoVerde, const Color(0xFF6B8510)),
    'Finalizada' => (const Color(0xFFECEDE8), const Color(0xFF6B6E6E)),
    'Cancelada' || 'Rechazada' => (
        const Color(0xFFFBEAEA),
        const Color(0xFFC0392B)
      ),
    _ => (const Color(0xFFF6F1D5), const Color(0xFF8F7F0E)),
  };
  return StatusPillWidget(bgColor: fondo, label: estado, textColor: texto);
}

Widget _tarjeta(BuildContext context, Widget child, {VoidCallback? onTap}) {
  return Material(
    color: FlutterFlowTheme.of(context).secondaryBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: _borde),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    ),
  );
}

Widget _titulo(BuildContext context, String texto) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        texto,
        style: FlutterFlowTheme.of(context)
            .bodyMedium
            .override(fontWeight: FontWeight.bold, letterSpacing: 0),
      ),
    );

Widget _textoChico(BuildContext context, String texto, {Color? color}) => Text(
      texto,
      style: FlutterFlowTheme.of(context).bodySmall.override(
            color: color ?? FlutterFlowTheme.of(context).secondaryText,
            fontSize: 12,
            letterSpacing: 0,
          ),
    );

Widget _botonPrincipal(
  BuildContext context,
  String texto,
  VoidCallback? onPressed, {
  IconData? icono,
}) {
  final tema = FlutterFlowTheme.of(context);
  return SizedBox(
    height: 52,
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: icono == null ? const SizedBox.shrink() : Icon(icono, size: 18),
      label: Text(texto),
      style: ElevatedButton.styleFrom(
        backgroundColor: tema.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: tema.primary.withOpacity(0.4),
        disabledForegroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: tema.bodyMedium.override(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          letterSpacing: 0,
        ),
      ),
    ),
  );
}

Widget _mensajeError(BuildContext context, String texto) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _textoChico(context, texto,
          color: FlutterFlowTheme.of(context).error),
    );

// Fila del detalle: ícono, etiqueta gris y valor, como en el prototipo.
Widget _filaDato(
    BuildContext context, IconData icono, String etiqueta, String valor) {
  final tema = FlutterFlowTheme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 16, color: tema.primary),
        const SizedBox(width: 8),
        SizedBox(width: 72, child: _textoChico(context, etiqueta)),
        Expanded(
          child: Text(
            valor,
            style: tema.bodySmall.override(fontSize: 12, letterSpacing: 0),
          ),
        ),
      ],
    ),
  );
}

// Diálogo de confirmación con los colores y la letra de la app.
AlertDialog _dialogo(
  BuildContext context, {
  required String titulo,
  required Widget contenido,
  required String accion,
  required VoidCallback alConfirmar,
  bool peligro = false,
}) {
  final tema = FlutterFlowTheme.of(context);
  return AlertDialog(
    backgroundColor: tema.secondaryBackground,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    title: Text(
      titulo,
      style: tema.titleMedium.override(
        fontWeight: FontWeight.bold,
        letterSpacing: 0,
      ),
    ),
    content: contenido,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(
          'Volver',
          style: tema.bodyMedium.override(
            color: tema.secondaryText,
            letterSpacing: 0,
          ),
        ),
      ),
      FilledButton(
        onPressed: alConfirmar,
        style: FilledButton.styleFrom(
          backgroundColor: peligro ? tema.error : tema.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          accion,
          style: tema.bodyMedium.override(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0,
          ),
        ),
      ),
    ],
  );
}

// Pantalla final del envío: círculo verde, código y acceso a Mis solicitudes.
class _SolicitudEnviada extends StatelessWidget {
  const _SolicitudEnviada({required this.codigo, this.conInicio = false});

  final String codigo;
  final bool conInicio;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: _fondoVerde,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 52, color: tema.secondary),
          ),
          const SizedBox(height: 20),
          Text(
            '¡Solicitud enviada!',
            style: tema.titleMedium.override(
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tu número de solicitud es $codigo. Te enviaremos la cotización '
            'en un plazo máximo de 24 horas hábiles.',
            textAlign: TextAlign.center,
            style: tema.bodySmall.override(
              color: tema.secondaryText,
              letterSpacing: 0,
            ),
          ),
          const Spacer(),
          _botonPrincipal(
            context,
            'Ver mis solicitudes',
            () => context.goNamed('Solicitudes'),
          ),
          if (conInicio)
            TextButton(
              onPressed: () => context.goNamed('Inicio'),
              child: Text(
                'Volver al inicio',
                style: tema.bodySmall.override(
                  color: tema.primary,
                  letterSpacing: 0,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConfirmacionSolicitud extends StatefulWidget {
  const _ConfirmacionSolicitud({required this.codigo});

  final String? codigo;

  @override
  State<_ConfirmacionSolicitud> createState() => _ConfirmacionSolicitudState();
}

class _ConfirmacionSolicitudState extends State<_ConfirmacionSolicitud> {
  Future<DocumentSnapshot<Map<String, dynamic>>>? _guardada;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void didUpdateWidget(covariant _ConfirmacionSolicitud oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.codigo != oldWidget.codigo) _cargar();
  }

  void _cargar() {
    final codigo = widget.codigo ?? '';
    _guardada = RegExp(r'^SOL-[A-Za-z0-9]{20}$').hasMatch(codigo)
        ? FirebaseFirestore.instance
            .collection('solicitudes')
            .doc(codigo.substring(4))
            .get()
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _guardada,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError ||
            snapshot.data?.data()?['codigo'] != widget.codigo ||
            snapshot.data?.exists != true) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Consultá Mis solicitudes para verificar el envío.',
              style: FlutterFlowTheme.of(context).bodyMedium,
            ),
          );
        }
        return _SolicitudEnviada(codigo: widget.codigo!);
      },
    );
  }
}

class _Cupo {
  const _Cupo(this.id, this.inicio, this.franja);

  final String id;
  final DateTime inicio;
  final String franja;
}

Stream<QuerySnapshot<Map<String, dynamic>>> _franjasDisponibles(DateTime hoy) =>
    FirebaseFirestore.instance
        .collection('disponibilidad')
        .where('inicio', isGreaterThan: Timestamp.now())
        .where('inicio',
            isLessThan:
                Timestamp.fromDate(hoy.add(const Duration(days: 14, hours: 6))))
        .orderBy('inicio')
        .snapshots();

List<_Cupo> _leerCupos(QuerySnapshot<Map<String, dynamic>>? snapshot) {
  final ahora = DateTime.now();
  final cupos = <_Cupo>[];
  for (final doc in snapshot?.docs ?? []) {
    final datos = doc.data();
    final inicio = datos['inicio'];
    final franja = datos['franja'];
    if (datos['disponible'] != true ||
        inicio is! Timestamp ||
        (franja != 'manana' && franja != 'tarde')) continue;
    final fecha = inicio.toDate();
    if (fecha.isAfter(ahora) &&
        _diaCostaRica(fecha).weekday != DateTime.sunday) {
      cupos.add(_Cupo(doc.id, fecha, franja as String));
    }
  }
  return cupos;
}

String _claveFranja(DateTime fecha, String franja) =>
    '${_diaCostaRica(fecha).millisecondsSinceEpoch}-$franja';

class _Agenda extends StatefulWidget {
  const _Agenda();

  @override
  State<_Agenda> createState() => _AgendaState();
}

class _AgendaState extends State<_Agenda> {
  final _borrador = FFAppState().borradorAgenda;
  final _fotos = tomarFotosBorradorCadisa(currentUserUid);
  final _db = FirebaseFirestore.instance;
  final _hoy = _diaCostaRica(DateTime.now());
  late Stream<QuerySnapshot<Map<String, dynamic>>> _cupos;
  Future<DocumentSnapshot<Object?>>? _servicio;
  DocumentReference<Map<String, dynamic>>? _solicitud;
  DateTime? _dia;
  String? _cupoId;
  bool _enviando = false;
  String? _error;
  String? _codigo;

  bool get _borradorValido =>
      _borrador.servicioRef?.parent.path == 'servicios' &&
      const [
        'Residencial',
        'Comercial',
        'Industrial',
      ].contains(_borrador.tipoInmueble) &&
      _borrador.areaCantidad.isFinite &&
      _borrador.areaCantidad > 0 &&
      _borrador.direccion.trim().isNotEmpty &&
      _borrador.fotos.length <= 5;

  @override
  void initState() {
    super.initState();
    _cargarCupos();
    if (_borradorValido) {
      _servicio = _borrador.servicioRef!.get();
    }
  }

  void _cargarCupos() {
    _cupos = _franjasDisponibles(_hoy);
  }

  Future<void> _enviar(_Cupo cupo) async {
    final usuario = currentUserReference;
    if (_enviando || _codigo != null || usuario == null || !_borradorValido) {
      return;
    }
    final servicio = _borrador.servicioRef!;
    final solicitud = _solicitud ??= _db.collection('solicitudes').doc();
    final codigo = 'SOL-${solicitud.id}';
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      try {
        final adjuntos = await guardarFotosSolicitudCadisa(
          usuario.id,
          solicitud.id,
          _fotos,
        );
        await solicitud.set({
          'codigo': codigo,
          'userRef': usuario,
          'servicioRef': servicio,
          'servicioId': servicio.id,
          'tipoInmueble': _borrador.tipoInmueble,
          'areaCantidad': _borrador.areaCantidad,
          'direccion': _borrador.direccion.trim(),
          'detalles': _borrador.detalles.trim(),
          'fotos': adjuntos,
          if (adjuntos.isNotEmpty) 'fotosPropietario': usuario.id,
          'cupoId': cupo.id,
          'fechaPreferida': Timestamp.fromDate(cupo.inicio),
          'franja': cupo.franja,
          'estado': 'En revisión',
          'creadaEn': FieldValue.serverTimestamp(),
        });
      } on FirebaseException {
        // Si se perdió la respuesta de una escritura exitosa, recuperar el
        // mismo documento evita crear otra solicitud durante el reintento.
        final guardada = await solicitud.get(
          const GetOptions(source: Source.server),
        );
        if (!guardada.exists) rethrow;
      }
      if (identical(FFAppState().borradorAgenda, _borrador)) {
        FFAppState().update(
          () => FFAppState().borradorAgenda = BorradorAgendaStruct(),
        );
      }
      if (mounted) {
        setState(() => _codigo = codigo);
        context.goNamed(
          'SolicitudEnviada',
          queryParameters: {'codigo': codigo},
        );
      }
    } on FirebaseException {
      if (mounted) {
        setState(
          () => _error = _fotos.isEmpty
              ? 'No se pudo enviar. Verificá tu conexión y elegí un cupo disponible.'
              : 'No se pudo enviar con las fotos. Reintentá o volvé al formulario para revisarlas.',
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Widget _pasos(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Row(
      children: [
        Expanded(
          child: StepBar2Widget(
            color: tema.secondary,
            label: 'Servicio',
            isBold: false,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StepBar2Widget(
            color: tema.secondary,
            label: 'Fecha',
            isBold: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StepBar2Widget(
            color: _borde,
            label: 'Enviar',
            isBold: false,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final codigo = _codigo;
    if (codigo != null) {
      return _SolicitudEnviada(codigo: codigo, conInicio: true);
    }
    final tema = FlutterFlowTheme.of(context);
    if (!_borradorValido) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Volvé al formulario y completá los datos de la solicitud.',
          style: tema.bodyMedium,
        ),
      );
    }
    return FutureBuilder<DocumentSnapshot<Object?>>(
      future: _servicio,
      builder: (context, servicio) {
        if (servicio.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final datos = servicio.data?.data();
        if (servicio.hasError || datos is! Map || datos['activo'] != true) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No se pudo cargar el servicio. Volvé al catálogo para intentar de nuevo.',
              style: tema.bodyMedium,
            ),
          );
        }
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _cupos,
          builder: (context, datosCupos) {
            if (datosCupos.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(_cargarCupos),
                  child: const Text('Reintentar cargar fechas'),
                ),
              );
            }
            if (!datosCupos.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final cupos = _leerCupos(datosCupos.data);
            final porDia = <DateTime, List<_Cupo>>{};
            for (final cupo in cupos) {
              (porDia[_diaCostaRica(cupo.inicio)] ??= []).add(cupo);
            }
            final franjas = porDia[_dia] ?? const <_Cupo>[];
            _Cupo? seleccionado;
            for (final cupo in franjas) {
              if (cupo.id == _cupoId) seleccionado = cupo;
            }
            final elegido = seleccionado;
            final mes = '${_mesesLargos[_hoy.month - 1]} ${_hoy.year}';
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _pasos(context),
                _titulo(context, mes),
                for (var semana = 0; semana < 2; semana++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 7; i++)
                          _botonDia(
                            _hoy.add(Duration(days: semana * 7 + i)),
                            porDia,
                          ),
                      ],
                    ),
                  ),
                _textoChico(
                  context,
                  cupos.isEmpty
                      ? 'No hay fechas disponibles en las próximas dos semanas.'
                      : 'Los días tachados no tienen cuadrillas disponibles.',
                ),
                _titulo(context, 'Franja horaria'),
                if (franjas.isEmpty)
                  _textoChico(context, 'Seleccioná una fecha disponible.'),
                for (final cupo in franjas)
                  _opcionFranja(context, cupo, elegido?.id == cupo.id),
                _titulo(context, 'Resumen'),
                _tarjeta(
                  context,
                  Column(
                    children: [
                      SummaryRowWidget(
                        label: 'Servicio',
                        value: datos['titulo']?.toString() ?? 'Servicio',
                      ),
                      const Divider(height: 16, color: _borde),
                      SummaryRowWidget(
                        label: 'Inmueble',
                        value: '${_borrador.tipoInmueble} · '
                            '${_borrador.areaCantidad.toStringAsFixed(0)} m²',
                      ),
                      const Divider(height: 16, color: _borde),
                      SummaryRowWidget(
                        label: 'Dirección',
                        value: _borrador.direccion,
                      ),
                      const Divider(height: 16, color: _borde),
                      SummaryRowWidget(
                        label: 'Fecha',
                        value: elegido == null
                            ? 'Por elegir'
                            : '${_fechaCorta(_horaCostaRica(elegido.inicio))} · '
                                '${_horario(elegido.franja)}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _textoChico(
                  context,
                  'La fecha es una preferencia. CADISA confirmará la visita después de cotizar.',
                ),
                if (_error != null) _mensajeError(context, _error!),
                const SizedBox(height: 16),
                _botonPrincipal(
                  context,
                  _enviando ? 'Enviando…' : 'Enviar solicitud',
                  elegido == null || _enviando ? null : () => _enviar(elegido),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _botonDia(DateTime dia, Map<DateTime, List<_Cupo>> cupos) {
    final disponible = cupos.containsKey(dia);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: disponible && !_enviando
          ? () => setState(() {
                _dia = dia;
                _cupoId = null;
                _error = null;
              })
          : null,
      child: DayBoxWidget(
        selected: _dia == dia && disponible,
        weekday: _letrasDias[dia.weekday - 1],
        day: '${dia.day}',
        disabled: !disponible,
      ),
    );
  }

  Widget _opcionFranja(BuildContext context, _Cupo cupo, bool elegida) {
    final tema = FlutterFlowTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: elegida ? _fondoAzul : tema.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: elegida ? tema.primary : _borde),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _enviando
              ? null
              : () => setState(() {
                    _cupoId = cupo.id;
                    _error = null;
                  }),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  elegida
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: tema.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(_horario(cupo.franja), style: tema.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Solicitudes extends StatefulWidget {
  const _Solicitudes({required this.admin, required this.avisos});

  final bool admin;
  final bool avisos;

  @override
  State<_Solicitudes> createState() => _SolicitudesState();
}

class _SolicitudesState extends State<_Solicitudes> {
  static const _cerradas = {'Finalizada', 'Cancelada', 'Rechazada'};
  final _titulos = <String, Future<String>>{};
  final _clientes = <String, Future<String>>{};
  bool _historial = false;
  String _filtro = 'Todas';
  Stream<QuerySnapshot<Map<String, dynamic>>>? _solicitudes;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _lecturas;
  final _leidasEnSesion = <String>{};
  Timer? _relojAvisos;
  late final _calificaciones =
      FirebaseFirestore.instance.collection('calificaciones').snapshots();

  @override
  void initState() {
    super.initState();
    _cargar();
    if (widget.avisos) {
      _relojAvisos = Timer.periodic(const Duration(minutes: 1), (_) {
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _relojAvisos?.cancel();
    super.dispose();
  }

  void _cargar() {
    final usuario = currentUserReference;
    if (usuario != null) {
      final coleccion = FirebaseFirestore.instance.collection('solicitudes');
      _solicitudes = widget.admin
          ? coleccion.snapshots()
          : coleccion.where('userRef', isEqualTo: usuario).snapshots();
      if (widget.avisos) {
        _lecturas = _notificaciones
            .where('usuarioId', isEqualTo: usuario.id)
            .snapshots();
      }
    }
  }

  Future<String> _tituloServicio(Map<String, dynamic> datos) {
    final ref = datos['servicioRef'];
    if (ref is! DocumentReference) return Future.value('Servicio');
    return _titulos.putIfAbsent(ref.path, () async {
      try {
        final servicio = (await ref.get()).data();
        if (servicio is Map && servicio['titulo'] is String) {
          return servicio['titulo'] as String;
        }
      } on FirebaseException {
        // Un servicio retirado puede seguir apareciendo en el historial.
      }
      return 'Servicio';
    });
  }

  // Solo el panel de administración muestra el nombre del cliente.
  Future<String> _nombreCliente(Map<String, dynamic> datos) {
    final ref = datos['userRef'];
    if (!widget.admin || ref is! DocumentReference) return Future.value('');
    return _clientes.putIfAbsent(ref.path, () async {
      try {
        final cliente = (await ref.get()).data();
        if (cliente is Map && cliente['display_name'] is String) {
          final nombre = (cliente['display_name'] as String).trim();
          if (nombre.isNotEmpty) return nombre;
        }
      } on FirebaseException {
        // Si no se puede leer el perfil se muestra el texto genérico.
      }
      return 'Cliente';
    });
  }

  String _fechaSolicitud(Map<String, dynamic> datos) {
    final fecha = datos['fechaPreferida'];
    return fecha is Timestamp
        ? _fechaCorta(_horaCostaRica(fecha.toDate()))
        : 'Sin fecha';
  }

  int _creada(Map<String, dynamic> datos) {
    final fecha = datos['creadaEn'];
    return fecha is Timestamp ? fecha.millisecondsSinceEpoch : 0;
  }

  Future<void> _abrirDetalle(
    QueryDocumentSnapshot<Map<String, dynamic>> solicitud,
    String titulo,
  ) async {
    final estado = solicitud.data()['estado']?.toString() ?? 'En revisión';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => widget.admin && estado == 'En revisión'
          ? _FormularioCotizacion(solicitud: solicitud, titulo: titulo)
          : _DetalleSolicitud(
              solicitud: solicitud,
              titulo: titulo,
              admin: widget.admin,
            ),
    );
  }

  bool _mostrar(Map<String, dynamic> datos) {
    if (widget.admin) return _filtro == 'Todas' || datos['estado'] == _filtro;
    return _cerradas.contains(datos['estado']) == _historial;
  }

  Widget _indicadores(List<QueryDocumentSnapshot<Map<String, dynamic>>> items) {
    final tema = FlutterFlowTheme.of(context);
    final hoy = _diaCostaRica(DateTime.now());
    final lunes = hoy.subtract(Duration(days: hoy.weekday - 1));
    final fin = lunes.add(const Duration(days: 7));
    var porCotizar = 0;
    var citas = 0;
    final anteriores = <String, num>{};
    for (final item in items) {
      final datos = item.data();
      if (datos['estado'] == 'En revisión') porCotizar++;
      final fecha = datos['fechaPreferida'];
      if (datos['estado'] == 'Confirmada' && fecha is Timestamp) {
        final dia = _diaCostaRica(fecha.toDate());
        if (!dia.isBefore(lunes) && dia.isBefore(fin)) citas++;
      }
      final estrellas = datos['estrellas'];
      if (estrellas is num && estrellas >= 1 && estrellas <= 5) {
        anteriores[item.id] = estrellas;
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: KpiCardWidget(
              accentColor: tema.secondary,
              value: '$porCotizar',
              label: 'Por cotizar',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: KpiCardWidget(
              accentColor: tema.primary,
              value: '$citas',
              label: 'Citas esta semana',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _calificaciones,
              builder: (context, snapshot) {
                final puntajes = Map<String, num>.of(anteriores);
                for (final doc in snapshot.data?.docs ?? []) {
                  final estrellas = doc.data()['estrellas'];
                  if (estrellas is int && estrellas >= 1 && estrellas <= 5) {
                    puntajes[doc.id] = estrellas;
                  }
                }
                final suma = puntajes.values
                    .fold<num>(0, (total, valor) => total + valor);
                final promedio = puntajes.isEmpty
                    ? '–'
                    : (suma / puntajes.length).toStringAsFixed(1);
                return KpiCardWidget(
                  accentColor: tema.secondary,
                  value: promedio,
                  label: 'Calificación',
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filtros() {
    final tema = FlutterFlowTheme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          for (final filtro in const {
            'Todas': 'Todas',
            'En revisión': 'Por cotizar',
            'Cotización lista': 'Cotizadas',
            'Confirmada': 'Confirmadas',
            'Finalizada': 'Finalizadas',
          }.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Material(
                color: _filtro == filtro.key
                    ? _fondoVerde
                    : tema.secondaryBackground,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: _filtro == filtro.key ? tema.secondary : _borde,
                  ),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => setState(() => _filtro = filtro.key),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Text(
                      filtro.value,
                      style: tema.bodySmall.override(letterSpacing: 0),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pestanas() {
    final tema = FlutterFlowTheme.of(context);
    Widget pestana(String texto, bool historial) {
      final activa = _historial == historial;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _historial = historial),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: activa ? tema.primary : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              texto,
              style: tema.bodySmall.override(
                color: activa ? tema.primary : tema.secondaryText,
                fontWeight: activa ? FontWeight.bold : FontWeight.normal,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [pestana('Activas', false), pestana('Historial', true)],
      ),
    );
  }

  Widget _tarjetaSolicitud(
    QueryDocumentSnapshot<Map<String, dynamic>> solicitud,
    String servicio,
    String cliente,
  ) {
    final tema = FlutterFlowTheme.of(context);
    final datos = solicitud.data();
    final estado = datos['estado']?.toString() ?? 'En revisión';
    return _tarjeta(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _textoChico(
                  context,
                  datos['codigo']?.toString() ?? '',
                ),
              ),
              _etiquetaEstado(estado),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.admin ? cliente : servicio,
            style: tema.bodyMedium.override(
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          if (widget.admin) _textoChico(context, servicio),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 14, color: tema.secondaryText),
              const SizedBox(width: 4),
              _textoChico(context, _fechaSolicitud(datos)),
              const SizedBox(width: 12),
              Icon(Icons.place_outlined, size: 14, color: tema.secondaryText),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  datos['direccion']?.toString() ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodySmall.override(
                    color: tema.secondaryText,
                    fontSize: 12,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: () => _abrirDetalle(solicitud, servicio),
    );
  }

  CollectionReference<Map<String, dynamic>> get _notificaciones =>
      FirebaseFirestore.instance.collection('notificaciones');

  Iterable<_AvisoSolicitud> _avisos(
    QueryDocumentSnapshot<Map<String, dynamic>> solicitud,
    DateTime ahora,
  ) sync* {
    final datos = solicitud.data();
    final cotizada = datos['cotizadaEn'];
    final respondida = datos['respondidaEn'];
    final rechazada = datos['estado'] == 'Rechazada' ||
        (datos['estado'] == 'Cancelada' && datos['gestionadaEn'] == null);
    if (cotizada is Timestamp) {
      yield _AvisoSolicitud(solicitud, 'cotizacion', cotizada.toDate());
    }
    if (respondida is Timestamp && !rechazada) {
      yield _AvisoSolicitud(solicitud, 'confirmacion', respondida.toDate());
    }
    final fecha = datos['fechaPreferida'];
    if (fecha is Timestamp &&
        const {'Confirmada', 'En proceso', 'Finalizada'}
            .contains(datos['estado'])) {
      final inicio = fecha.toDate();
      final desde = inicio.subtract(const Duration(hours: 24));
      final gestionada = datos['gestionadaEn'];
      final programada = gestionada is Timestamp ? gestionada : respondida;
      final programadaEn = programada is Timestamp ? programada.toDate() : null;
      final recordatorio = programadaEn != null && programadaEn.isAfter(desde)
          ? programadaEn
          : desde;
      if (!recordatorio.isAfter(ahora) &&
          recordatorio.isBefore(inicio) &&
          (programadaEn != null || inicio.isAfter(ahora))) {
        yield _AvisoSolicitud(
          solicitud,
          'recordatorio_${fecha.millisecondsSinceEpoch}',
          recordatorio,
        );
      }
    }
  }

  Future<void> _guardarLectura(_AvisoSolicitud aviso, String id) async {
    try {
      await _notificaciones.doc(id).set({
        'usuarioId': currentUserUid,
        'solicitudId': aviso.solicitud.id,
        'evento': aviso.evento,
        'leidaEn': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // El detalle sigue disponible si falla la sincronización de la lectura.
    }
  }

  Widget _aviso(_AvisoSolicitud aviso, String servicio, Set<String> leidas) {
    final tema = FlutterFlowTheme.of(context);
    final datos = aviso.solicitud.data();
    final codigo = datos['codigo']?.toString() ?? '';
    final id = '${currentUserUid}_${aviso.solicitud.id}_${aviso.evento}';
    final (titulo, cuerpo, icono) = switch (aviso.evento) {
      'confirmacion' => (
          'Cita confirmada',
          '$codigo · Revisá los datos de la cita.',
          Icons.event_available_outlined,
        ),
      'cotizacion' => (
          'Tu cotización está lista',
          '$codigo · $servicio por ${_colones(datos['total'])}.',
          Icons.request_quote_outlined,
        ),
      _ => (
          'Recordatorio de servicio',
          '$codigo · ${_fechaSolicitud(datos)}.',
          Icons.alarm_outlined,
        ),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (!leidas.contains(id) && _leidasEnSesion.add(id)) {
          setState(() {});
          unawaited(_guardarLectura(aviso, id));
        }
        _abrirDetalle(aviso.solicitud, servicio);
      },
      child: NotificationItemWidget(
        unread: !leidas.contains(id) && !_leidasEnSesion.contains(id),
        iconColor: _fondoAzul,
        icon: Icon(icono, color: tema.primary, size: 20),
        title: titulo,
        body: cuerpo,
        time: _hace(aviso.fecha),
      ),
    );
  }

  Widget _bandeja(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> solicitudes) {
    final ahora = DateTime.now();
    final avisos = solicitudes.expand((doc) => _avisos(doc, ahora)).toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    if (avisos.isEmpty) {
      return Center(child: _textoChico(context, 'Todavía no hay avisos.'));
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _lecturas,
      builder: (context, snapshot) {
        final leidas = <String>{
          for (final doc in snapshot.data?.docs ??
              const <QueryDocumentSnapshot<Map<String, dynamic>>>[])
            doc.id,
        };
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          itemCount: avisos.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final aviso = avisos[index];
            return FutureBuilder<String>(
              future: _tituloServicio(aviso.solicitud.data()),
              builder: (context, titulo) =>
                  _aviso(aviso, titulo.data ?? 'Servicio', leidas),
            );
          },
        );
      },
    );
  }

  String _hace(DateTime fecha) {
    final minutos = DateTime.now().difference(fecha).inMinutes;
    if (minutos < 1) return 'Ahora';
    if (minutos < 60) return 'Hace $minutos min';
    if (minutos < 60 * 24) return 'Hace ${minutos ~/ 60} h';
    return _fechaCorta(_horaCostaRica(fecha));
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    if (_solicitudes == null) {
      return Center(
        child: Text(
          'Iniciá sesión para ver tus solicitudes.',
          style: tema.bodyMedium,
        ),
      );
    }
    return Column(
      children: [
        if (!widget.admin && !widget.avisos) _pestanas(),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _solicitudes,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: () => setState(_cargar),
                    child: const Text('Reintentar'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final todos = snapshot.data!.docs;
              if (widget.avisos) return _bandeja(todos);
              final items = todos.where((doc) => _mostrar(doc.data())).toList()
                ..sort(
                  (a, b) => _creada(b.data()).compareTo(_creada(a.data())),
                );
              final vacio = widget.admin
                  ? 'No hay solicitudes para este filtro.'
                  : _historial
                      ? 'Todavía no hay solicitudes en el historial.'
                      : 'No tenés solicitudes activas.';
              return Column(
                children: [
                  if (widget.admin) _indicadores(todos),
                  if (widget.admin) _filtros(),
                  if (items.isEmpty)
                    Expanded(
                      child: Center(
                        child: _textoChico(context, vacio),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final solicitud = items[index];
                          final datos = solicitud.data();
                          return FutureBuilder<List<String>>(
                            future: Future.wait([
                              _tituloServicio(datos),
                              _nombreCliente(datos),
                            ]),
                            builder: (context, nombres) {
                              final servicio =
                                  nombres.data?.first ?? 'Servicio';
                              final cliente = nombres.data?.last ?? '';
                              return _tarjetaSolicitud(
                                  solicitud, servicio, cliente);
                            },
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// Detalle de una solicitud: avance, datos, cotización y respuesta del cliente.
class _AvisoSolicitud {
  const _AvisoSolicitud(this.solicitud, this.evento, this.fecha);

  final QueryDocumentSnapshot<Map<String, dynamic>> solicitud;
  final String evento;
  final DateTime fecha;
}

class _DetalleSolicitud extends StatelessWidget {
  const _DetalleSolicitud({
    required this.solicitud,
    required this.titulo,
    required this.admin,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> solicitud;
  final String titulo;
  final bool admin;

  static const _pasos = ['Enviada', 'Cotizada', 'Confirmada', 'Finalizada'];

  int _paso(String estado) => switch (estado) {
        'Cotización lista' => 1,
        'Confirmada' || 'En proceso' => 2,
        'Finalizada' => 3,
        _ => 0,
      };

  Widget _avance(BuildContext context, String estado) {
    final tema = FlutterFlowTheme.of(context);
    final actual = _paso(estado);
    final cerrada = estado == 'Cancelada' || estado == 'Rechazada';
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < _pasos.length; i++) ...[
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: i <= actual && !cerrada ? tema.secondary : _borde,
                  shape: BoxShape.circle,
                ),
                child: i <= actual && !cerrada
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              if (i < _pasos.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i < actual && !cerrada ? tema.secondary : _borde,
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final paso in _pasos) _textoChico(context, paso),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    final datos = solicitud.data();
    final estado = datos['estado']?.toString() ?? 'En revisión';
    final franja = datos['franja'];
    final area = datos['areaCantidad'];
    final nota = datos['notaAdmin']?.toString() ?? '';
    final vence = datos['venceEn'];
    final fecha = datos['fechaPreferida'];
    final cuadrilla = datos['cuadrillaNombre'];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            datos['codigo']?.toString() ?? '',
            style: tema.bodyMedium.override(
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: tema.titleMedium.override(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0,
                  ),
                ),
              ),
              _etiquetaEstado(estado),
            ],
          ),
          const SizedBox(height: 14),
          _avance(context, estado),
          const SizedBox(height: 14),
          _tarjeta(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _filaDato(
                  context,
                  Icons.home_work_outlined,
                  'Inmueble',
                  '${datos['tipoInmueble'] ?? ''} · ${area is num ? area.toStringAsFixed(0) : ''} m²',
                ),
                _filaDato(
                  context,
                  Icons.place_outlined,
                  'Dirección',
                  datos['direccion']?.toString() ?? '',
                ),
                _filaDato(
                  context,
                  Icons.calendar_today_outlined,
                  'Fecha',
                  fecha is Timestamp && franja is String
                      ? '${_fechaCorta(_horaCostaRica(fecha.toDate()))} · ${_horario(franja)}'
                      : 'Sin fecha',
                ),
              ],
            ),
          ),
          if (datos['userRef'] case final DocumentReference cliente)
            FotosSolicitudCadisa(
              uid: cliente.id,
              solicitud: solicitud.id,
              archivos: datos['fotos'],
            ),
          if (cuadrilla is String) ...[
            _titulo(context, 'Equipo asignado'),
            _tarjeta(
              context,
              _filaDato(
                context,
                Icons.groups_outlined,
                cuadrilla,
                "${datos['cuadrillaEncargado']} · ${datos['cuadrillaTecnicos']} técnicos · Placa ${datos['cuadrillaPlaca']}",
              ),
            ),
          ] else if (estado == 'Confirmada' &&
              fecha is Timestamp &&
              franja is String)
            if (admin)
              _SelectorCuadrilla(
                solicitud: solicitud.reference,
                fecha: fecha,
                franja: franja,
              )
            else
              _titulo(context, 'Equipo pendiente de asignación'),
          if (datos['cotizadaEn'] is Timestamp) ...[
            _titulo(context, 'Cotización'),
            _tarjeta(
              context,
              Column(
                children: [
                  QuoteRowWidget(
                    label: titulo,
                    amount: _colones(datos['montoSinIva']),
                    isTotal: false,
                  ),
                  QuoteRowWidget(
                    label: 'IVA 13%',
                    amount: _colones(datos['iva']),
                    isTotal: false,
                  ),
                  const Divider(height: 16, color: _borde),
                  QuoteRowWidget(
                    label: 'Total',
                    amount: _colones(datos['total']),
                    isTotal: true,
                  ),
                  if (nota.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _textoChico(context, nota),
                    ),
                  ],
                  if (vence is Timestamp) ...[
                    const SizedBox(height: 8),
                    _textoChico(
                      context,
                      'Cotización válida hasta el ${_fechaCorta(_horaCostaRica(vence.toDate()))}.',
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (!admin && estado == 'Cotización lista')
            _RespuestaCotizacion(solicitud: solicitud),
          if (!admin && _puedeGestionarCita(datos))
            _GestionCita(solicitud: solicitud),
          if (admin && _puedeFinalizar(datos))
            _FinalizarServicio(solicitud: solicitud.reference),
          if (!admin && estado == 'Finalizada')
            _CalificacionEnDetalle(solicitudId: solicitud.id, titulo: titulo),
        ],
      ),
    );
  }
}

bool _puedeFinalizar(Map<String, dynamic> cita) {
  final fecha = cita['fechaPreferida'];
  return (cita['estado'] == 'Confirmada' || cita['estado'] == 'En proceso') &&
      cita['cuadrillaId'] is String &&
      fecha is Timestamp &&
      !fecha.toDate().isAfter(DateTime.now());
}

class _FinalizarServicio extends StatefulWidget {
  const _FinalizarServicio({required this.solicitud});

  final DocumentReference<Map<String, dynamic>> solicitud;

  @override
  State<_FinalizarServicio> createState() => _FinalizarServicioState();
}

class _FinalizarServicioState extends State<_FinalizarServicio> {
  bool _guardando = false;
  String? _error;

  Future<void> _confirmar() async {
    final aceptar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Finalizar el servicio?'),
        content: const Text(
            'El cliente podrá calificar el servicio desde su historial.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Volver')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Finalizar')),
        ],
      ),
    );
    if (!mounted || aceptar != true || _guardando) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await widget.solicitud.update({
        'estado': 'Finalizada',
        'finalizadaEn': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Servicio finalizado.')),
      );
      Navigator.pop(context);
    } on FirebaseException {
      if (mounted)
        setState(() => _error =
            'No se pudo finalizar. Revisá el estado actual del servicio.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          children: [
            if (_error != null) _mensajeError(context, _error!),
            _botonPrincipal(
              context,
              _guardando ? 'Finalizando…' : 'Finalizar servicio',
              _guardando ? null : _confirmar,
            ),
          ],
        ),
      );
}

class _CalificacionEnDetalle extends StatefulWidget {
  const _CalificacionEnDetalle(
      {required this.solicitudId, required this.titulo});

  final String solicitudId;
  final String titulo;

  @override
  State<_CalificacionEnDetalle> createState() => _CalificacionEnDetalleState();
}

class _CalificacionEnDetalleState extends State<_CalificacionEnDetalle> {
  late final _calificacion = FirebaseFirestore.instance
      .collection('calificaciones')
      .doc(widget.solicitudId)
      .snapshots();

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _calificacion,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return _mensajeError(
                context, 'No se pudo consultar la calificación.');
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final datos = snapshot.data?.data();
          if (datos != null) {
            final estrellas = datos['estrellas'];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _titulo(context, 'Tu calificación'),
                _tarjeta(
                  context,
                  _filaDato(
                      context, Icons.star, 'Estrellas', '$estrellas de 5'),
                ),
              ],
            );
          }
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _botonPrincipal(
              context,
              'Calificar servicio',
              () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CalificacionServicioCadisa(
                      solicitudId: widget.solicitudId,
                      titulo: widget.titulo,
                    ),
                  )),
            ),
          );
        },
      );
}

bool _puedeGestionarCita(Map<String, dynamic> cita) {
  final fecha = cita['fechaPreferida'];
  return cita['estado'] == 'Confirmada' &&
      fecha is Timestamp &&
      !DateTime.now()
          .isAfter(fecha.toDate().subtract(const Duration(hours: 24)));
}

class _GestionCita extends StatefulWidget {
  const _GestionCita({required this.solicitud});

  final QueryDocumentSnapshot<Map<String, dynamic>> solicitud;

  @override
  State<_GestionCita> createState() => _GestionCitaState();
}

class _GestionCitaState extends State<_GestionCita> {
  bool _guardando = false;
  String? _error;

  Future<void> _guardar(_Cupo? cupo) async {
    final db = FirebaseFirestore.instance;
    final ref = widget.solicitud.reference;
    final original = widget.solicitud.data();
    await db.runTransaction((transaccion) async {
      final actual = (await transaccion.get(ref)).data();
      if (actual == null || !_puedeGestionarCita(actual)) {
        throw StateError(
            'Solo podés cambiar una cita confirmada hasta 24 horas antes.');
      }
      if (actual['fechaPreferida'] != original['fechaPreferida'] ||
          actual['franja'] != original['franja']) {
        throw StateError('La cita cambió. Volvé a abrir el detalle.');
      }
      final fecha = (actual['fechaPreferida'] as Timestamp).toDate();
      final franja = _claveFranja(fecha, actual['franja'] as String);
      if (cupo != null) {
        final disponible = (await transaccion.get(
          db.collection('disponibilidad').doc(cupo.id),
        ))
            .data();
        if (disponible == null ||
            disponible['disponible'] != true ||
            disponible['inicio'] != Timestamp.fromDate(cupo.inicio) ||
            disponible['franja'] != cupo.franja ||
            !cupo.inicio.isAfter(DateTime.now()) ||
            _claveFranja(cupo.inicio, cupo.franja) == franja) {
          throw StateError('Esa franja ya no está disponible. Elegí otra.');
        }
      }
      final equipo = actual['cuadrillaId'];
      if (equipo is String) {
        transaccion.delete(db
            .collection('cuadrillas')
            .doc(equipo)
            .collection('reservas')
            .doc(franja));
      }
      transaccion.update(ref, {
        'gestionadaEn': FieldValue.serverTimestamp(),
        if (cupo == null) 'estado': 'Cancelada',
        if (cupo != null) ...{
          'fechaPreferida': Timestamp.fromDate(cupo.inicio),
          'franja': cupo.franja,
          'cupoId': cupo.id,
        },
        for (final campo in const [
          'cuadrillaId',
          'cuadrillaNombre',
          'cuadrillaEncargado',
          'cuadrillaTecnicos',
          'cuadrillaPlaca',
          'asignadaEn',
        ])
          if (actual.containsKey(campo)) campo: FieldValue.delete(),
      });
    });
  }

  void _mostrarResultado(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
    Navigator.pop(context);
  }

  Future<void> _cancelar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar esta cita?'),
        content: const Text(
            'La cita se moverá a Historial y liberará la cuadrilla asignada.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Volver')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (!mounted || confirmar != true || _guardando) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await _guardar(null);
      if (mounted) _mostrarResultado('Cita cancelada.');
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FirebaseException {
      if (mounted)
        setState(() => _error =
            'No se pudo cancelar. Revisá el estado de la cita e intentá de nuevo.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _reprogramar() async {
    final datos = widget.solicitud.data();
    final franja = _claveFranja(
      (datos['fechaPreferida'] as Timestamp).toDate(),
      datos['franja'] as String,
    );
    final guardada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => _ReprogramarCita(
                franjaActual: franja,
                guardar: _guardar,
              )),
    );
    if (mounted && guardada == true) _mostrarResultado('Cita reprogramada.');
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (_error != null) _mensajeError(context, _error!),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: OutlinedButton(
                onPressed: _guardando ? null : _cancelar,
                child: const Text('Cancelar cita'),
              )),
              const SizedBox(width: 8),
              Expanded(
                  child: _botonPrincipal(
                context,
                'Reprogramar',
                _guardando ? null : _reprogramar,
              )),
            ],
          ),
        ],
      );
}

class _ReprogramarCita extends StatefulWidget {
  const _ReprogramarCita({required this.franjaActual, required this.guardar});

  final String franjaActual;
  final Future<void> Function(_Cupo) guardar;

  @override
  State<_ReprogramarCita> createState() => _ReprogramarCitaState();
}

class _ReprogramarCitaState extends State<_ReprogramarCita> {
  late final _franjas = _franjasDisponibles(_diaCostaRica(DateTime.now()));
  DateTime? _dia;
  String? _seleccion;
  bool _guardando = false;
  String? _error;

  Future<void> _confirmar(_Cupo cupo) async {
    if (_guardando) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await widget.guardar(cupo);
      if (mounted) Navigator.pop(context, true);
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FirebaseException {
      if (mounted)
        setState(() => _error =
            'No se pudo reprogramar. Revisá la disponibilidad e intentá de nuevo.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(title: const Text('Reprogramar cita')),
        body: SafeArea(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _franjas,
            builder: (context, datos) {
              if (datos.hasError)
                return const Center(
                    child: Text('No se pudo consultar la disponibilidad.'));
              if (!datos.hasData)
                return const Center(child: CircularProgressIndicator());
              final porDia = <DateTime, List<_Cupo>>{};
              for (final cupo in _leerCupos(datos.data)) {
                if (_claveFranja(cupo.inicio, cupo.franja) !=
                    widget.franjaActual) {
                  (porDia[_diaCostaRica(cupo.inicio)] ??= []).add(cupo);
                }
              }
              final franjas = porDia[_dia] ?? const <_Cupo>[];
              final seleccionado =
                  franjas.where((cupo) => cupo.id == _seleccion).firstOrNull;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _tarjeta(
                      context,
                      const Text(
                          'Podés reprogramar hasta 24 horas antes. CADISA asignará una cuadrilla para la nueva fecha.')),
                  _titulo(context, 'Fecha disponible'),
                  if (porDia.isEmpty)
                    const Text('No hay otras fechas disponibles.'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final dia in porDia.keys)
                        ChoiceChip(
                          label: Text(_fechaCorta(dia)),
                          selected: _dia == dia,
                          onSelected: _guardando
                              ? null
                              : (_) => setState(() {
                                    _dia = dia;
                                    _seleccion = null;
                                    _error = null;
                                  }),
                        ),
                    ],
                  ),
                  if (franjas.isNotEmpty) _titulo(context, 'Franja horaria'),
                  for (final cupo in franjas)
                    ChoiceChip(
                      label: Text(_horario(cupo.franja)),
                      selected: seleccionado?.id == cupo.id,
                      onSelected: _guardando
                          ? null
                          : (_) => setState(() {
                                _seleccion = cupo.id;
                                _error = null;
                              }),
                    ),
                  if (_error != null) _mensajeError(context, _error!),
                  const SizedBox(height: 20),
                  _botonPrincipal(
                    context,
                    _guardando ? 'Guardando…' : 'Confirmar nueva fecha',
                    seleccionado == null || _guardando
                        ? null
                        : () => _confirmar(seleccionado),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _SelectorCuadrilla extends StatefulWidget {
  const _SelectorCuadrilla({
    required this.solicitud,
    required this.fecha,
    required this.franja,
  });

  final DocumentReference<Map<String, dynamic>> solicitud;
  final Timestamp fecha;
  final String franja;

  @override
  State<_SelectorCuadrilla> createState() => _SelectorCuadrillaState();
}

class _SelectorCuadrillaState extends State<_SelectorCuadrilla> {
  late final _equipos = FirebaseFirestore.instance
      .collection('cuadrillas')
      .where('activa', isEqualTo: true)
      .snapshots();
  late final _franjaId = _claveFranja(widget.fecha.toDate(), widget.franja);
  final _reservas = <String, Stream<DocumentSnapshot<Map<String, dynamic>>>>{};
  bool _guardando = false;

  DocumentReference<Map<String, dynamic>> _reserva(
    DocumentReference<Map<String, dynamic>> equipo,
  ) =>
      equipo.collection('reservas').doc(_franjaId);

  Future<void> _asignar(
    DocumentReference<Map<String, dynamic>> equipo,
    String nombre,
  ) async {
    final aceptar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Asignar esta cuadrilla?'),
        content: Text(
            '$nombre atenderá la solicitud en la fecha y franja indicadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Asignar'),
          ),
        ],
      ),
    );
    if (!mounted || aceptar != true || _guardando) return;
    setState(() => _guardando = true);
    try {
      await FirebaseFirestore.instance.runTransaction((transaccion) async {
        final solicitud = (await transaccion.get(widget.solicitud)).data();
        final datos = (await transaccion.get(equipo)).data();
        final reserva = _reserva(equipo);
        final ocupada = (await transaccion.get(reserva)).exists;
        if (solicitud == null ||
            solicitud['estado'] != 'Confirmada' ||
            solicitud.containsKey('cuadrillaId') ||
            solicitud['fechaPreferida'] != widget.fecha ||
            solicitud['franja'] != widget.franja) {
          throw StateError('La solicitud cambió. Volvé a abrir el detalle.');
        }
        if (datos == null || datos['activa'] != true || ocupada) {
          throw StateError('La cuadrilla ya no está disponible en esa franja.');
        }
        transaccion.set(reserva, {'solicitudId': widget.solicitud.id});
        transaccion.update(widget.solicitud, {
          'cuadrillaId': equipo.id,
          'cuadrillaNombre': datos['nombre'],
          'cuadrillaEncargado': datos['encargado'],
          'cuadrillaTecnicos': datos['tecnicos'],
          'cuadrillaPlaca': datos['placa'],
          'asignadaEn': FieldValue.serverTimestamp(),
        });
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuadrilla asignada.')),
      );
      Navigator.pop(context);
    } on StateError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } on FirebaseException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('No se pudo asignar la cuadrilla. Volvé a intentarlo.')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _titulo(context, 'Asignar cuadrilla'),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _equipos,
            builder: (context, equipos) {
              if (equipos.hasError)
                return const Text('No se pudieron cargar las cuadrillas.');
              if (!equipos.hasData) return const LinearProgressIndicator();
              final lista = equipos.data!.docs.where((equipo) {
                final datos = equipo.data();
                return datos['nombre'] is String &&
                    datos['encargado'] is String &&
                    datos['tecnicos'] is int &&
                    datos['placa'] is String;
              }).toList()
                ..sort((a, b) => (a.data()['nombre'] as String)
                    .compareTo(b.data()['nombre'] as String));
              if (lista.isEmpty)
                return const Text('No hay cuadrillas activas.');
              return Column(
                children: [
                  for (final equipo in lista) _opcion(equipo),
                ],
              );
            },
          ),
        ],
      );

  Widget _opcion(QueryDocumentSnapshot<Map<String, dynamic>> equipo) {
    final datos = equipo.data();
    final nombre = datos['nombre'] as String;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _reservas.putIfAbsent(
        equipo.id,
        () =>
            _reserva(equipo.reference).snapshots(includeMetadataChanges: true),
      ),
      builder: (context, reserva) {
        final ocupada = reserva.data?.exists ?? false;
        final consultando = reserva.data?.metadata.isFromCache ?? true;
        final disponible = !consultando && !reserva.hasError && !ocupada;
        final estado = reserva.hasError
            ? 'Sin confirmar'
            : ocupada
                ? 'Ocupada'
                : consultando
                    ? 'Consultando'
                    : 'Disponible';
        return _tarjeta(
          context,
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.groups_outlined),
            title: Text(nombre),
            subtitle: Text("${datos['encargado']} · $estado"),
            trailing: disponible ? const Icon(Icons.chevron_right) : null,
            onTap: disponible && !_guardando
                ? () => _asignar(equipo.reference, nombre)
                : null,
          ),
        );
      },
    );
  }
}

class _FormularioCotizacion extends StatefulWidget {
  const _FormularioCotizacion({required this.solicitud, required this.titulo});

  final QueryDocumentSnapshot<Map<String, dynamic>> solicitud;
  final String titulo;

  @override
  State<_FormularioCotizacion> createState() => _FormularioCotizacionState();
}

class _FormularioCotizacionState extends State<_FormularioCotizacion> {
  final _monto = TextEditingController();
  final _nota = TextEditingController();
  bool _guardando = false;
  String? _error;

  int? get _subtotal {
    final texto = _monto.text.trim();
    if (!RegExp(r'^\d+$').hasMatch(texto)) return null;
    final monto = int.tryParse(texto);
    return monto != null && monto > 0 && monto <= 100000000 ? monto : null;
  }

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _cotizar(int monto) async {
    if (_guardando) return;
    final iva = (monto * 13 + 50) ~/ 100;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await widget.solicitud.reference.update({
        'estado': 'Cotización lista',
        'montoSinIva': monto,
        'iva': iva,
        'total': monto + iva,
        'notaAdmin': _nota.text.trim(),
        'cotizadaEn': FieldValue.serverTimestamp(),
        'venceEn': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 7)),
        ),
      });
      if (mounted) Navigator.pop(context);
    } on FirebaseException {
      if (mounted) {
        setState(
          () => _error =
              'No se pudo enviar la cotización. Revisá la conexión y el estado de la solicitud.',
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  InputDecoration _campo(BuildContext context, String ayuda,
      {String? prefijo}) {
    final tema = FlutterFlowTheme.of(context);
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _borde),
    );
    return InputDecoration(
      hintText: ayuda,
      prefixIcon: prefijo == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 14, right: 6),
              child: Text(prefijo, style: tema.bodyMedium),
            ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      filled: true,
      fillColor: tema.secondaryBackground,
      enabledBorder: borde,
      disabledBorder: borde,
      focusedBorder: borde.copyWith(
        borderSide: BorderSide(color: tema.primary),
      ),
      counterText: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    final datos = widget.solicitud.data();
    final fecha = datos['fechaPreferida'];
    final franja = datos['franja'];
    final detalles = datos['detalles']?.toString() ?? '';
    final monto = _subtotal;
    final iva = monto == null ? 0 : (monto * 13 + 50) ~/ 100;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Cotizar ${datos['codigo'] ?? ''}',
            style: tema.titleMedium.override(
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 12),
          _tarjeta(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.titulo,
                        style: tema.bodyMedium.override(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    _etiquetaEstado('En revisión'),
                  ],
                ),
                const SizedBox(height: 4),
                _textoChico(
                  context,
                  '${datos['tipoInmueble']} · ${datos['areaCantidad']} m² · ${datos['direccion']}',
                ),
                if (fecha is Timestamp && franja is String)
                  _textoChico(
                    context,
                    '${_fechaCorta(_horaCostaRica(fecha.toDate()))} · ${_horario(franja)}',
                  ),
                if (detalles.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '"$detalles"',
                    style: tema.bodySmall.override(
                      fontStyle: FontStyle.italic,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (datos['userRef'] case final DocumentReference cliente)
            FotosSolicitudCadisa(
              uid: cliente.id,
              solicitud: widget.solicitud.id,
              archivos: datos['fotos'],
            ),
          _titulo(context, 'Monto del servicio (sin IVA)'),
          TextField(
            controller: _monto,
            enabled: !_guardando,
            keyboardType: TextInputType.number,
            style: tema.bodyMedium,
            decoration: _campo(context, '120000', prefijo: '₡'),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 6),
          Text(
            'IVA 13%: ${_colones(iva)} · Total: ${_colones((monto ?? 0) + iva)}',
            style: tema.bodySmall.override(
              color: tema.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          _titulo(context, 'Nota para el cliente'),
          TextField(
            controller: _nota,
            enabled: !_guardando,
            style: tema.bodyMedium,
            maxLines: 3,
            maxLength: 1200,
            decoration: _campo(context, 'Ej: incluye desengrase de ductos'),
          ),
          const SizedBox(height: 6),
          _textoChico(context, 'La cotización tiene vigencia de 7 días.'),
          if (_error != null) _mensajeError(context, _error!),
          const SizedBox(height: 16),
          _botonPrincipal(
            context,
            _guardando ? 'Enviando…' : 'Enviar cotización',
            monto == null || _guardando ? null : () => _cotizar(monto),
            icono: Icons.send_rounded,
          ),
        ],
      ),
    );
  }
}

class _RespuestaCotizacion extends StatefulWidget {
  const _RespuestaCotizacion({required this.solicitud});

  final QueryDocumentSnapshot<Map<String, dynamic>> solicitud;

  @override
  State<_RespuestaCotizacion> createState() => _RespuestaCotizacionState();
}

class _RespuestaCotizacionState extends State<_RespuestaCotizacion> {
  bool _guardando = false;
  String? _error;

  Future<void> _responder(bool acepta, {String? motivo}) async {
    if (_guardando) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await widget.solicitud.reference.update({
        'estado': acepta ? 'Confirmada' : 'Cancelada',
        'respondidaEn': FieldValue.serverTimestamp(),
        if (!acepta && motivo != null && motivo.isNotEmpty)
          'motivoRechazo': motivo,
      });
      if (mounted) Navigator.pop(context);
    } on FirebaseException {
      if (mounted) {
        setState(
          () => _error =
              'No se pudo guardar la respuesta. Cerrá el detalle y revisá el estado o la vigencia.',
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _aceptar() async {
    final acepta = await showDialog<bool>(
      context: context,
      builder: (context) => _dialogo(
        context,
        titulo: '¿Aceptar la cotización?',
        contenido: Text(
          'CADISA confirmará la visita por ${_colones(widget.solicitud.data()['total'])}.',
          style: FlutterFlowTheme.of(context).bodyMedium,
        ),
        accion: 'Aceptar',
        alConfirmar: () => Navigator.pop(context, true),
      ),
    );
    if (mounted && acepta == true) await _responder(true);
  }

  Future<void> _rechazar() async {
    final motivo = await showDialog<String>(
      context: context,
      builder: (_) => const _ConfirmarRechazo(),
    );
    if (mounted && motivo != null) await _responder(false, motivo: motivo);
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    final vence = widget.solicitud.data()['venceEn'];
    if (vence is! Timestamp || !vence.toDate().isAfter(DateTime.now())) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: _textoChico(context, 'Esta cotización ya venció.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _guardando ? null : _rechazar,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tema.error,
                    side: BorderSide(color: tema.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Rechazar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _botonPrincipal(
                  context,
                  'Aceptar cotización',
                  _guardando ? null : _aceptar,
                ),
              ),
            ],
          ),
          if (_error != null) _mensajeError(context, _error!),
        ],
      ),
    );
  }
}

class _ConfirmarRechazo extends StatefulWidget {
  const _ConfirmarRechazo();

  @override
  State<_ConfirmarRechazo> createState() => _ConfirmarRechazoState();
}

class _ConfirmarRechazoState extends State<_ConfirmarRechazo> {
  String _motivo = '';

  @override
  Widget build(BuildContext context) {
    return _dialogo(
      context,
      titulo: '¿Rechazar la cotización?',
      contenido: TextField(
        style: FlutterFlowTheme.of(context).bodyMedium,
        decoration: const InputDecoration(labelText: 'Motivo (opcional)'),
        maxLength: 500,
        onChanged: (texto) => _motivo = texto.trim(),
      ),
      accion: 'Confirmar rechazo',
      alConfirmar: () => Navigator.pop(context, _motivo),
      peligro: true,
    );
  }
}
