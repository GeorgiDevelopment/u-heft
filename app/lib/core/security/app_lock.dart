import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/settings/app_settings.dart';

final appLockEnabledProvider = boolSettingProvider(AppSettings.appLock);

const _window = MethodChannel('de.georgidevelopment.uheft/window');

/// Inhalt nicht als Vorschau im App-Umschalter zeigen (bei eingeschalteter App-Sperre). Android: `FLAG_SECURE`/
/// Recents; iOS: native Abdeckung beim Verlassen (SceneDelegate) zusätzlich zur Abdeckung in [AppLockGate].
Future<void> setHideInRecents({required bool hide}) => _invokeWindow('setHideInRecents', {'hide': hide});

/// Android: Bildschirmfotos sperren, solange mindestens ein [reason] es verlangt (gesperrte App, Kopplungs-QR-Code).
/// Entsperrt sind Bildschirmfotos erlaubt; unter Android 12 und älter sperrt [setHideInRecents] sie mit.
Future<void> setBlockCapture({required String reason, required bool block}) =>
    _invokeWindow('setBlockCapture', {'reason': reason, 'block': block});

Future<void> _invokeWindow(String method, Map<String, Object> args) async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  try {
    await _window.invokeMethod<void>(method, args);
  } on MissingPluginException {
    // Tests ohne Plattform.
  }
}

/// Face ID / Fingerabdruck / Gerätecode mit eigenen deutschen Texten statt der
/// englischen Standardtexte des Systemdialogs.
Future<bool> authenticateUser(LocalAuthentication auth, String reason) => auth.authenticate(
  localizedReason: reason,
  persistAcrossBackgrounding: true,
  authMessages: const [
    AndroidAuthMessages(
      signInTitle: '${Brand.appName} entsperren',
      signInHint: 'Fingerabdruck, Gesicht oder Gerätecode',
      cancelButton: 'Abbrechen',
    ),
    IOSAuthMessages(localizedFallbackTitle: 'Code eingeben'),
  ],
);

/// Sperrt die App mit Face ID / Fingerabdruck / Gerätecode und verdeckt den
/// Inhalt im App-Umschalter – beides nur, wenn die App-Sperre eingeschaltet ist.
class AppLockGate extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// Nach so langer Zeit im Hintergrund wird erneut entsperrt.
  static const relockAfter = Duration(minutes: 1);

  /// Inhalt ist verdeckt (gesperrt oder im App-Umschalter): Entschlüsselte Scans werden dann nicht gehalten.
  static bool isCovered(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CoveredScope>()?.covered ?? false;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  final _auth = LocalAuthentication();
  bool _locked = true;
  bool _obscured = false;
  bool _authenticating = false;
  bool _captureBlocked = false;

  /// Nach einem abgebrochenen Entsperren nicht sofort erneut fragen, sondern auf den Button warten.
  bool _waitForButton = false;

  /// Monoton – unabhängig von der Uhrzeit des Geräts (sonst ließe sich die Sperre
  /// durch Zurückstellen der Uhr umgehen).
  Stopwatch? _background;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        if (!_authenticating) setState(() => _obscured = true);
      case AppLifecycleState.paused:
        _background ??= Stopwatch()..start();
        // Dekodierte Scans nicht im Bild-Cache lassen, solange die App im Hintergrund liegt.
        if (ref.read(appLockEnabledProvider).value ?? true) PaintingBinding.instance.imageCache.clear();
        setState(() => _obscured = true);
      case AppLifecycleState.resumed:
        final away = _background?.elapsed;
        _background = null;
        setState(() {
          _obscured = false;
          if (away != null && away > AppLockGate.relockAfter) {
            _locked = true;
            _waitForButton = false;
          }
        });
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_authenticating) return;
    setState(() => _authenticating = true);
    try {
      final ok = await authenticateUser(_auth, 'Die Gesundheitsdaten deines Kindes sind geschützt.');
      if (mounted && ok) setState(() => _locked = false);
    } on Object {
      // Ohne eingerichtete Biometrie/Gerätecode nicht dauerhaft aussperren.
      final supported = await _auth.isDeviceSupported().catchError((_) => false);
      if (mounted && !supported) setState(() => _locked = false);
    } finally {
      if (mounted) {
        setState(() {
          _authenticating = false;
          _waitForButton = _locked;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Wer die Sperre gerade in den Einstellungen einschaltet, hat sich eben
    // erst ausgewiesen – nicht sofort noch einmal fragen.
    ref.listen(appLockEnabledProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _locked = false;
      if (next.hasValue) unawaited(setHideInRecents(hide: next.requireValue));
    });
    final setting = ref.watch(appLockEnabledProvider);
    // Solange die Einstellung lädt, nichts zeigen – sonst blitzen beim Start die Daten auf.
    if (!setting.hasValue && !setting.hasError) {
      return _CoveredScope(
        covered: true,
        child: Stack(
          children: [
            ExcludeFocus(child: widget.child),
            const _Cover(),
          ],
        ),
      );
    }
    // Lässt sich die Einstellung nicht lesen, lieber sperren.
    final enabled = setting.hasError || (setting.value ?? false);
    final showLock = enabled && _locked;
    // Bildschirmfotos nur sperren, solange die Sperre davor liegt – entsperrt sind sie erlaubt.
    if (showLock != _captureBlocked) {
      _captureBlocked = showLock;
      unawaited(setBlockCapture(reason: 'lock', block: showLock));
    }
    if (showLock && !_authenticating && !_waitForButton) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
    final covered = enabled && (showLock || _obscured);
    // Sind die Scans abgebaut, auch ihre dekodierten Bilder aus dem Cache nehmen.
    if (covered) WidgetsBinding.instance.addPostFrameCallback((_) => PaintingBinding.instance.imageCache.clear());
    // Ohne App-Sperre wird nichts verdeckt – auch nicht im App-Umschalter.
    // Gesperrt: auch keine Tastatur-Fokussierung des Inhalts darunter.
    return _CoveredScope(
      covered: covered,
      child: Stack(
        children: [
          ExcludeFocus(excluding: showLock, child: widget.child),
          if (covered) _Cover(onUnlock: showLock ? _unlock : null),
        ],
      ),
    );
  }
}

class _CoveredScope extends InheritedWidget {
  const new({required this.covered, required super.child});

  final bool covered;

  @override
  bool updateShouldNotify(_CoveredScope oldWidget) => covered != oldWidget.covered;
}

/// Gesperrt: Schloss und „Entsperren“. Nur verdeckt (App-Umschalter): Logo ohne Schloss.
/// Blendet den Inhalt darunter auch für Screenreader aus (sonst ließe er sich vorlesen und bedienen).
class _Cover extends StatelessWidget {
  const new({this.onUnlock});

  final VoidCallback? onUnlock;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final locked = onUnlock != null;
    return Positioned.fill(
      child: BlockSemantics(
        child: Material(
          color: t.colorScheme.surface,
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (locked)
                  Icon(Icons.lock_rounded, size: 64, color: t.colorScheme.primary)
                else
                  Container(
                    width: 64,
                    height: 80,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Brand.heftYellow, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      'U',
                      style: t.textTheme.headlineMedium?.copyWith(color: Brand.accent, fontWeight: FontWeight.w900),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(Brand.appName, style: t.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(Brand.madeBy, style: t.textTheme.bodySmall),
                if (locked) ...[
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: onUnlock,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Entsperren'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
