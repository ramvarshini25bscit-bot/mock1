import 'package:material_ui/material_ui.dart';

import '../models/redness_assessment.dart';
import '../services/assessment_storage.dart';
import '../services/local_database.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onStartAssessment,
    required this.onOpenGuide,
    this.onOpenProfile,
  });

  final VoidCallback onStartAssessment;
  final VoidCallback onOpenGuide;
  final VoidCallback? onOpenProfile;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _storage = AssessmentStorage();
  final _db = LocalDatabase();
  List<RednessAssessment> _recentAssessments = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final items = await _storage.loadAll();
    final taskProgress = await _db.loadTaskProgress();
    if (!mounted) return;
    setState(() {
      _recentAssessments = items.take(3).toList();
      for (var i = 0; i < _tasks.length; i++) {
        final saved = taskProgress[_tasks[i].title];
        if (saved != null) {
          _tasks[i] = (
            title: _tasks[i].title,
            subtitle: _tasks[i].subtitle,
            done: saved,
          );
        }
      }
    });
  }

  final List<({String title, String subtitle, bool done})> _tasks = [
    (
      title: 'Add Emergency Contact',
      subtitle: 'Keep a primary contact ready for SOS alerts',
      done: true,
    ),
    (
      title: 'Complete Redness Baseline',
      subtitle: 'Log your first skin/eye check in Checkora',
      done: false,
    ),
    (
      title: 'Review Anaphylaxis Red Flags',
      subtitle: 'Read the emergency first-aid guide',
      done: false,
    ),
    (
      title: 'Update Allergy Profile',
      subtitle: 'Note known triggers or medications',
      done: false,
    ),
  ];

  int get _completedCount => _tasks.where((t) => t.done).length;
  double get _readinessRatio =>
      _tasks.isEmpty ? 0 : _completedCount / _tasks.length;
  int get _readinessPercent => (_readinessRatio * 100).round();

  void _toggleTask(int index) {
    final current = _tasks[index];
    setState(() {
      _tasks[index] = (
        title: current.title,
        subtitle: current.subtitle,
        done: !current.done,
      );
    });
    _db.saveTaskProgress({
      for (final t in _tasks) t.title: t.done,
    });
  }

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
              widget.onOpenGuide();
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
    final pendingCount = _tasks.length - _completedCount;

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
          if (widget.onOpenProfile != null)
            IconButton(
              tooltip: 'Profile & Settings',
              onPressed: widget.onOpenProfile,
              icon: const Icon(Icons.account_circle_outlined),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Emergency SOS',
        backgroundColor: AppTheme.emergencyRed,
        foregroundColor: Colors.white,
        onPressed: () => _showEmergencyDialog(context),
        child: const Icon(Icons.emergency),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Welcome back',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your emergency redness readiness & pending tasks',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (pendingCount > 0) ...[
            Card(
              color: AppTheme.urgentAmber.withValues(alpha: 0.14),
              child: ListTile(
                leading: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppTheme.urgentAmber,
                ),
                title: Text(
                  '$pendingCount pending readiness action${pendingCount == 1 ? '' : 's'}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Complete your pending tasks below or schedule a reminder.',
                ),
                trailing: TextButton(
                  onPressed: widget.onOpenProfile,
                  child: const Text('Schedule'),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _readinessRatio,
                          strokeWidth: 7,
                          backgroundColor: colors.surfaceContainerHighest,
                          color: _readinessPercent >= 75
                              ? AppTheme.monitorGreen
                              : AppTheme.urgentAmber,
                        ),
                        Text(
                          '$_readinessPercent%',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Readiness Score',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_completedCount of ${_tasks.length} checks completed • $pendingCount pending',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: _readinessRatio,
                            minHeight: 7,
                            backgroundColor: colors.surfaceContainerHighest,
                            color: _readinessPercent >= 75
                                ? AppTheme.monitorGreen
                                : AppTheme.urgentAmber,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (pendingCount > 0) ...[
            Card(
              color: AppTheme.urgentAmber.withValues(alpha: 0.14),
              child: ListTile(
                leading: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppTheme.urgentAmber,
                ),
                title: Text(
                  '$pendingCount pending readiness action${pendingCount == 1 ? '' : 's'}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Complete your pending tasks below or schedule a reminder.',
                ),
                trailing: TextButton(
                  onPressed: widget.onOpenProfile,
                  child: const Text('Schedule'),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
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
                          onPressed: widget.onStartAssessment,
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
            'Pending Tasks ($pendingCount)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < _tasks.length; i++)
                  CheckboxListTile(
                    value: _tasks[i].done,
                    onChanged: (_) => _toggleTask(i),
                    title: Text(
                      _tasks[i].title,
                      style: TextStyle(
                        decoration: _tasks[i].done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(_tasks[i].subtitle),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Recent Assessment History',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (_recentAssessments.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.history_outlined),
                title: const Text('No assessments recorded yet'),
                subtitle: const Text('Tap Start Check to log your first check.'),
                onTap: widget.onStartAssessment,
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final item in _recentAssessments)
                    ListTile(
                      leading: Icon(
                        Icons.circle,
                        size: 14,
                        color: switch (item.triageLevel) {
                          TriageLevel.emergency => AppTheme.emergencyRed,
                          TriageLevel.urgent => AppTheme.urgentAmber,
                          TriageLevel.monitor => AppTheme.monitorGreen,
                        },
                      ),
                      title: Text('${item.area} • ${item.triageLevel.name.toUpperCase()}'),
                      subtitle: Text(
                        'Intensity ${item.intensity}/10 • Pain ${item.painLevel}/10',
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Emergency Categories',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _QuickCategoryCard(
                icon: Icons.local_fire_department_outlined,
                title: 'Fire',
                subtitle: 'Smoke, burns, exit routes',
                color: colors.errorContainer,
                onTap: widget.onStartAssessment,
              ),
              _QuickCategoryCard(
                icon: Icons.medical_services_outlined,
                title: 'Medical',
                subtitle: 'Redness, allergy, injury',
                color: colors.primaryContainer,
                onTap: widget.onStartAssessment,
              ),
              _QuickCategoryCard(
                icon: Icons.flood_outlined,
                title: 'Flood',
                subtitle: 'Water rise, power shutoff',
                color: colors.secondaryContainer,
                onTap: widget.onOpenGuide,
              ),
              _QuickCategoryCard(
                icon: Icons.landscape_outlined,
                title: 'Earthquake',
                subtitle: 'Drop, cover, hold on',
                color: colors.tertiaryContainer,
                onTap: widget.onOpenGuide,
              ),
              _QuickCategoryCard(
                icon: Icons.car_crash_outlined,
                title: 'Accident',
                subtitle: 'Trauma, bleeding, 911',
                color: colors.errorContainer,
                onTap: widget.onStartAssessment,
              ),
              _QuickCategoryCard(
                icon: Icons.directions_run_outlined,
                title: 'Evacuation',
                subtitle: 'Go-bag, shelter, routes',
                color: colors.primaryContainer,
                onTap: widget.onOpenGuide,
              ),
            ],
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
