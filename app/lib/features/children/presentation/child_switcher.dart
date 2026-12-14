import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/children/data/children_repository.dart';

class ChildAvatar extends StatelessWidget {
  const new(this.child, {super.key, this.radius = 20});

  final Child child;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: Color(child.colorValue),
    // Initiale skaliert mit dem Avatar; die Kinderfarben sind hell, daher dunkle Schrift.
    child: Padding(
      padding: EdgeInsets.all(radius * 0.35),
      child: FittedBox(
        child: Text(
          child.firstName.isEmpty ? '?' : child.firstName.characters.first.toUpperCase(),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.black87),
        ),
      ),
    ),
  );
}

/// Kopfzeile mit Name und Alter: Tippen bearbeitet das Kind, der Pfeil wechselt es, rechts „Heft scannen“.
class ChildHeader extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    final t = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: '${child.firstName} bearbeiten',
            child: InkWell(
              borderRadius: AppRadius.button,
              onTap: () => context.push(Routes.childEdit(child.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: Gap.xs),
                child: Row(
                  children: [
                    ChildAvatar(child, radius: 24),
                    const SizedBox(width: Gap.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(child.firstName, style: t.textTheme.headlineSmall, overflow: TextOverflow.ellipsis),
                          Text(
                            '${ageLabel(child.birthDate, ref.watch(todayProvider))} · geb. ${formatDate(child.birthDate)}',
                            style: t.muted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Kind wechseln oder hinzufügen',
          onPressed: () => showChildSwitcher(context, ref),
          icon: const Icon(Icons.swap_horiz_rounded),
        ),
        const ScanButton(),
      ],
    );
  }
}

/// „Heft scannen“ – im Kopf von Übersicht und Vorsorge statt als schwebender Button.
class ScanButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: 'Heft scannen',
    onPressed: () => context.push(Routes.scan()),
    icon: const Icon(Icons.document_scanner_rounded),
  );
}

void showChildSwitcher(BuildContext context, WidgetRef ref) {
  showAppSheet<void>(
    context,
    builder: (sheet) => Consumer(
      builder: (context, ref, _) {
        final children = ref.watch(childrenProvider).value ?? const [];
        final current = ref.watch(currentChildProvider);
        return AppSheetBody(
          edgeToEdge: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in children)
                ListTile(
                  leading: ChildAvatar(c),
                  title: Text(c.firstName),
                  subtitle: Text(ageLabel(c.birthDate, ref.watch(todayProvider))),
                  trailing: c.id == current?.id ? const Icon(Icons.check_rounded) : null,
                  onTap: () {
                    ref.read(childrenRepositoryProvider).select(c.id);
                    Navigator.pop(sheet);
                  },
                ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.add)),
                title: const Text('Weiteres Kind hinzufügen'),
                onTap: () {
                  Navigator.pop(sheet);
                  context.push(Routes.childNew);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    ),
  );
}
