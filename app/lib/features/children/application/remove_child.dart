import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/security/file_crypto.dart';

/// Entfernt ein Kind endgültig: alle Einträge in einer Transaktion, danach die
/// Scan-Dateien. Bleibt eine Datei liegen (Abbruch), räumt der nächste Start sie
/// weg (`removeOrphanScans`).
class RemoveChild {
  new(this.daos, this.files);

  final Daos daos;
  final FileCrypto files;

  Future<void> call(String childId) async {
    final scans = await daos.children.remove(childId);
    for (final name in scans) {
      await files.delete(name);
    }
  }
}

final removeChildProvider = Provider((ref) => RemoveChild(ref.watch(daosProvider), ref.watch(fileCryptoProvider)));
