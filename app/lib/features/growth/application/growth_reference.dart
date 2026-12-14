import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';

/// Wachstumsreferenz für Perzentilkurven – derzeit keine. Die WHO-Daten stehen unter CC BY-NC-SA 3.0 IGO; ob das zur
/// GPL der App passt, ist offen. Für eine passend lizenzierte
/// Referenz hier eine [GrowthReference] liefern; Diagramm und Perzentil-Anzeige nutzen sie dann wieder.
final growthReferenceProvider = FutureProvider<GrowthReference?>((ref) async => null);

Sex? sexOf(Child child) => switch (child.sex) {
  'm' => Sex.male,
  'f' => Sex.female,
  _ => null,
};
