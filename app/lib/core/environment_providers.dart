import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/security/file_crypto.dart';

/// Geöffnete Daten mit Pfaden und Schlüsseln (Sicherung, Wiederherstellung) – gesetzt von `AppRoot`.
final appEnvironmentProvider = Provider<AppEnvironment>((ref) => throw UnimplementedError('override in AppRoot'));

/// Verschlüsselte Ablage der Scans – gesetzt von `AppRoot`.
final fileCryptoProvider = Provider<FileCrypto>((ref) => throw UnimplementedError('override in AppRoot'));

/// Läuft, während die Datenbank geschlossen ist (z. B. Dateien austauschen),
/// und liefert den Hinweis für die neu gestartete Oberfläche.
typedef WhileClosed = Future<StartupNotice> Function(AppEnvironment closed);

/// Startet die Oberfläche mit frisch geöffneter Datenbank neu – gesetzt von `AppRoot`.
typedef AppRestart = Future<void> Function(WhileClosed whileClosed);

final appRestartProvider = Provider<AppRestart>((ref) => throw UnimplementedError('override in AppRoot'));

/// Einmaliger Hinweis nach einem Neustart (z. B. „Sicherung wiederhergestellt“).
final startupNoticeProvider = NotifierProvider<StartupNoticeController, StartupNotice>(StartupNoticeController.new);

class StartupNoticeController extends Notifier<StartupNotice> {
  new([this._initial = StartupNotice.none]);

  final StartupNotice _initial;

  @override
  StartupNotice build() => _initial;

  /// Nach dem Anzeigen aufrufen.
  void consume() => state = StartupNotice.none;
}
