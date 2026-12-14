import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/agenda/agenda.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/children/presentation/child_switcher.dart';
import 'package:uheft/features/notifications/presentation/notifications_offer_card.dart';
import 'package:uheft/features/overview/application/agenda_labels.dart';
import 'package:uheft/features/overview/application/agenda_provider.dart';
import 'package:uheft/features/overview/presentation/widgets/next_card.dart';
import 'package:uheft/features/overview/presentation/widgets/overview_sections.dart';

class OverviewScreen extends ConsumerStatefulWidget {
  const new({super.key});

  /// So viele weitere Termine zeigt die Übersicht; alles Weitere steht in „Vorsorge“.
  static const moreCount = 4;

  @override
  ConsumerState<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends ConsumerState<OverviewScreen> {
  final _pages = PageController();

  /// Erster Eintrag beim letzten Aufbau – ändert er sich, zeigt die Karte wieder ihn.
  String? _firstKey;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Nach Änderungen der Agenda auf einer gültigen Karte bleiben.
  void _keepPageValid(List<AgendaItem> cards) {
    final first = cards.isEmpty ? null : agendaKey(cards.first);
    final changed = first != _firstKey;
    _firstKey = first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pages.hasClients || cards.isEmpty) return;
      final page = _pages.page?.round() ?? 0;
      if (changed && page != 0) {
        _pages.jumpToPage(0);
      } else if (page > cards.length - 1) {
        _pages.jumpToPage(cards.length - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    final data = ref.watch(childDataProvider);
    if (child == null) {
      return Scaffold(
        body: SafeArea(
          child: AsyncGate(state: data, child: const SizedBox.shrink()),
        ),
      );
    }
    final agenda = ref.watch(agendaProvider);
    final next = agenda.firstOrNull;
    // Ausgelassenes steht am Ende der Agenda – immer zeigen, damit man es zurückholen kann.
    final more = [
      ...agenda.skip(1).where((i) => !i.skipped).take(OverviewScreen.moreCount),
      ...agenda.skip(1).where((i) => i.skipped),
    ];
    // Zum nächsten Termin wischen: dieselben Einträge wie unter „Weitere Termine“.
    final cards = [?next, ...more];
    _keepPageValid(cards);

    return Scaffold(
      body: SafeArea(
        child: AsyncGate(
          state: data,
          child: ListView(
            padding: listPadding(context),
            children: [
              const ChildHeader(),
              const SizedBox(height: 16),
              if (next == null)
                const AllDoneCard()
              else
                SwipeCards(
                  controller: _pages,
                  count: cards.length,
                  itemLabel: 'Termin',
                  itemBuilder: (_, i) =>
                      NextCard(key: ValueKey(agendaKey(cards[i])), child: child, item: cards[i], position: i),
                ),
              // Einmaliges Angebot – direkt unter dem Termin, um den es geht.
              const NotificationsOfferCard(),
              if (more.isNotEmpty) ...[
                SectionTitle(
                  'Weitere Termine',
                  trailing: TextButton(onPressed: () => context.go(Routes.exams), child: const Text('Alle')),
                ),
                Card(
                  child: Column(
                    children: [for (final item in more) AgendaTile(child: child, item: item)],
                  ),
                ),
              ],
              LatestMeasurement(child: child),
              // Mit nächster Untersuchung stehen die Fragen direkt in deren Karte.
              if (next is! ExamAgendaItem) QuestionsCard(child: child, nextExamId: null),
              const OverviewProgress(),
            ],
          ),
        ),
      ),
    );
  }
}
