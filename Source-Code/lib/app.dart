import 'package:material_ui/material_ui.dart';

import 'screens/assessment_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_background.dart';

class CheckoraApp extends StatefulWidget {
  const CheckoraApp({super.key});

  @override
  State<CheckoraApp> createState() => _CheckoraAppState();
}

class _CheckoraAppState extends State<CheckoraApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Color _seedColor = AppTheme.seed;
  final GlobalKey<HistoryScreenState> _historyKey =
      GlobalKey<HistoryScreenState>();
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _isAuthenticated = false;

  void _onAssessmentSaved() {
    _historyKey.currentState?.reload();
    setState(() => _selectedIndex = 2);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        onStartAssessment: () => setState(() => _selectedIndex = 1),
        onOpenGuide: () => setState(() => _selectedIndex = 3),
        onOpenProfile: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(
                themeMode: _themeMode,
                onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
                seedColor: _seedColor,
                onSeedColorChanged: (c) => setState(() => _seedColor = c),
                onLogout: () => setState(() => _isAuthenticated = false),
              ),
            ),
          );
        },
      ),
      AssessmentScreen(onSaved: _onAssessmentSaved),
      HistoryScreen(key: _historyKey),
      const GuideScreen(),
      const ContactsScreen(),
    ];

    return MaterialApp(
      title: 'Checkora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightFor(_seedColor),
      darkTheme: AppTheme.darkFor(_seedColor),
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _showSplash
            ? SplashScreen(
                onFinished: () => setState(() => _showSplash = false),
              )
            : !_isAuthenticated
                ? LoginScreen(
                    onAuthenticated: () =>
                        setState(() => _isAuthenticated = true),
                  )
                : Scaffold(
                body: AnimatedGradientBackground(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: IndexedStack(
                          key: ValueKey(_selectedIndex),
                          index: _selectedIndex,
                          children: destinations,
                        ),
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.fact_check_outlined),
                      selectedIcon: Icon(Icons.fact_check),
                      label: 'Check',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history),
                      label: 'History',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.medical_information_outlined),
                      selectedIcon: Icon(Icons.medical_information),
                      label: 'Guide',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.contact_phone_outlined),
                      selectedIcon: Icon(Icons.contact_phone),
                      label: 'Contacts',
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
