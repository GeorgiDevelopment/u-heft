import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// Zeigt [data] als QR-Code – immer dunkel auf hell (auch im dunklen Design), mit Ruhezone, damit jede
/// Kamera ihn liest.
class QrView extends StatelessWidget {
  const new(this.data, {super.key, this.size = 240});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'QR-Code',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(size / 14),
          child: CustomPaint(
            painter: _QrPainter(QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M))),
          ),
        ),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  new(this.qr);

  final QrImage qr;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / qr.moduleCount;
    final paint = Paint()..color = Colors.black;
    for (var y = 0; y < qr.moduleCount; y++) {
      for (var x = 0; x < qr.moduleCount; x++) {
        if (qr.isDark(y, x)) {
          // Leicht überlappend, sonst entstehen beim Skalieren feine Linien.
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
}
