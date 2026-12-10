import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Registra los avisos que cada cliente abrió en su bandeja.
class NotificacionesRecord extends FirestoreRecord {
  NotificacionesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "usuarioId" field.
  String? _usuarioId;
  String get usuarioId => _usuarioId ?? '';
  bool hasUsuarioId() => _usuarioId != null;

  // "solicitudId" field.
  String? _solicitudId;
  String get solicitudId => _solicitudId ?? '';
  bool hasSolicitudId() => _solicitudId != null;

  // "evento" field.
  String? _evento;
  String get evento => _evento ?? '';
  bool hasEvento() => _evento != null;

  // "leidaEn" field.
  DateTime? _leidaEn;
  DateTime? get leidaEn => _leidaEn;
  bool hasLeidaEn() => _leidaEn != null;

  void _initializeFields() {
    _usuarioId = snapshotData['usuarioId'] as String?;
    _solicitudId = snapshotData['solicitudId'] as String?;
    _evento = snapshotData['evento'] as String?;
    _leidaEn = snapshotData['leidaEn'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('notificaciones');

  static Stream<NotificacionesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => NotificacionesRecord.fromSnapshot(s));

  static Future<NotificacionesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => NotificacionesRecord.fromSnapshot(s));

  static NotificacionesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      NotificacionesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static NotificacionesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      NotificacionesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'NotificacionesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is NotificacionesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createNotificacionesRecordData({
  String? usuarioId,
  String? solicitudId,
  String? evento,
  DateTime? leidaEn,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'usuarioId': usuarioId,
      'solicitudId': solicitudId,
      'evento': evento,
      'leidaEn': leidaEn,
    }.withoutNulls,
  );

  return firestoreData;
}

class NotificacionesRecordDocumentEquality
    implements Equality<NotificacionesRecord> {
  const NotificacionesRecordDocumentEquality();

  @override
  bool equals(NotificacionesRecord? e1, NotificacionesRecord? e2) {
    return e1?.usuarioId == e2?.usuarioId &&
        e1?.solicitudId == e2?.solicitudId &&
        e1?.evento == e2?.evento &&
        e1?.leidaEn == e2?.leidaEn;
  }

  @override
  int hash(NotificacionesRecord? e) => const ListEquality()
      .hash([e?.usuarioId, e?.solicitudId, e?.evento, e?.leidaEn]);

  @override
  bool isValidKey(Object? o) => o is NotificacionesRecord;
}
