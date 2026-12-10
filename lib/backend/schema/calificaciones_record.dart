import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Una calificación del cliente por cada servicio finalizado.
class CalificacionesRecord extends FirestoreRecord {
  CalificacionesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "solicitudId" field.
  String? _solicitudId;
  String get solicitudId => _solicitudId ?? '';
  bool hasSolicitudId() => _solicitudId != null;

  // "estrellas" field.
  int? _estrellas;
  int get estrellas => _estrellas ?? 0;
  bool hasEstrellas() => _estrellas != null;

  // "aspectos" field.
  List<String>? _aspectos;
  List<String> get aspectos => _aspectos ?? const [];
  bool hasAspectos() => _aspectos != null;

  // "comentario" field.
  String? _comentario;
  String get comentario => _comentario ?? '';
  bool hasComentario() => _comentario != null;

  // "creadaEn" field.
  DateTime? _creadaEn;
  DateTime? get creadaEn => _creadaEn;
  bool hasCreadaEn() => _creadaEn != null;

  void _initializeFields() {
    _solicitudId = snapshotData['solicitudId'] as String?;
    _estrellas = castToType<int>(snapshotData['estrellas']);
    _aspectos = getDataList(snapshotData['aspectos']);
    _comentario = snapshotData['comentario'] as String?;
    _creadaEn = snapshotData['creadaEn'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('calificaciones');

  static Stream<CalificacionesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CalificacionesRecord.fromSnapshot(s));

  static Future<CalificacionesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CalificacionesRecord.fromSnapshot(s));

  static CalificacionesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      CalificacionesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CalificacionesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CalificacionesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'CalificacionesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CalificacionesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createCalificacionesRecordData({
  String? solicitudId,
  int? estrellas,
  String? comentario,
  DateTime? creadaEn,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'solicitudId': solicitudId,
      'estrellas': estrellas,
      'comentario': comentario,
      'creadaEn': creadaEn,
    }.withoutNulls,
  );

  return firestoreData;
}

class CalificacionesRecordDocumentEquality
    implements Equality<CalificacionesRecord> {
  const CalificacionesRecordDocumentEquality();

  @override
  bool equals(CalificacionesRecord? e1, CalificacionesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.solicitudId == e2?.solicitudId &&
        e1?.estrellas == e2?.estrellas &&
        listEquality.equals(e1?.aspectos, e2?.aspectos) &&
        e1?.comentario == e2?.comentario &&
        e1?.creadaEn == e2?.creadaEn;
  }

  @override
  int hash(CalificacionesRecord? e) => const ListEquality().hash([
        e?.solicitudId,
        e?.estrellas,
        const ListEquality().hash(e?.aspectos),
        e?.comentario,
        e?.creadaEn
      ]);

  @override
  bool isValidKey(Object? o) => o is CalificacionesRecord;
}
