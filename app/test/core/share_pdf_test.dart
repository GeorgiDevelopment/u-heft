import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/share/share_pdf.dart';

void main() {
  test('PDF-Dateiname ohne Pfad und Sonderzeichen', () {
    expect(safePdfName('U-Heft_Mia.pdf'), 'U-Heft_Mia.pdf');
    expect(safePdfName('Teilnahmekarte_Jürgen.pdf'), 'Teilnahmekarte_Jürgen.pdf');
    expect(safePdfName('U-Heft_../../a b.pdf'), 'U-Heft__a_b.pdf');
    expect(safePdfName('U-Heft_Anna/Lena.pdf'), 'U-Heft_Anna_Lena.pdf');
    expect(safePdfName('../.pdf'), 'U-Heft.pdf');
  });
}
