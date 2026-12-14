import 'package:meta/meta.dart';

/// Rechteck in Bildpixeln – reines Dart, damit die Scan-Domain ohne Flutter
/// (`dart:ui`) auskommt und überall testbar ist.
@immutable
class BoxRect {
  const new fromLTRB(this.left, this.top, this.right, this.bottom);

  const new fromLTWH(this.left, this.top, double width, double height) : right = left + width, bottom = top + height;

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;

  /// Mittelpunkt als (x, y).
  ({double dx, double dy}) get center => (dx: left + width / 2, dy: top + height / 2);

  bool contains(({double dx, double dy}) p) => p.dx >= left && p.dx < right && p.dy >= top && p.dy < bottom;

  BoxRect expandToInclude(BoxRect o) => BoxRect.fromLTRB(
    left < o.left ? left : o.left,
    top < o.top ? top : o.top,
    right > o.right ? right : o.right,
    bottom > o.bottom ? bottom : o.bottom,
  );

  @override
  bool operator ==(Object other) =>
      other is BoxRect && other.left == left && other.top == top && other.right == right && other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'BoxRect($left, $top, $right, $bottom)';
}
