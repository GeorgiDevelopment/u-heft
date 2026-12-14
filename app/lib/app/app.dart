import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app_lifecycle.dart';
import 'package:uheft/app/app_root.dart';
import 'package:uheft/app/router.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/security/app_lock.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/german_localizations.dart';
import 'package:uheft/features/children/data/children_repository.dart';

class UheftApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider);
    if (children.hasError && !children.hasValue) return StartupErrorApp(error: children.error!);
    if (!children.hasValue) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp.router(
      title: Brand.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: const [GermanMaterialLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AppLockGate(
        child: AppLifecycleTasks(child: _StartupNoticeSnack(child: child ?? const SizedBox.shrink())),
      ),
    );
  }
}

/// Zeigt einmalig, wie ein Neustart (Wiederherstellen) ausgegangen ist.
class _StartupNoticeSnack extends ConsumerStatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  ConsumerState<_StartupNoticeSnack> createState() => _StartupNoticeSnackState();
}

class _StartupNoticeSnackState extends ConsumerState<_StartupNoticeSnack> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notice = ref.read(startupNoticeProvider);
      final text = switch (notice) {
        StartupNotice.none => null,
        StartupNotice.restored => 'Sicherung wiederhergestellt.',
        StartupNotice.restoreFailed => 'Wiederherstellen hat nicht geklappt – deine bisherigen Daten sind unverändert.',
        StartupNotice.restoreRolledBack =>
          'Das Wiederherstellen wurde unterbrochen – deine bisherigen Daten sind unverändert.',
      };
      if (text == null) return;
      ref.read(startupNoticeProvider.notifier).consume();
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 6)),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
