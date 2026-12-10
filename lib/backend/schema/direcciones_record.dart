import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Libreta privada por cliente y referencia a su dirección principal.
class DireccionesRecord extends FirestoreRecord {
  DireccionesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "principalId" field.
  String? _principalId;
  String get principalId => _principalId ?? '';
  bool hasPrincipalId() => _principalId != null;

  void _initializeFields() {
    _principalId = snapshotData['principalId'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('direcciones');

  static Stream<DireccionesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => DireccionesRecord.fromSnapshot(s));

  static Future<DireccionesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => DireccionesRecord.fromSnapshot(s));

  static DireccionesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      DireccionesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static DireccionesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      DireccionesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'DireccionesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is DireccionesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createDireccionesRecordData({
  String? principalId,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'principalId': principalId,
    }.withoutNulls,
  );

  return firestoreData;
}

class DireccionesRecordDocumentEquality implements Equality<DireccionesRecord> {
  const DireccionesRecordDocumentEquality();

  @override
  bool equals(DireccionesRecord? e1, DireccionesRecord? e2) {
    return e1?.principalId == e2?.principalId;
  }

  @override
  int hash(DireccionesRecord? e) => const ListEquality().hash([e?.principalId]);

  @override
  bool isValidKey(Object? o) => o is DireccionesRecord;
}
