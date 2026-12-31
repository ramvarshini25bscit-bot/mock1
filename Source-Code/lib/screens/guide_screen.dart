import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('First-Aid Guide')),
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
          const SizedBox(height: 12),
          _GuideCard(
            icon: Icons.visibility_outlined,
            color: AppTheme.urgentAmber,
            title: 'Eye Redness Care',
            points: const [
              'Do not rub the eye; remove contact lenses immediately',
              'Rinse gently with sterile saline or clean lukewarm water',
              'Seek same-day care for light sensitivity or discharge',
            ],
          ),
          const SizedBox(height: 12),
          _GuideCard(
            icon: Icons.healing_outlined,
            color: AppTheme.monitorGreen,
            title: 'Mild Skin Redness Care',
            points: const [
              'Apply a cool, damp cloth for 10–15 minutes',
              'Avoid fragranced lotions, harsh soaps, or scratching',
              'Outline the border with a pen to watch for spreading',
            ],
          ),
          const SizedBox(height: 16),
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
                    Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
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
