import 'dart:async';

import 'package:bonsoir/bonsoir.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:uheft/core/sync/transport/local_network.dart';

/// Ein U-Heft im lokalen Netz.
@immutable
class NearbyDevice {
  const new({required this.deviceId, required this.hosts, required this.port});

  final String deviceId;
  final List<String> hosts;
  final int port;
}

/// Sichtbar machen und finden im lokalen Netz (Bonjour/NSD). In Tests ersetzbar.
abstract interface class PeerDiscovery {
  /// Macht dieses Gerät sichtbar und meldet gefundene andere U-Hefte.
  Stream<NearbyDevice> start({required String deviceId, required int port});

  Future<void> stop();
}

/// Bonjour (iOS) bzw. Android NSD über das Paket bonsoir – Teil des Betriebssystems, keine Google-Dienste. Im
/// TXT-Eintrag steht nur die zufällige Geräte-ID; der Dienstname ist bei jedem Start ein anderer.
class BonsoirPeerDiscovery implements PeerDiscovery {
  static const type = '_uheft._tcp';

  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  StreamController<NearbyDevice>? _found;
  StreamSubscription<BonsoirDiscoveryEvent>? _events;

  @override
  Stream<NearbyDevice> start({required String deviceId, required int port}) {
    unawaited(stop());
    final found = _found = StreamController<NearbyDevice>.broadcast();
    unawaited(() async {
      try {
        final broadcast = _broadcast = BonsoirBroadcast(
          service: BonsoirService(
            name: 'uheft-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
            type: type,
            port: port,
            attributes: {'id': deviceId},
          ),
        );
        await broadcast.initialize();
        await broadcast.start();
        final discovery = _discovery = BonsoirDiscovery(type: type);
        await discovery.initialize();
        _events = discovery.eventStream?.listen((event) {
          final service = event.service;
          if (service == null) return;
          switch (event) {
            case BonsoirDiscoveryServiceFoundEvent():
              unawaited(service.resolve(discovery.serviceResolver));
            case BonsoirDiscoveryServiceResolvedEvent() || BonsoirDiscoveryServiceUpdatedEvent():
              final id = service.attributes['id'];
              final hosts = [
                for (final h in service.hostAddresses)
                  if (isLocalHost(h)) h,
              ];
              if (id != null && id != deviceId && hosts.isNotEmpty && !found.isClosed) {
                found.add(NearbyDevice(deviceId: id, hosts: hosts, port: service.port));
              }
            default:
          }
        });
        await discovery.start();
      } on Object catch (e) {
        if (!found.isClosed) found.addError(e);
      }
    }());
    return found.stream;
  }

  @override
  Future<void> stop() async {
    await _events?.cancel();
    _events = null;
    await _discovery?.stop();
    _discovery = null;
    await _broadcast?.stop();
    _broadcast = null;
    await _found?.close();
    _found = null;
  }
}

/// In Tests mit einer Fake-Suche überschreiben.
final peerDiscoveryProvider = Provider<PeerDiscovery>((ref) => BonsoirPeerDiscovery());
