import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/sync/sync_crypto.dart';
import 'package:uheft/core/sync/transport/secure_channel.dart';

/// Ergebnis eines Abgleichs.
class SyncResult {
  const new({required this.received, required this.sent, required this.files});

  final int received;
  final int sent;
  final int files;
}

/// Die Apps haben verschiedene Datenbank-Versionen – beide aktualisieren.
class SchemaMismatchException implements Exception {
  const new();
}

/// Ein Abgleich zweier gekoppelter Handys über einen verschlüsselten Kanal:
///
/// 1. `hello`: Datenbank-Version, Kennung der eigenen Outbox und wie weit man die Outbox des anderen kennt.
/// 2. Erst sendet der Anrufer seine Änderungen, dann der andere (`changes` … `done`). Wer empfängt, sammelt alles und
///    führt es in einer Transaktion zusammen (`SyncApply`).
/// 3. Fehlende Scans fordert jede Seite an (`files_req`); sie kommen entschlüsselt im Kanal und werden mit dem
///    eigenen Schlüssel neu abgelegt.
///
/// Die Kennung der Outbox wechselt nach einer Wiederherstellung (gerätelokale Einstellung); dann schickt der andere
/// wieder alles, und doppelte Stände führt der Merge zusammen.
class SyncSession {
  new({required this.daos, required this.files});

  final Daos daos;
  final FileCrypto files;

  static const outboxIdKey = 'sync_outbox_id';
  static String receivedKey(String peerId) => 'sync_received_$peerId';
  static const _batchBytes = 256 * 1024;

  /// Dateinamen der Scans (wie in Sicherungen) – nie Pfade, die aus dem Ordner führen.
  static const _chunk = 256 * 1024;

  Future<SyncResult> run(SecureChannel channel, {required String peerId, required bool initiator}) async {
    final outboxId = await _outboxId();
    final (knownOutbox, knownSeq) = await _received(peerId);
    await channel.send({
      'type': 'hello',
      'schema': AppDatabase.currentSchemaVersion,
      'outboxId': outboxId,
      'ack': {'outboxId': knownOutbox, 'seq': knownSeq},
    });
    final hello = await channel.expect('hello');
    if (hello['schema'] != AppDatabase.currentSchemaVersion) {
      await channel.send({'type': 'error', 'message': 'schema'});
      throw const SchemaMismatchException();
    }
    final peerOutbox = hello['outboxId'] as String;
    final ack = hello['ack'] as Map<String, dynamic>;
    final from = ack['outboxId'] == outboxId ? ack['seq'] as int : 0;

    var sent = 0;
    var received = 0;
    if (initiator) {
      sent = await _sendChanges(channel, from: from, peerId: peerId);
      received = await _receiveChanges(channel, peerId: peerId, peerOutbox: peerOutbox);
    } else {
      received = await _receiveChanges(channel, peerId: peerId, peerOutbox: peerOutbox);
      sent = await _sendChanges(channel, from: from, peerId: peerId);
    }

    var fileCount = 0;
    if (initiator) {
      fileCount += await _requestFiles(channel);
      await _answerFiles(channel);
    } else {
      await _answerFiles(channel);
      fileCount += await _requestFiles(channel);
    }
    await channel.send({'type': 'bye'});
    await channel.expect('bye');
    return SyncResult(received: received, sent: sent, files: fileCount);
  }

  Future<String> _outboxId() async {
    final existing = await daos.settings.read(outboxIdKey);
    if (existing != null) return existing;
    final id = base64Url.encode(randomBytes(12));
    await daos.settings.write(outboxIdKey, id);
    return id;
  }

  Future<(String?, int)> _received(String peerId) async {
    final raw = await daos.settings.read(receivedKey(peerId));
    final i = raw?.lastIndexOf(':') ?? -1;
    if (raw == null || i < 0) return (null, 0);
    return (raw.substring(0, i), int.tryParse(raw.substring(i + 1)) ?? 0);
  }

