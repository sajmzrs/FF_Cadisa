import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Equipos de limpieza asignables a citas confirmadas.
class CuadrillasRecord extends FirestoreRecord {
  CuadrillasRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "nombre" field.
  String? _nombre;
  String get nombre => _nombre ?? '';
  bool hasNombre() => _nombre != null;

  // "encargado" field.
  String? _encargado;
  String get encargado => _encargado ?? '';
  bool hasEncargado() => _encargado != null;

  // "tecnicos" field.
  int? _tecnicos;
  int get tecnicos => _tecnicos ?? 0;
  bool hasTecnicos() => _tecnicos != null;

  // "placa" field.
  String? _placa;
  String get placa => _placa ?? '';
  bool hasPlaca() => _placa != null;

  // "activa" field.
  bool? _activa;
  bool get activa => _activa ?? false;
  bool hasActiva() => _activa != null;

  void _initializeFields() {
    _nombre = snapshotData['nombre'] as String?;
    _encargado = snapshotData['encargado'] as String?;
    _tecnicos = castToType<int>(snapshotData['tecnicos']);
    _placa = snapshotData['placa'] as String?;
    _activa = snapshotData['activa'] as bool?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('cuadrillas');

  static Stream<CuadrillasRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CuadrillasRecord.fromSnapshot(s));

  static Future<CuadrillasRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CuadrillasRecord.fromSnapshot(s));

  static CuadrillasRecord fromSnapshot(DocumentSnapshot snapshot) =>
      CuadrillasRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CuadrillasRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CuadrillasRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'CuadrillasRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CuadrillasRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createCuadrillasRecordData({
  String? nombre,
  String? encargado,
  int? tecnicos,
  String? placa,
  bool? activa,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'nombre': nombre,
      'encargado': encargado,
      'tecnicos': tecnicos,
      'placa': placa,
      'activa': activa,
    }.withoutNulls,
  );

  return firestoreData;
}

class CuadrillasRecordDocumentEquality implements Equality<CuadrillasRecord> {
  const CuadrillasRecordDocumentEquality();

  @override
  bool equals(CuadrillasRecord? e1, CuadrillasRecord? e2) {
    return e1?.nombre == e2?.nombre &&
        e1?.encargado == e2?.encargado &&
        e1?.tecnicos == e2?.tecnicos &&
        e1?.placa == e2?.placa &&
        e1?.activa == e2?.activa;
  }

  @override
  int hash(CuadrillasRecord? e) => const ListEquality()
      .hash([e?.nombre, e?.encargado, e?.tecnicos, e?.placa, e?.activa]);

  @override
  bool isValidKey(Object? o) => o is CuadrillasRecord;
}
