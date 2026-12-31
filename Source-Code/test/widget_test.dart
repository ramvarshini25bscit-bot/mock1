import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:checkora/app.dart';
import 'package:checkora/models/redness_assessment.dart';
import 'package:checkora/utils/validators.dart';
import 'package:checkora/widgets/checkora_widgets.dart';

void main() {
  testWidgets('CheckoraApp shell renders without crashing', (tester) async {
    await tester.pumpWidget(const CheckoraApp());
    expect(find.text('Checkora'), findsWidgets);
  });

  testWidgets('StatusBadge and ErrorBanner render expected text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: const [
              StatusBadge(label: 'HIGH', color: Colors.red),
              ErrorBanner(message: 'Network unavailable'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('HIGH'), findsOneWidget);
    expect(find.text('Network unavailable'), findsOneWidget);
  });

  group('Validators', () {
    test('validates email format', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('user@checkora.app'), isNull);
    });

    test('validates phone numbers', () {
      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone('+1 555 123 4567'), isNull);
    });

    test('validates password length', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);
    });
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
