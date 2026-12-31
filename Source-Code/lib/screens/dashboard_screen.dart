import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onStartAssessment,
    required this.onOpenGuide,
  });

  final VoidCallback onStartAssessment;
  final VoidCallback onOpenGuide;

  void _showEmergencyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.emergency,
          color: AppTheme.emergencyRed,
          size: 40,
        ),
        title: const Text('Emergency Redness Alert'),
        content: const Text(
          'If redness is accompanied by difficulty breathing, lip or throat swelling, sudden vision loss, or dizziness, call your local emergency number (e.g., 911 / 112) immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.emergencyRed,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              onOpenGuide();
            },
            child: const Text('View First-Aid'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkora'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Emergency Info',
            onPressed: () => _showEmergencyDialog(context),
            icon: const Icon(Icons.emergency_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppTheme.emergencyRed,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.health_and_safety,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Emergency Redness Triage',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Quickly evaluate skin, eye, or localized redness to determine whether you need emergency care, urgent clinic attention, or home monitoring.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.emergencyRed,
                          ),
                          onPressed: onStartAssessment,
                          icon: const Icon(Icons.fact_check_outlined),
                          label: const Text('Start Check'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => _showEmergencyDialog(context),
                        icon: const Icon(Icons.sos),
                        label: const Text('SOS'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Quick Triage Categories',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickCategoryCard(
                  icon: Icons.visibility_outlined,
                  title: 'Eye Redness',
                  subtitle: 'Pain, discharge, light sensitivity',
                  color: colors.primaryContainer,
                  onTap: onStartAssessment,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickCategoryCard(
                  icon: Icons.healing_outlined,
                  title: 'Skin & Rash',
                  subtitle: 'Hives, warmth, rapid spread',
                  color: colors.secondaryContainer,
                  onTap: onStartAssessment,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.errorContainer,
                child: Icon(Icons.warning_amber_rounded, color: colors.error),
              ),
              title: const Text('Red-Flag Symptoms'),
              subtitle: const Text(
                'Learn when redness indicates anaphylaxis, infection, or ocular emergency.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: onOpenGuide,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCategoryCard extends StatelessWidget {
  const _QuickCategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: color,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28),
              const SizedBox(height: 10),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
