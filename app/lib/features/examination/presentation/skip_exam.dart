import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/examination/application/quick_result.dart';

/// Untersuchung auslassen – nach Rückfrage, danach mit „Rückgängig“.
Future<void> skipExam(BuildContext context, WidgetRef ref, Child child, ExamDefinition def) async {
  final ok = await confirm(
    context,
    title: '${def.title} auslassen?',
    message:
        'Die ${def.title} steht dann nicht mehr als nächster Termin an, ein eingetragener Termin entfällt. '
        'Solange sie noch möglich ist, kannst du sie zurückholen.',
    action: 'Auslassen',
    icon: Icons.do_not_disturb_on_outlined,
  );
  if (!ok || !context.mounted) return;
  final quick = ref.read(quickResultProvider);
  final previous = await quick.skip(childId: child.id, def: def);
  if (!context.mounted) return;
  showSnack(
    context,
    '${def.title} ausgelassen',
    action: SnackBarAction(label: 'Rückgängig', onPressed: () => quick.undo(previous)),
  );
}

/// Ausgelassene Untersuchung doch wieder vorsehen.
Future<void> resumeExam(BuildContext context, WidgetRef ref, Child child, ExamDefinition def) async {
  await ref.read(quickResultProvider).resume(childId: child.id, def: def);
  if (context.mounted) showSnack(context, '${def.title} ist wieder vorgesehen');
}
