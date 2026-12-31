import 'package:material_ui/material_ui.dart';

import '../models/redness_assessment.dart';
import '../services/assessment_storage.dart';
import '../theme/app_theme.dart';

enum TriageAnswer { yes, no, notSure }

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

  List<String> _detectMissingActions() {
    final actions = <String>[];
    for (final entry in _triageQuestions.entries) {
      if (entry.value == TriageAnswer.notSure) {
        actions.add('Verify: ${entry.key}');
      } else if (entry.value == TriageAnswer.yes) {
        actions.add('Immediate action required for: ${entry.key}');
      }
    }
    if (_selectedArea == 'Eye' &&
        !_selectedSymptoms.contains('Light sensitivity')) {
      actions.add('Check for light sensitivity or blurred vision');
    }
    if (_intensity >= 6 && _selectedSymptoms.isEmpty) {
      actions.add('Record any accompanying symptoms (fever, oozing, warmth)');
    }
    return actions;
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
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $action'),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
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
