import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

enum ChecklistStatus { pending, completed, notApplicable }

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  static const _prefsKey = 'checkora_preparedness_status_v1';

  static const Map<String, List<String>> _defaultItems = {
    'First Aid': [
      'Sterile gauze pads & adhesive bandages',
      'Antiseptic wipes & antibiotic ointment',
      'Saline eye wash & cool compress pack',
    ],
    'Food': [
      '3-day non-perishable canned/dry food',
      'Manual can opener & energy bars',
    ],
    'Water': [
      '3 liters per person per day (3-day supply)',
      'Water purification tablets or filter',
    ],
    'Medicine': [
      '7-day supply of prescription medications',
      'Antihistamines & pain relievers',
      'Epinephrine auto-injector (if prescribed)',
    ],
    'Safety': [
      'Flashlight, extra batteries & power bank',
      'Emergency whistle & N95 masks',
      'Copies of ID & emergency contact list',
    ],
  };

  final Map<String, ChecklistStatus> _statuses = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final status = ChecklistStatus.values.firstWhere(
          (e) => e.name == entry.value,
          orElse: () => ChecklistStatus.pending,
        );
        _statuses[entry.key] = status;
      }
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _setStatus(String item, ChecklistStatus status) async {
    setState(() {
      _statuses[item] = status;
    });
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _statuses.map((key, value) => MapEntry(key, value.name)),
    );
    await prefs.setString(_prefsKey, encoded);
  }

  ChecklistStatus _statusFor(String item) =>
      _statuses[item] ?? ChecklistStatus.pending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allItems = _defaultItems.values.expand((e) => e).toList();
    final completedCount = allItems
        .where((i) => _statusFor(i) == ChecklistStatus.completed)
        .length;
    final pendingCount =
        allItems.where((i) => _statusFor(i) == ChecklistStatus.pending).length;
    final naCount = allItems
        .where((i) => _statusFor(i) == ChecklistStatus.notApplicable)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('First-Aid & Checklist')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _GuideCard(
                  icon: Icons.emergency,
                  color: AppTheme.emergencyRed,
                  title: 'When to Call Emergency Services',
                  points: const [
                    'Redness with swelling of lips, tongue, or throat',
                    'Difficulty breathing, wheezing, or dizziness',
                    'Sudden eye redness with vision loss or severe pain',
                    'Rapidly spreading purple/red rash with high fever',
                  ],
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.healing_outlined,
                  color: AppTheme.monitorGreen,
                  title: 'First-Aid Safety Guide',
                  points: const [
                    'Apply a cool, damp compress for 10–15 minutes on mild skin redness',
                    'Rinse eyes gently with sterile saline; remove contact lenses',
                    'Do not scratch, pop blisters, or apply unverified ointments',
                  ],
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.directions_run_outlined,
                  color: AppTheme.urgentAmber,
                  title: 'Evacuation Safety Guide',
                  points: const [
                    'Grab your go-bag (ID, medications, water, flashlight)',
                    'Shut off gas/electricity if instructed by local authorities',
                    'Follow marked evacuation routes and avoid flooded roads',
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Emergency Preparedness Checklist',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text('Completed: $completedCount'),
                      backgroundColor:
                          AppTheme.monitorGreen.withValues(alpha: 0.14),
                    ),
                    Chip(
                      label: Text('Pending: $pendingCount'),
                      backgroundColor:
                          AppTheme.urgentAmber.withValues(alpha: 0.14),
                    ),
                    Chip(
                      label: Text('N/A: $naCount'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final entry in _defaultItems.entries) ...[
                  Card(
                    child: ExpansionTile(
                      initiallyExpanded: entry.key == 'First Aid',
                      title: Text(
                        entry.key,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${entry.value.where((i) => _statusFor(i) == ChecklistStatus.completed).length} of ${entry.value.length} completed',
                      ),
                      children: [
                        for (final item in entry.value)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    decoration:
                                        _statusFor(item) ==
                                                ChecklistStatus.completed
                                            ? TextDecoration.lineThrough
                                            : null,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SegmentedButton<ChecklistStatus>(
                                  segments: const [
                                    ButtonSegment(
                                      value: ChecklistStatus.completed,
                                      label: Text('Done'),
                                    ),
                                    ButtonSegment(
                                      value: ChecklistStatus.pending,
                                      label: Text('Pending'),
                                    ),
                                    ButtonSegment(
                                      value: ChecklistStatus.notApplicable,
                                      label: Text('N/A'),
                                    ),
                                  ],
                                  selected: {_statusFor(item)},
                                  onSelectionChanged: (selection) =>
                                      _setStatus(item, selection.first),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                Text(
                  'Disclaimer: Checkora provides triage guidance only and does not replace professional medical diagnosis.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.points,
  });

  final IconData icon;
  final Color color;
  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(child: Text(point)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
