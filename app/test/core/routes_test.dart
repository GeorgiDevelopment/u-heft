import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/routing/routes.dart';

void main() {
  test('Routen mit Parametern', () {
    expect(Routes.exam('U4'), '/exam/U4');
    expect(Routes.exam('U4', tab: 2), '/exam/U4?tab=2');
    expect(Routes.examEdit('U7a'), '/exam/U7a/edit');
    expect(Routes.scan(), '/scan');
    expect(Routes.scan(examId: 'U2'), '/scan?exam=U2');
    expect(Routes.scan(onboarding: true), '/scan?onboarding=1');
    expect(Routes.notes(), '/notes');
    expect(Routes.notes(examId: 'Z1'), '/notes?exam=Z1');
    expect(Routes.childEdit('abc'), '/child/abc/edit');
  });
}
