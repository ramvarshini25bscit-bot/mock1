import 'package:flutter_test/flutter_test.dart';

import 'package:checkora/app.dart';
import 'package:checkora/models/redness_assessment.dart';

void main() {
  testWidgets('CheckoraApp shell renders navigation', (tester) async {
    await tester.pumpWidget(const CheckoraApp());
    expect(find.text('Checkora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Check'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });

  group('RednessAssessment.evaluate', () {
    test('returns emergency for airway or vision red-flag symptoms', () {
      final result = RednessAssessment.evaluate(
        area: 'Face / Neck',
        intensity: 5,
        painLevel: 2,
        symptoms: const ['Difficulty breathing'],
      );
      expect(result.level, TriageLevel.emergency);
    });

    test('returns urgent for high intensity or fever', () {
      final result = RednessAssessment.evaluate(
        area: 'Skin',
        intensity: 7,
        painLevel: 3,
        symptoms: const ['Fever or chills'],
      );
      expect(result.level, TriageLevel.urgent);
    });

    test('returns monitor for mild localized redness', () {
      final result = RednessAssessment.evaluate(
        area: 'Skin',
        intensity: 3,
        painLevel: 1,
        symptoms: const ['Itching or hives'],
      );
      expect(result.level, TriageLevel.monitor);
    });
  });
}
