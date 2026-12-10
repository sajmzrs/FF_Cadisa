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

import '/auth/firebase_auth/auth_util.dart';

const _categorias = [
  'Limpieza profunda',
  'Desinfección',
  'Cortinas y persianas',
  'Pisos',
  'Servicios especiales',
  'Venta e instalación',
];
const _entornos = ['Residencial', 'Comercial', 'Industrial'];

class CatalogoAdministrativoCadisa extends StatefulWidget {
  const CatalogoAdministrativoCadisa({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  State<CatalogoAdministrativoCadisa> createState() =>
      _CatalogoAdministrativoCadisaState();
}

class _CatalogoAdministrativoCadisaState
    extends State<CatalogoAdministrativoCadisa> {
  late final _perfil = currentUserReference == null
      ? null
      : UsersRecord.getDocument(currentUserReference!);
  late final _servicios = queryServiciosRecord();
  final _cambiando = <String>{};

  Future<void> _editar([ServiciosRecord? servicio]) async {
    final guardado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _FormularioServicio(servicio: servicio),
    );
    if (mounted && guardado == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(servicio == null
                ? 'Servicio agregado.'
                : 'Cambios guardados.')),
      );
    }
  }

  Future<void> _cambiarEstado(ServiciosRecord servicio, bool activo) async {
    final id = servicio.reference.id;
    if (!_cambiando.add(id)) return;
    setState(() {});
    try {
      await servicio.reference.update({'activo': activo});
    } on FirebaseException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cambiar la visibilidad.')),
        );
      }
    } finally {
      if (mounted) setState(() => _cambiando.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        height: widget.height,
        child: StreamBuilder<UsersRecord>(
          stream: _perfil,
          builder: (context, perfil) {
            final admin = perfil.data?.rol == 'admin';
            final tema = FlutterFlowTheme.of(context);
            return Scaffold(
              backgroundColor: tema.primaryBackground,
              appBar: AppBar(
                title: Text('Catálogo de servicios', style: tema.titleMedium),
                backgroundColor: tema.primaryBackground,
                foregroundColor: tema.primaryText,
              ),
              floatingActionButton: admin
                  ? FloatingActionButton.extended(
                      onPressed: () => _editar(),
                      backgroundColor: tema.secondary,
                      foregroundColor: tema.primaryText,
                      icon: const Icon(Icons.add),
                      label: const Text('Nuevo servicio'),
                    )
                  : null,
              body: _cuerpo(perfil, admin),
            );
          },
        ),
      );

  Widget _cuerpo(AsyncSnapshot<UsersRecord> perfil, bool admin) {
    if (perfil.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!admin) {
      return const Center(
          child: Text('Esta pantalla requiere acceso de administrador.'));
    }
    final tema = FlutterFlowTheme.of(context);
    return StreamBuilder<List<ServiciosRecord>>(
      stream: _servicios,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
              child: Text('No se pudo cargar el catálogo administrativo.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final servicios = snapshot.data!.toList()
          ..sort((a, b) =>
              a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()));
        if (servicios.isEmpty) {
          return const Center(
              child: Text('Todavía no hay servicios en el catálogo.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          itemCount: servicios.length,
          itemBuilder: (context, index) {
            final servicio = servicios[index];
            final nombre = servicio.titulo.isEmpty
                ? 'Servicio sin nombre'
                : servicio.titulo;
            final precio = NumberFormat.decimalPattern('en_US')
                .format(servicio.precioBase)
                .replaceAll(',', ' ')
                .replaceAll('.', ',');
            return Card(
              color: tema.secondaryBackground,
              margin: const EdgeInsets.only(bottom: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: tema.alternate),
              ),
              elevation: 0,
              child: ListTile(
                onTap: () => _editar(servicio),
                leading: Icon(Icons.cleaning_services_outlined,
                    color:
                        servicio.activo ? tema.secondary : tema.secondaryText),
                title: Text(nombre,
                    style: tema.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  '${servicio.categoria.isEmpty ? 'Sin categoría' : servicio.categoria} · desde ₡$precio',
                  style: tema.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Semantics(
                  label: 'Visibilidad de $nombre',
                  child: Switch(
                    value: servicio.activo,
                    activeThumbColor: Colors.white,
                    activeTrackColor: tema.secondary,
                    onChanged: _cambiando.contains(servicio.reference.id)
                        ? null
                        : (valor) => _cambiarEstado(servicio, valor),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FormularioServicio extends StatefulWidget {
  const _FormularioServicio({required this.servicio});

  final ServiciosRecord? servicio;

  @override
  State<_FormularioServicio> createState() => _FormularioServicioState();
}

class _FormularioServicioState extends State<_FormularioServicio> {
  final _form = GlobalKey<FormState>();
  DocumentReference? _nuevo;
  late final _titulo = TextEditingController(text: widget.servicio?.titulo);
  late final _descripcion =
      TextEditingController(text: widget.servicio?.descripcion);
  late final _duracion = TextEditingController(text: widget.servicio?.duracion);
  late final _unidad = TextEditingController(text: widget.servicio?.unidad);
  late final _precio = TextEditingController(
    text: widget.servicio?.hasPrecioBase() == true
        ? widget.servicio!.precioBase.toString()
        : '',
  );
  late String? _categoria = _categorias.contains(widget.servicio?.categoria)
      ? widget.servicio!.categoria
      : null;
  late final _seleccionados = <String>{
    ...?widget.servicio?.entornos.where(_entornos.contains),
  };
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    for (final campo in [_titulo, _descripcion, _duracion, _unidad, _precio]) {
      campo.dispose();
    }
    super.dispose();
  }

  double? _importe(String? texto) =>
      double.tryParse((texto ?? '').trim().replaceAll(',', '.'));

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    if (_seleccionados.isEmpty) {
      setState(() => _error = 'Seleccioná al menos un entorno.');
      return;
    }
    final servicio = widget.servicio;
    final datos = {
      'titulo': _titulo.text.trim(),
      'descripcion': _descripcion.text.trim(),
      'categoria': _categoria!,
      'precioBase': _importe(_precio.text)!,
      'duracion': _duracion.text.trim(),
      'unidad': _unidad.text.trim(),
      'entornos': _entornos.where(_seleccionados.contains).toList(),
    };
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      if (servicio == null) {
        final referencia = _nuevo ??= ServiciosRecord.collection.doc();
        await FirebaseFirestore.instance.runTransaction((tx) async {
          if (!(await tx.get(referencia)).exists) {
            tx.set(referencia,
                {...datos, 'activo': true, 'inclusiones': <String>[]});
          }
        });
      } else {
        await servicio.reference.update(datos);
      }
      if (mounted) Navigator.pop(context, true);
    } on FirebaseException {
      if (mounted)
        setState(() =>
            _error = 'No se pudo guardar el servicio. Intentá nuevamente.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _campo(TextEditingController control, String etiqueta, int limite,
          {int lineas = 1, bool obligatorio = true}) =>
      TextFormField(
        controller: control,
        enabled: !_guardando,
        maxLength: limite,
        maxLines: lineas,
        decoration: InputDecoration(
            labelText: etiqueta,
            counterText: '',
            border: const OutlineInputBorder()),
        validator: (valor) => obligatorio && (valor ?? '').trim().isEmpty
            ? 'Completá este campo'
            : null,
      );

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 22, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                children: [
                  Expanded(
                      child: Text(
                          widget.servicio == null
                              ? 'Nuevo servicio'
                              : 'Editar servicio',
                          style: tema.titleMedium)),
                  CloseButton(
                      onPressed:
                          _guardando ? () {} : () => Navigator.pop(context)),
                ],
              ),
              _campo(_titulo, 'Nombre del servicio', 100),
              DropdownButtonFormField<String>(
                value: _categoria,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Categoría', border: OutlineInputBorder()),
                items: [
                  for (final categoria in _categorias)
                    DropdownMenuItem(value: categoria, child: Text(categoria))
                ],
                onChanged: _guardando
                    ? null
                    : (valor) => setState(() => _categoria = valor),
                validator: (valor) =>
                    valor == null ? 'Seleccioná una categoría' : null,
              ),
              _campo(_descripcion, 'Descripción', 1600, lineas: 3),
              Text('Entornos', style: tema.bodyMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final entorno in _entornos)
                    FilterChip(
                      label: Text(entorno),
                      selected: _seleccionados.contains(entorno),
                      onSelected: _guardando
                          ? null
                          : (seleccionado) => setState(() {
                                if (seleccionado) {
                                  _seleccionados.add(entorno);
                                  _error = null;
                                } else {
                                  _seleccionados.remove(entorno);
                                }
                              }),
                    ),
                ],
              ),
              TextFormField(
                controller: _precio,
                enabled: !_guardando,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Precio de referencia',
                    prefixText: '₡ ',
                    border: OutlineInputBorder()),
                validator: (valor) {
                  final precio = _importe(valor);
                  return precio == null ||
                          !precio.isFinite ||
                          precio <= 0 ||
                          precio > 100000000
                      ? 'Ingresá un precio válido mayor a cero'
                      : null;
                },
              ),
              _campo(_unidad, 'Unidad (opcional)', 30, obligatorio: false),
              _campo(_duracion, 'Duración (ej. 2 a 4 horas)', 80),
              if (_error != null)
                Text(_error!,
                    style: tema.bodySmall.copyWith(color: tema.error)),
              FilledButton(
                onPressed: _guardando ? null : _guardar,
                style: FilledButton.styleFrom(backgroundColor: tema.primary),
                child: Text(_guardando ? 'Guardando…' : 'Guardar servicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
