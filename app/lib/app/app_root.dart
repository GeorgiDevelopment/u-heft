import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app.dart';
import 'package:uheft/core/backup/backup_lock.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/theme/app_theme.dart';

/// Öffnet die Daten und besitzt den [ProviderScope]. Kann die Oberfläche mit
/// geschlossener Datenbank neu starten – nötig, um bei einer Wiederherstellung
/// Dateien und Schlüssel auszutauschen.
class AppRoot extends StatefulWidget {
  const new({required this.open, this.discardData, this.overrides = const [], super.key});

  final Future<AppEnvironment> Function() open;

  /// Unlesbare Daten verwerfen (Datenbank ohne Schlüssel, siehe [DataKeysMissingException]).
  final Future<void> Function()? discardData;

  /// Dienste, die einen Neustart überdauern (z. B. Benachrichtigungen), und Test-Fakes.
  final List<Override> overrides;

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  AppEnvironment? _env;
  Object? _error;

  /// Überdauert den Neustart: Sichern und Wiederherstellen laufen nie gleichzeitig.
  final _lock = BackupLock();
  int _generation = 0;
  StartupNotice _notice = StartupNotice.none;

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _env?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final env = await widget.open();
      if (mounted) setState(() => _env = env);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _restart(WhileClosed whileClosed) async {
    final env = _env;
    if (env == null) return;
    // Zuerst den Scope abbauen (beendet alle Streams auf die Datenbank) …
    setState(() => _env = null);
    await WidgetsBinding.instance.endOfFrame;
    await env.dispose();
    // … dann bei geschlossener Datenbank arbeiten und neu öffnen.
    try {
      _notice = await whileClosed(env);
    } on Object {
      _notice = StartupNotice.restoreFailed;
    }
    _generation++;
    await _open();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final discard = widget.discardData;
    if (error is DataKeysMissingException && discard != null) {
      return DataKeysMissingApp(
        onStartOver: () async {
          await discard();
          setState(() => _error = null);
          await _open();
        },
      );
    }
    if (error != null) return StartupErrorApp(error: error);
    final env = _env;
    if (env == null) return const _Splash();
    final notice = _notice == StartupNotice.none ? env.notice : _notice;
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        appEnvironmentProvider.overrideWithValue(env),
        daosProvider.overrideWithValue(env.daos),
        fileCryptoProvider.overrideWithValue(env.files),
        appRestartProvider.overrideWithValue(_restart),
        backupLockProvider.overrideWithValue(_lock),
        startupNoticeProvider.overrideWith(() => StartupNoticeController(notice)),
        ...widget.overrides,
      ],
      child: const UheftApp(),
    );
  }
}

class _Splash extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    home: const Scaffold(body: Center(child: CircularProgressIndicator())),
  );
}

/// Daten ohne Schlüssel (z. B. vom Betriebssystem auf ein neues Gerät übertragen):
/// erklären und einen Neubeginn anbieten – danach lässt sich die eigene Sicherung
/// über „Aus Sicherung wiederherstellen“ einspielen.
class DataKeysMissingApp extends StatelessWidget {
  const new({required this.onStartOver, super.key});

  final Future<void> Function() onStartOver;

  static const title = 'Diese Daten lassen sich auf diesem Gerät nicht öffnen';

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    home: Scaffold(
      body: SafeArea(
        child: Builder(
          builder: (context) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.key_off_outlined, size: 56),
              const SizedBox(height: 16),
              const Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              const Text(
                'Die Daten wurden ohne ihren Schlüssel auf dieses Gerät übertragen, z. B. beim Gerätewechsel. '
                'Der Schlüssel bleibt zum Schutz auf dem alten Gerät.\n\n'
                'Beginne neu und spiele danach deine U-Heft-Sicherung mit dem Wiederherstellungscode ein. '
                'Hast du noch das alte Gerät, erstelle dort zuerst eine Sicherung.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Neu beginnen?'),
                      content: const Text('Die nicht lesbaren Daten auf diesem Gerät werden gelöscht.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
                        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Neu beginnen')),
                      ],
                    ),
                  );
                  if (ok ?? false) await onStartOver();
                },
                child: const Text('Neu beginnen'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Die verschlüsselten Daten ließen sich nicht öffnen.
class StartupErrorApp extends StatelessWidget {
  const new({required this.error, super.key});

  final Object error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    home: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 56),
              const SizedBox(height: 16),
              const Text(
                'Die geschützten Daten konnten nicht geöffnet werden.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              const Text(
                'Bitte starte die App neu. Falls das Problem bleibt, wende dich an ${Brand.supportEmail}.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (context) =>
                    Text('$error', style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
