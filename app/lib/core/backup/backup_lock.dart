import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Verhindert, dass Sichern und Wiederherstellen gleichzeitig laufen.
class BackupLock {
  Future<void> _tail = Future.value();

  bool _busy = false;
  bool get isBusy => _busy;

  Future<T> run<T>(Future<T> Function() action) {
    final result = _tail.then((_) async {
      _busy = true;
      try {
        return await action();
      } finally {
        _busy = false;
      }
    });
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

/// `AppRoot` setzt eine Sperre, die den Neustart beim Wiederherstellen überdauert.
final backupLockProvider = Provider<BackupLock>((ref) => BackupLock());