  Future<int> _sendChanges(SecureChannel channel, {required int from, required String peerId}) async {
    final db = daos.db;
    final upTo = await daos.outbox.maxSeq();
    final entries =
        await (db.select(db.outbox)
              ..where((o) => o.seq.isBiggerThanValue(from) & o.seq.isSmallerOrEqualValue(upTo))
              ..orderBy([(o) => OrderingTerm.asc(o.seq)]))
            .get();
    var batch = <Map<String, dynamic>>[];
    var size = 0;
    var sent = 0;
    Future<void> flush() async {
      if (batch.isEmpty) return;
      await channel.send({'type': 'changes', 'changes': batch});
      batch = [];
      size = 0;
    }

    for (final entry in entries) {
      // Was vom anderen selbst stammt, hat er schon – außer er braucht alles neu (from == 0).
      if (from > 0 && entry.hlc.endsWith('-$peerId')) continue;
      final json = SyncChange.fromEntry(entry).toJson();
      final length = utf8.encode(jsonEncode(json)).length;
      if (size + length > _batchBytes) await flush();
      batch.add(json);
      size += length;
      sent++;
    }
    await flush();
    await channel.send({'type': 'done', 'upTo': upTo});
    return sent;
  }

  Future<int> _receiveChanges(SecureChannel channel, {required String peerId, required String peerOutbox}) async {
    final changes = <SyncChange>[];
    while (true) {
      final message = await channel.receive();
      switch (message['type']) {
        case 'changes':
          changes.addAll([
            for (final c in (message['changes'] as List<dynamic>).cast<Map<String, dynamic>>()) SyncChange.fromJson(c),
          ]);
        case 'done':
          final result = await daos.sync.apply(changes);
          for (final scan in result.scansToDelete) {
            await files.delete(scan);
          }
          await daos.settings.write(receivedKey(peerId), '$peerOutbox:${message['upTo']}');
          return result.applied;
        case 'error':
          throw SyncProtocolException(message['message'] as String? ?? 'Abbruch');
        default:
          throw SyncProtocolException('Unerwartet: ${message['type']}');
      }
    }
  }

  /// Fordert Scans an, deren Datensatz schon da ist, die Datei aber noch nicht.
  Future<int> _requestFiles(SecureChannel channel) async {
    final db = daos.db;
    final attachments = await db.select(db.attachments).get();
    final missing = {
      for (final a in attachments)
        if (FileCrypto.isValidName(a.fileName) && !files.contains(a.fileName)) a.fileName: a.sha256,
    };
    await channel.send({'type': 'files_req', 'names': missing.keys.toList()});
    var stored = 0;
    final parts = <String, BytesBuilder>{};
    while (true) {
      final message = await channel.receive();
      switch (message['type']) {
        case 'file':
          final name = message['name'] as String;
          if (!missing.containsKey(name)) throw const SyncProtocolException('Nicht angefragte Datei');
          (parts[name] ??= BytesBuilder(copy: false)).add(base64Decode(message['data'] as String));
          if (message['last'] == true) {
            final saved = await files.store(parts.remove(name)!.takeBytes(), name);
            if (saved.sha256 == missing[name]) {
              stored++;
            } else {
              // Passt nicht zum Datensatz – lieber kein Bild als ein falsches.
              await files.delete(name);
            }
          }
        case 'files_done':
          return stored;
        case 'error':
          throw SyncProtocolException(message['message'] as String? ?? 'Abbruch');
        default:
          throw SyncProtocolException('Unerwartet: ${message['type']}');
      }
    }
  }

  Future<void> _answerFiles(SecureChannel channel) async {
    final request = await channel.expect('files_req');
    final db = daos.db;
    final known = {for (final a in await db.select(db.attachments).get()) a.fileName};
    for (final name in (request['names'] as List<dynamic>).cast<String>()) {
      // Nur Scans eigener Anhänge, und nur wenn sie hier liegen.
      if (!FileCrypto.isValidName(name) || !known.contains(name) || !files.contains(name)) continue;
      final plain = await files.load(name);
      for (var i = 0; i < plain.length || i == 0; i += _chunk) {
        final end = (i + _chunk).clamp(0, plain.length);
        await channel.send({
          'type': 'file',
          'name': name,
          'data': base64Encode(plain.sublist(i, end)),
          'last': end >= plain.length,
        });
        if (plain.isEmpty) break;
      }
    }
    await channel.send({'type': 'files_done'});
  }
}
