import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/vaccination/presentation/widgets/vaccination_series_list.dart';
import 'package:uheft/features/vaccination/presentation/widgets/vaccination_timeline_view.dart';

/// Eigener Bildschirm für Links aus Erinnerungen; in der App stehen die
/// Impfungen unter „Vorsorge › Impfungen“.
class VaccinationsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const Scaffold(body: SizedBox.shrink());
    return Scaffold(
      appBar: AppBar(
        title: Text('${VaccinationTexts.title} · ${child.firstName}'),
        actions: const [AddVaccinationButton()],
      ),
      body: const VaccinationsView(),
    );
  }
}

class AddVaccinationButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Impfungen eintragen',
    onPressed: () => context.push(Routes.vaccinationNew()),
    icon: const Icon(Icons.add_rounded),
  );
}

/// Impfkalender des Kindes, Impftermine und eingetragene Impfungen – nach Terminen (Standard) oder je Impfstoff.
class VaccinationsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    final t = Theme.of(context);
    final bySeries = watchBool(ref, AppSettings.vaccinationsBySeries);
    return AsyncGate(
      state: ref.watch(childDataProvider),
      child: ListView(
        padding: listPadding(context, top: 0),
        children: [
          Row(
            children: [
              Expanded(child: Text(vaccinationSourceShort, style: t.muted)),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: const [
                  ButtonSegment(value: false, icon: Icon(Icons.event_note_rounded), tooltip: VaccinationTexts.byDate),
                  ButtonSegment(value: true, icon: Icon(Icons.view_list_rounded), tooltip: VaccinationTexts.bySeries),
                ],
                selected: {bySeries},
                onSelectionChanged: (v) => writeBoolSetting(ref, AppSettings.vaccinationsBySeries, value: v.first),
              ),
              const InfoButton(title: 'Impfkalender', text: '$vaccinationSource.\n\n${VaccinationTexts.disclaimer}'),
            ],
          ),
          if (bySeries) VaccinationSeriesList(child: child) else VaccinationTimelineView(child: child),
        ],
      ),
    );
  }
}
