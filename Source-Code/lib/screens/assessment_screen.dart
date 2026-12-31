import 'package:material_ui/material_ui.dart';

import '../models/redness_assessment.dart';
import '../services/assessment_storage.dart';
import '../theme/app_theme.dart';

enum TriageAnswer { yes, no, notSure }

enum ActionPriority { high, medium, low }

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.onSaved,
  });

  final VoidCallback onSaved;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final _storage = AssessmentStorage();

  static const _areas = ['Skin', 'Eye', 'Face / Neck', 'Limb / Joint'];
  static const _allSymptoms = [
    'Difficulty breathing',
    'Throat or lip swelling',
    'Sudden vision loss',
    'Rapidly spreading rash',
    'Dizziness or fainting',
    'Fever or chills',
    'Pus or oozing',
    'Light sensitivity',
    'Warmth to touch',
    'Itching or hives',
  ];

  String _selectedArea = 'Skin';
  double _intensity = 4;
  double _painLevel = 2;
  final Set<String> _selectedSymptoms = {};
  final Map<String, TriageAnswer> _triageQuestions = {
    'Is the redness spreading rapidly?': TriageAnswer.no,
    'Any breathing or swallowing difficulty?': TriageAnswer.no,
    'Any sudden vision change or severe pain?': TriageAnswer.no,
  };
  final Set<String> _checkedFollowUps = {};
  bool _saving = false;

  List<String> _effectiveSymptoms() {
    final combined = Set<String>.from(_selectedSymptoms);
    if (_triageQuestions['Is the redness spreading rapidly?'] ==
        TriageAnswer.yes) {
      combined.add('Rapidly spreading rash');
    }
    if (_triageQuestions['Any breathing or swallowing difficulty?'] ==
        TriageAnswer.yes) {
      combined.add('Difficulty breathing');
    }
    if (_triageQuestions['Any sudden vision change or severe pain?'] ==
        TriageAnswer.yes) {
      combined.add('Sudden vision loss');
    }
    return combined.toList();
  }

  List<({String label, ActionPriority priority})> _detectMissingActions() {
    final actions = <({String label, ActionPriority priority})>[];
    for (final entry in _triageQuestions.entries) {
      if (entry.value == TriageAnswer.yes) {
        actions.add((
          label: 'Immediate action required for: ${entry.key}',
          priority: ActionPriority.high,
        ));
      } else if (entry.value == TriageAnswer.notSure) {
        actions.add((
          label: 'Verify: ${entry.key}',
          priority: ActionPriority.medium,
        ));
      }
    }
    if (_selectedArea == 'Eye' &&
        !_selectedSymptoms.contains('Light sensitivity')) {
      actions.add((
        label: 'Check for light sensitivity or blurred vision',
        priority: ActionPriority.medium,
      ));
    }
    if (_intensity >= 6 && _selectedSymptoms.isEmpty) {
      actions.add((
        label: 'Record any accompanying symptoms (fever, oozing, warmth)',
        priority: ActionPriority.low,
      ));
    }
    return actions;
  }

  List<String> _generateFollowUps(TriageLevel level) {
    final items = <String>[];
    switch (level) {
      case TriageLevel.emergency:
        items.addAll(const [
          'Call 911 / local emergency services immediately',
          'Keep airway clear and stay seated or lying down',
          'Have ID, medication list, and emergency contact ready',
        ]);
      case TriageLevel.urgent:
        items.addAll(const [
          'Book a same-day urgent care or clinician visit',
          'Outline redness border with a pen to track spread',
          'Monitor temperature and pain every 2 hours',
        ]);
      case TriageLevel.monitor:
        items.addAll(const [
          'Apply a cool, damp compress for 10–15 minutes',
          'Avoid fragranced products or scratching the area',
          'Re-check redness intensity in 4–6 hours',
        ]);
    }
    if (_selectedArea == 'Eye') {
      items.add('Remove contact lenses and rinse with sterile saline');
    }
    return items;
  }

  Future<void> _saveAssessment() async {
    setState(() => _saving = true);
    final symptoms = _effectiveSymptoms();
    final result = RednessAssessment.evaluate(
      area: _selectedArea,
      intensity: _intensity.round(),
      painLevel: _painLevel.round(),
      symptoms: symptoms,
    );

    final assessment = RednessAssessment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      area: _selectedArea,
      intensity: _intensity.round(),
      painLevel: _painLevel.round(),
      symptoms: symptoms,
      triageLevel: result.level,
      recommendation: result.recommendation,
      timestamp: DateTime.now(),
    );

    await _storage.save(assessment);
    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Assessment saved to Checkora History')),
    );
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final evaluation = RednessAssessment.evaluate(
      area: _selectedArea,
      intensity: _intensity.round(),
      painLevel: _painLevel.round(),
      symptoms: _effectiveSymptoms(),
    );
    final missingActions = _detectMissingActions();
    final followUps = _generateFollowUps(evaluation.level);

    final (badgeColor, badgeLabel, badgeIcon) = switch (evaluation.level) {
      TriageLevel.emergency => (
          AppTheme.emergencyRed,
          'EMERGENCY — Call 911 / ER',
          Icons.emergency,
        ),
      TriageLevel.urgent => (
          AppTheme.urgentAmber,
          'URGENT — Same-Day Care',
          Icons.medical_services_outlined,
        ),
      TriageLevel.monitor => (
          AppTheme.monitorGreen,
          'MONITOR — Home Care',
          Icons.check_circle_outline,
        ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Redness Check')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: badgeColor.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(badgeIcon, color: badgeColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          badgeLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: badgeColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    evaluation.recommendation,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Affected Area',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _areas.map((area) {
              return ChoiceChip(
                label: Text(area),
                selected: _selectedArea == area,
                onSelected: (_) => setState(() => _selectedArea = area),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Redness Intensity: ${_intensity.round()} / 10',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Slider(
            value: _intensity,
            min: 1,
            max: 10,
            divisions: 9,
            label: _intensity.round().toString(),
            onChanged: (v) => setState(() => _intensity = v),
          ),
          Text(
            'Pain / Discomfort: ${_painLevel.round()} / 10',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Slider(
            value: _painLevel,
            min: 0,
            max: 10,
            divisions: 10,
            label: _painLevel.round().toString(),
            onChanged: (v) => setState(() => _painLevel = v),
          ),
          const SizedBox(height: 16),
          Text(
            'Emergency Triage Questions',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in _triageQuestions.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  SegmentedButton<TriageAnswer>(
                    segments: const [
                      ButtonSegment(
                        value: TriageAnswer.yes,
                        label: Text('Yes'),
                      ),
                      ButtonSegment(
                        value: TriageAnswer.no,
                        label: Text('No'),
                      ),
                      ButtonSegment(
                        value: TriageAnswer.notSure,
                        label: Text('Not Sure'),
                      ),
                    ],
                    selected: {entry.value},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _triageQuestions[entry.key] = selection.first;
                      });
                    },
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Accompanying Symptoms',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allSymptoms.map((symptom) {
              final selected = _selectedSymptoms.contains(symptom);
              return FilterChip(
                label: Text(symptom),
                selected: selected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      _selectedSymptoms.add(symptom);
                    } else {
                      _selectedSymptoms.remove(symptom);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          if (missingActions.isNotEmpty) ...[
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.playlist_add_check_circle_outlined),
                        const SizedBox(width: 8),
                        Text(
                          'Detected Missing Actions (${missingActions.length})',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final action in missingActions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: switch (action.priority) {
                                  ActionPriority.high => AppTheme.emergencyRed,
                                  ActionPriority.medium => AppTheme.urgentAmber,
                                  ActionPriority.low => AppTheme.monitorGreen,
                                }
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                switch (action.priority) {
                                  ActionPriority.high => 'HIGH',
                                  ActionPriority.medium => 'MEDIUM',
                                  ActionPriority.low => 'LOW',
                                },
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: switch (action.priority) {
                                    ActionPriority.high =>
                                      AppTheme.emergencyRed,
                                    ActionPriority.medium =>
                                      AppTheme.urgentAmber,
                                    ActionPriority.low => AppTheme.monitorGreen,
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(action.label)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.checklist_rtl_outlined),
                      const SizedBox(width: 8),
                      Text(
                        'Personalized Follow-Up Checklist',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final item in followUps)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: _checkedFollowUps.contains(item),
                      onChanged: (checked) {
                        setState(() {
                          if (checked ?? false) {
                            _checkedFollowUps.add(item);
                          } else {
                            _checkedFollowUps.remove(item);
                          }
                        });
                      },
                      title: Text(
                        item,
                        style: TextStyle(
                          decoration: _checkedFollowUps.contains(item)
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _saveAssessment,
            icon: const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving...' : 'Save Assessment'),
          ),
        ],
      ),
    );
  }
}
