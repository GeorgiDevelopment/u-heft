import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/children/presentation/child_switcher.dart';
import 'package:uheft/features/participation_card/presentation/participation_card_screen.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';

class MoreScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    Widget tile(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Mehr')),
      body: ListView(
        padding: listPadding(context, top: 0),
        children: [
          if (child != null)
            Card(
              child: ListTile(
                leading: ChildAvatar(child),
                title: Text(child.firstName),
                subtitle: const Text('Kind wechseln oder bearbeiten'),
                trailing: const Icon(Icons.swap_horiz_rounded),
                onTap: () => showChildSwitcher(context, ref),
              ),
            ),
          const SectionTitle('Für den Termin'),
          Card(
            child: Column(
              children: [
                tile(
                  Icons.question_answer_outlined,
                  'Meine Fragen',
                  'Notizen für den nächsten Termin',
                  () => context.push(Routes.notes()),
                ),
                tile(
                  Icons.badge_outlined,
                  'Teilnahmekarte',
                  'Nachweis für Kita & Schule – ohne Befunde',
                  () => context.push(Routes.card),
                ),
                tile(
                  Icons.picture_as_pdf_outlined,
                  'Heft als PDF',
                  'Zusammenfassung aller Ergebnisse',
                  () => shareHeftSummary(context, ref),
                ),
              ],
            ),
          ),
          const SectionTitle('Aus dem Heft'),
          Card(
            child: Column(
              children: [
                tile(
                  Icons.palette_outlined,
                  'Stuhlfarbkarte',
                  'Stuhlfarbe in den ersten Wochen beobachten',
                  () => context.push(Routes.stool),
                ),
                tile(
                  Icons.sentiment_satisfied_alt_rounded,
                  'Zähne',
                  'Milchzähne und Durchbruch',
                  () => context.push(Routes.teeth),
                ),
                if (ref.watch(vaccinationsEnabledProvider))
                  tile(
                    Icons.vaccines_outlined,
                    VaccinationTexts.title,
                    'Impfkalender und Einträge aus dem Impfausweis',
                    () => context.go(Routes.vaccinationCalendar),
                  ),
              ],
            ),
          ),
          const SectionTitle('App'),
          Card(
            child: Column(
              children: [
                tile(
                  Icons.tune_rounded,
                  'Einstellungen',
                  'Funktionen, App-Sperre und Datenschutz',
                  () => context.push(Routes.settings),
                ),
                tile(
                  Icons.info_outline_rounded,
                  'Über ${Brand.appName}',
                  Brand.madeBy,
                  () => context.push(Routes.about),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
