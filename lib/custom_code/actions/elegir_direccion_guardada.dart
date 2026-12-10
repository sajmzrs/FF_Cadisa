// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import '/custom_code/widgets/direcciones_cadisa.dart';

Future<String> elegirDireccionGuardada(BuildContext context) async {
  final libreta = libretaCadisaActual();
  if (libreta == null) return '';
  try {
    final principal = await libreta.get();
    final entradas =
        await libreta.collection('entradas').orderBy('creadaEn').get();
    if (!context.mounted) return '';
    final principalId = principal.data()?['principalId'];
    final opciones = entradas.docs.toList()
      ..sort((a, b) {
        if (a.id == b.id) return 0;
        if (a.id == principalId) return -1;
        if (b.id == principalId) return 1;
        return a.id.compareTo(b.id);
      });
    final resultado = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(18),
          children: [
            Text('Elegí una dirección',
                style: FlutterFlowTheme.of(context).titleMedium),
            if (opciones.isEmpty)
              const ListTile(
                  title: Text('Aún no tenés direcciones guardadas en Perfil.')),
            for (final opcion in opciones)
              ListTile(
                leading: const Icon(Icons.place_outlined),
                title: Text(opcion.data()['nombre'] as String),
                subtitle: Text(textoDireccionCadisa(opcion.data())),
                trailing:
                    opcion.id == principalId ? const Text('Principal') : null,
                onTap: () =>
                    Navigator.pop(context, textoDireccionCadisa(opcion.data())),
              ),
          ],
        ),
      ),
    );
    return resultado ?? '';
  } on FirebaseException {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'No se pudieron consultar tus direcciones. Podés escribirla.')),
      );
    }
    return '';
  }
}
