import 'package:uheft/domain/catalog/form_catalog.dart';

/// Ergebnis von [adoptSuperseded].
typedef AdoptedFields = ({Map<String, Object?> findings, bool? vitaminK, String weight, String length, String remarks});

/// Übernimmt Werte aus früher doppelt geführten Heftfeldern
/// ([supersededFormItems]) in die Hauptfelder der Ergebnisseite. Die alten
/// Einträge fehlen danach in `findings` und entfallen beim nächsten Speichern.
/// Bereits ausgefüllte Hauptfelder haben Vorrang.
AdoptedFields adoptSuperseded({
  required Map<String, Object?> findings,
  bool? vitaminK,
  String weight = '',
  String length = '',
  String remarks = '',
}) {
  final rest = Map.of(findings);
  String? take(String id) {
    final v = rest.remove(id);
    return v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
  }

  final legacyVitaminK = switch (take('u1.other.vitamin_k.given')) {
    'ja' => true,
    'nein' => false,
    _ => null,
  };
  final legacyWeight = take('u1.exam.findings.weight');
  final legacyLength = take('u1.exam.findings.length');
  var mergedRemarks = remarks;
  for (final id in supersededFormItems.where((id) => id.endsWith('.measures.remarks'))) {
    final remark = take(id);
    if (remark == null || mergedRemarks.contains(remark)) continue;
    mergedRemarks = mergedRemarks.isEmpty ? remark : '$mergedRemarks\n$remark';
  }
  return (
    findings: rest,
    vitaminK: vitaminK ?? legacyVitaminK,
    weight: weight.isEmpty && legacyWeight != null ? legacyWeight.replaceAll('.', ',') : weight,
    length: length.isEmpty && legacyLength != null ? legacyLength.replaceAll('.', ',') : length,
    remarks: mergedRemarks,
  );
}
