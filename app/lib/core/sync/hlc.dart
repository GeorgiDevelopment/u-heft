/// Hybrid Logical Clock: monoton steigende, geräteübergreifend sortierbare
/// Zeitstempel für Last-Writer-Wins beim späteren Sync.
///
/// Format: `<ISO-Millis 13-stellig>-<Zähler 4-stellig hex>-<deviceId>` –
/// lexikographisch sortierbar.
class Hlc {
  new(this.deviceId, {int Function()? now}) : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final String deviceId;
  final int Function() _now;
  int _lastMillis = 0;
  int _counter = 0;

  String next() {
    final wall = _now();
    if (wall > _lastMillis) {
      _lastMillis = wall;
      _counter = 0;
    } else {
      _counter++;
    }
    return format(_lastMillis, _counter, deviceId);
  }

  /// Übernimmt einen fremden Zeitstempel (beim Empfangen von Änderungen).
  void receive(String remote) {
    final (millis, counter) = parse(remote);
    final wall = _now();
    final maxMillis = [wall, _lastMillis, millis].reduce((a, b) => a > b ? a : b);
    if (maxMillis == _lastMillis && maxMillis == millis) {
      _counter = (_counter > counter ? _counter : counter) + 1;
    } else if (maxMillis == _lastMillis) {
      _counter++;
    } else if (maxMillis == millis) {
      _counter = counter + 1;
    } else {
      _counter = 0;
    }
    _lastMillis = maxMillis;
  }

  static String format(int millis, int counter, String deviceId) =>
      '${millis.toString().padLeft(13, '0')}-${counter.toRadixString(16).padLeft(4, '0')}-$deviceId';

  static (int, int) parse(String hlc) {
    final parts = hlc.split('-');
    return (int.parse(parts[0]), int.parse(parts[1], radix: 16));
  }
}
