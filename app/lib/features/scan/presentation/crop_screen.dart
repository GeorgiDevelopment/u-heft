import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/features/scan/data/platform_recognizer.dart';

/// Zuschnitt einer fotografierten Heftseite: vier Ecken ziehen, bei Bedarf
/// drehen. Liefert die Ecken (oben links, oben rechts, unten rechts, unten links
/// der fertigen Seite) in Bildpixeln oder `null` bei Abbruch.
class CropScreen extends StatefulWidget {
  const new({required this.image, super.key});

  final PreparedImage image;

  static Future<List<Offset>?> show(BuildContext context, PreparedImage image) =>
      Navigator.of(context)
          .push(MaterialPageRoute<List<Offset>>(fullscreenDialog: true, builder: (_) => CropScreen(image: image)));

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  late List<Offset> _corners = widget.image.corners ?? _fullImage();

  /// Viertelumdrehungen im Uhrzeigersinn.
  int _turns = 0;

  List<Offset> _fullImage() {
    final s = widget.image.size;
    final m = math.min(s.width, s.height) * 0.03;
    return [Offset(m, m), Offset(s.width - m, m), Offset(s.width - m, s.height - m), Offset(m, s.height - m)];
  }

  /// Ecken in der Reihenfolge der fertigen (ggf. gedrehten) Seite.
  List<Offset> get _result => [for (var i = 0; i < 4; i++) _corners[(i - _turns) % 4]];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(color: Colors.white),
        title: const Text('Seite zuschneiden'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Ziehe die Ecken auf die Ecken der Heftseite. Die gelbe Kante ist oben.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const pad = 24.0;
                  final size = widget.image.size;
                  final scale = math.min(
                    (constraints.maxWidth - 2 * pad) / size.width,
                    (constraints.maxHeight - 2 * pad) / size.height,
                  );
                  final origin = Offset(
                    (constraints.maxWidth - size.width * scale) / 2,
                    (constraints.maxHeight - size.height * scale) / 2,
                  );
                  Offset toScreen(Offset p) => origin + p * scale;
                  return Stack(
                    children: [
                      Positioned(
                        left: origin.dx,
                        top: origin.dy,
                        width: size.width * scale,
                        height: size.height * scale,
                        child: Image.file(File(widget.image.path), fit: BoxFit.fill),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _QuadPainter(
                            [for (final c in _corners) toScreen(c)],
                            topEdge: (4 - _turns) % 4,
                            accent: Brand.heftYellow,
                          ),
                        ),
                      ),
                      for (var i = 0; i < 4; i++)
                        Positioned(
                          left: toScreen(_corners[i]).dx - 24,
                          top: toScreen(_corners[i]).dy - 24,
                          width: 48,
                          height: 48,
                          child: Semantics(
                            label: 'Ecke ${i + 1} verschieben',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanUpdate: (d) => setState(() {
                                final p = _corners[i] + d.delta / scale;
                                _corners = [..._corners]
                                  ..[i] = Offset(p.dx.clamp(0, size.width), p.dy.clamp(0, size.height));
                              }),
                              child: Center(
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Brand.heftYellow.withValues(alpha: 0.35),
                                    border: Border.all(color: Colors.white, width: 3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Drehen',
                    color: Colors.white,
                    onPressed: () => setState(() => _turns = (_turns + 1) % 4),
                    icon: const Icon(Icons.rotate_right_rounded),
                  ),
                  IconButton(
                    tooltip: 'Ganzes Bild',
                    color: Colors.white,
                    onPressed: () => setState(() => _corners = _fullImage()),
                    icon: const Icon(Icons.fit_screen_rounded),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Brand.heftYellow, foregroundColor: Colors.black),
                    onPressed: () => Navigator.of(context).pop(_result),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Übernehmen'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuadPainter extends CustomPainter {
  new(this.points, {required this.topEdge, required this.accent});

  final List<Offset> points;

  /// Index der Ecke, an der die obere Kante der fertigen Seite beginnt.
  final int topEdge;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final quad = Path()..addPolygon(points, true);
    // Außerhalb abdunkeln, damit die Seite hervortritt.
    canvas
      ..drawPath(
        Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), quad),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      )
      ..drawPath(
        quad,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      )
      ..drawLine(
        points[topEdge],
        points[(topEdge + 1) % 4],
        Paint()
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = accent,
      );
  }

  @override
  bool shouldRepaint(_QuadPainter old) => old.points != points || old.topEdge != topEdge || old.accent != accent;
}
