import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/features/children/data/children_repository.dart';

/// Das aktuell angezeigte Kind (Fallback: das erste). Solange die Auswahl noch geladen wird `null` – sonst stünde
/// beim Start kurz das falsche Kind auf dem Bildschirm.
final currentChildProvider = Provider<Child?>((ref) {
  final children = ref.watch(childrenProvider).value ?? const [];
  if (children.isEmpty) return null;
  final selected = ref.watch(selectedChildIdProvider);
  if (selected.isLoading && !selected.hasValue) return null;
  return children.firstWhere((c) => c.id == selected.value, orElse: () => children.first);
});
