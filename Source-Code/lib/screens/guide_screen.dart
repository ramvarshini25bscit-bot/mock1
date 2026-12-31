import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final Map<String, List<({String label, bool checked})>> _checklists = {
    'First Aid': [
      (label: 'Sterile gauze pads & adhesive bandages', checked: true),
      (label: 'Antiseptic wipes & antibiotic ointment', checked: false),
      (label: 'Saline eye wash & cool compress pack', checked: false),
    ],
    'Food': [
      (label: '3-day non-perishable canned/dry food', checked: false),
      (label: 'Manual can opener & energy bars', checked: false),
    ],
    'Water': [
      (label: '3 liters per person per day (3-day supply)', checked: true),
      (label: 'Water purification tablets or filter', checked: false),
    ],
    'Medicine': [
      (label: '7-day supply of prescription medications', checked: false),
      (label: 'Antihistamines & pain relievers', checked: false),
      (label: 'Epinephrine auto-injector (if prescribed)', checked: false),
    ],
    'Safety': [
      (label: 'Flashlight, extra batteries & power bank', checked: true),
      (label: 'Emergency whistle & N95 masks', checked: false),
      (label: 'Copies of ID & emergency contact list', checked: false),
    ],
  };

  void _toggle(String category, int index) {
    final items = _checklists[category]!;
    final current = items[index];
    setState(() {
      items[index] = (label: current.label, checked: !current.checked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = _checklists.values.fold<int>(0, (sum, l) => sum + l.length);
    final done = _checklists.values
        .fold<int>(0, (sum, l) => sum + l.where((e) => e.checked).length);

    return Scaffold(
      appBar: AppBar(title: const Text('First-Aid & Checklist')),
      body: ListView(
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
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Emergency Preparedness Checklist',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$done / $total ready',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.monitorGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final entry in _checklists.entries) ...[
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
                  '${entry.value.where((e) => e.checked).length} of ${entry.value.length} packed',
                ),
                children: [
                  for (var i = 0; i < entry.value.length; i++)
                    CheckboxListTile(
                      value: entry.value[i].checked,
                      onChanged: (_) => _toggle(entry.key, i),
                      title: Text(
                        entry.value[i].label,
                        style: TextStyle(
                          decoration: entry.value[i].checked
                              ? TextDecoration.lineThrough
                              : null,
                        ),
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
