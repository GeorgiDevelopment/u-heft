import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/features/sync/application/sync_engine.dart';
import 'package:uheft/features/sync/data/peer_discovery.dart';
import 'package:uheft/features/sync/data/peers_repository.dart';

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  final engine = SyncEngine(
    daos: env.daos,
    files: env.files,
    keys: env.keys,
    peers: ref.watch(peersRepositoryProvider),
    discovery: ref.watch(peerDiscoveryProvider),
  );
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});

/// Laufender Zustand (sichtbare und gerade abgleichende Handys).
final syncStateProvider = StreamProvider<SyncEngineState>((ref) {
  final engine = ref.watch(syncEngineProvider);
  return Stream.multi((c) {
    c.add(engine.state);
    final sub = engine.states.listen(c.add);
    c.onCancel = sub.cancel;
  });
});

/// Gekoppelte Handys – neu geladen bei jeder Zustandsänderung (Kopplung, Abgleich, Entfernen).
final peersProvider = FutureProvider<List<Peer>>((ref) {
  ref.watch(syncStateProvider);
  return ref.watch(peersRepositoryProvider).all();
});

/// Auslöser aus dem App-Lebenszyklus.
class SyncTriggers {
  new(this._engine);

  final SyncEngine _engine;
  Timer? _debounce;

  /// App im Vordergrund: lauschen und suchen (nur mit gekoppelten Handys).
  Future<void> resume() async {
    try {
      await _engine.start();
    } on Object {
      // Kein Netz – beim nächsten Mal.
    }
  }

  /// App im Hintergrund: alles schließen.
  Future<void> pause() async {
    _debounce?.cancel();
    await _engine.stop();
  }

  /// Nach eigenen Änderungen: entprellt mit sichtbaren Handys bzw. gemerkten Adressen abgleichen.
  void changed() {
    if (!_engine.state.running) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () => unawaited(_engine.syncAll()));
  }
}

final syncTriggersProvider = Provider<SyncTriggers>((ref) => SyncTriggers(ref.watch(syncEngineProvider)));
