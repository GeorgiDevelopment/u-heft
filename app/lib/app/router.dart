import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app_shell.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/features/backup/presentation/recovery_code_screen.dart';
import 'package:uheft/features/backup/presentation/restore_screen.dart';
import 'package:uheft/features/children/data/children_repository.dart';
import 'package:uheft/features/children/presentation/child_form_screen.dart';
import 'package:uheft/features/dental/presentation/teeth_screen.dart';
import 'package:uheft/features/examination/presentation/exam_detail_screen.dart';
import 'package:uheft/features/examination/presentation/exam_edit_screen.dart';
import 'package:uheft/features/growth/presentation/growth_screen.dart';
import 'package:uheft/features/notes/presentation/notes_screen.dart';
import 'package:uheft/features/onboarding/presentation/onboarding_screen.dart';
import 'package:uheft/features/overview/presentation/overview_screen.dart';
import 'package:uheft/features/participation_card/presentation/participation_card_screen.dart';
import 'package:uheft/features/scan/presentation/scan_screen.dart';
import 'package:uheft/features/settings/presentation/about_screen.dart';
import 'package:uheft/features/settings/presentation/more_screen.dart';
import 'package:uheft/features/settings/presentation/settings_screen.dart';
import 'package:uheft/features/stool_card/presentation/stool_card_screen.dart';
import 'package:uheft/features/sync/presentation/family_invite_screen.dart';
import 'package:uheft/features/sync/presentation/family_join_screen.dart';
import 'package:uheft/features/sync/presentation/family_sync_screen.dart';
import 'package:uheft/features/timeline/presentation/timeline_screen.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_entry_screen.dart';
import 'package:uheft/features/vaccination/presentation/vaccinations_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.overview,
    redirect: (context, state) {
      final children = ref.read(childrenProvider);
      if (!children.hasValue) return null;
      final hasChildren = children.value!.isNotEmpty;
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      // Ohne Kind sind nur Onboarding, Anlegen, Deckblatt-Scan, Wiederherstellen und Koppeln erreichbar.
      final allowedWithoutChild = {
        Routes.onboarding,
        Routes.childNew,
        Routes.scan(),
        Routes.restore,
        Routes.familySync,
        Routes.familyInvite,
        Routes.familyJoin,
      };
      if (!hasChildren && !allowedWithoutChild.contains(state.matchedLocation)) return Routes.onboarding;
      if (hasChildren && atOnboarding) return Routes.overview;
      // Impfungen ausgeschaltet → nicht über alte Links erreichbar.
      if (state.matchedLocation.startsWith(Routes.vaccinations) && !ref.read(vaccinationsEnabledProvider)) {
        return Routes.more;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.overview, builder: (_, _) => const OverviewScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.exams,
                builder: (_, s) =>
                    TimelineScreen(initialFilter: TimelineFilter.values.asNameMap()[s.uri.queryParameters['filter']]),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.growth, builder: (_, _) => const GrowthScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.more, builder: (_, _) => const MoreScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/exam/:examId',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ExamDetailScreen(
          examId: s.pathParameters['examId']!,
          initialTab: int.tryParse(s.uri.queryParameters['tab'] ?? ''),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, s) => ExamEditScreen(examId: s.pathParameters['examId']!),
          ),
        ],
      ),
      GoRoute(
        path: '/scan',
        parentNavigatorKey: _rootKey,
        builder: (_, s) =>
            ScanScreen(examId: s.uri.queryParameters['exam'], onboarding: s.uri.queryParameters['onboarding'] == '1'),
      ),
      GoRoute(
        path: Routes.childNew,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ChildFormScreen(prefill: s.extra as ChildPrefill?),
      ),
      GoRoute(
        path: '/child/:id/edit',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ChildFormScreen(childId: s.pathParameters['id']),
      ),
      GoRoute(
        path: '/notes',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => NotesScreen(examId: s.uri.queryParameters['exam']),
      ),
      GoRoute(path: Routes.stool, parentNavigatorKey: _rootKey, builder: (_, _) => const StoolCardScreen()),
      GoRoute(path: Routes.teeth, parentNavigatorKey: _rootKey, builder: (_, _) => const TeethScreen()),
      GoRoute(path: Routes.card, parentNavigatorKey: _rootKey, builder: (_, _) => const ParticipationCardScreen()),
      GoRoute(path: Routes.settings, parentNavigatorKey: _rootKey, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.about, parentNavigatorKey: _rootKey, builder: (_, _) => const AboutScreen()),
      GoRoute(path: Routes.restore, parentNavigatorKey: _rootKey, builder: (_, _) => const RestoreScreen()),
      GoRoute(path: Routes.familySync, parentNavigatorKey: _rootKey, builder: (_, _) => const FamilySyncScreen()),
      GoRoute(path: Routes.familyInvite, parentNavigatorKey: _rootKey, builder: (_, _) => const FamilyInviteScreen()),
      GoRoute(
        path: Routes.familyJoin,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => FamilyJoinScreen(args: state.extra! as JoinArgs),
      ),
      GoRoute(
        path: '/settings/backup-code',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => RecoveryCodeScreen(replace: s.uri.queryParameters['replace'] == '1'),
      ),
      GoRoute(
        path: Routes.vaccinations,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const VaccinationsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, s) {
              final q = s.uri.queryParameters;
              final date = DateTime.tryParse(q['date'] ?? '');
              return VaccinationEntryScreen(
                preselected: q['v']?.split(',').where((id) => id.isNotEmpty).toList(),
                date: date == null ? null : DateTime.utc(date.year, date.month, date.day),
                visitId: q['visit'],
              );
            },
          ),
          GoRoute(
            path: ':id',
            builder: (_, s) => VaccinationEntryScreen(vaccinationId: s.pathParameters['id']),
          ),
        ],
      ),
    ],
  );
  ref
    ..listen(childrenProvider, (_, _) => router.refresh())
    ..listen(vaccinationsEnabledProvider, (_, _) => router.refresh());
  return router;
});
