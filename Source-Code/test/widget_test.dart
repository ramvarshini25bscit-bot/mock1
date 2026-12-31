import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:checkora/app.dart';
import 'package:checkora/models/redness_assessment.dart';
import 'package:checkora/screens/assessment_screen.dart';
import 'package:checkora/screens/contacts_screen.dart';
import 'package:checkora/screens/dashboard_screen.dart';
import 'package:checkora/screens/guide_screen.dart';
import 'package:checkora/screens/history_screen.dart';
import 'package:checkora/screens/login_screen.dart';
import 'package:checkora/screens/profile_screen.dart';
import 'package:checkora/screens/register_screen.dart';
import 'package:checkora/services/assessment_storage.dart';
import 'package:checkora/services/local_database.dart';
import 'package:checkora/utils/validators.dart';
import 'package:checkora/widgets/checkora_widgets.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('CheckoraApp shell renders without crashing', (tester) async {
    await tester.pumpWidget(const CheckoraApp());
    expect(find.text('Checkora'), findsWidgets);
  });

  testWidgets('LoginScreen validates and navigates to RegisterScreen',
      (tester) async {
    var authenticated = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(onAuthenticated: () => authenticated = true),
      ),
    );

    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);

    await tester.tap(find.text("Don't have an account? Register"));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(authenticated, isFalse);
  });

  testWidgets('DashboardScreen renders readiness score, tasks, and categories',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DashboardScreen(
          onStartAssessment: () {},
          onOpenGuide: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Readiness Score'), findsOneWidget);
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Medical'), findsOneWidget);
    expect(find.text('Evacuation'), findsOneWidget);
  });

  testWidgets('AssessmentScreen, HistoryScreen, GuideScreen, ContactsScreen, ProfileScreen render',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AssessmentScreen(onSaved: () {})),
    );
    expect(find.text('Redness Check'), findsOneWidget);
    expect(find.text('Personalized Follow-Up Checklist'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Check History'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: GuideScreen()));
    await tester.pumpAndSettle();
    expect(find.text('First-Aid & Checklist'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ContactsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Contacts'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          onLogout: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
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

  group('Persistent Storage', () {
    test('AssessmentStorage saves, loads, and deletes assessments', () async {
      final storage = AssessmentStorage();
      final item = RednessAssessment(
        id: 'test-1',
        area: 'Skin',
        intensity: 5,
        painLevel: 2,
        symptoms: const ['Warmth to touch'],
        triageLevel: TriageLevel.monitor,
        recommendation: 'Monitor',
        timestamp: DateTime(2026, 12, 31),
      );
      await storage.save(item);
      final loaded = await storage.loadAll();
      expect(loaded.length, 1);
      expect(loaded.first.id, 'test-1');

      await storage.deleteById('test-1');
      expect(await storage.loadAll(), isEmpty);
    });

    test('LocalDatabase saves and loads profile and task progress', () async {
      final db = LocalDatabase();
      await db.saveProfile(
        const UserProfile(
          name: 'Alex',
          email: 'alex@checkora.app',
          phone: '1234567890',
        ),
      );
      final profile = await db.loadProfile();
      expect(profile?.name, 'Alex');

      await db.saveTaskProgress({'Add Emergency Contact': true});
      final tasks = await db.loadTaskProgress();
      expect(tasks['Add Emergency Contact'], isTrue);
    });
  });

  group('Validators', () {
    test('validates email, phone, and password', () {
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('user@checkora.app'), isNull);
      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone('+1 555 123 4567'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);
    });
  });
}
