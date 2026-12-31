enum TriageLevel {
  emergency,
  urgent,
  monitor,
}

class RednessAssessment {
  const RednessAssessment({
    required this.id,
    required this.area,
    required this.intensity,
    required this.painLevel,
    required this.symptoms,
    required this.triageLevel,
    required this.recommendation,
    required this.timestamp,
  });

  final String id;
  final String area;
  final int intensity; // 1-10
  final int painLevel; // 0-10
  final List<String> symptoms;
  final TriageLevel triageLevel;
  final String recommendation;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'area': area,
        'intensity': intensity,
        'painLevel': painLevel,
        'symptoms': symptoms,
        'triageLevel': triageLevel.name,
        'recommendation': recommendation,
        'timestamp': timestamp.toIso8601String(),
      };

  factory RednessAssessment.fromJson(Map<String, dynamic> json) {
    final levelName = json['triageLevel'] as String? ?? 'monitor';
    final level = TriageLevel.values.firstWhere(
      (e) => e.name == levelName,
      orElse: () => TriageLevel.monitor,
    );

    return RednessAssessment(
      id: json['id'] as String? ?? '',
      area: json['area'] as String? ?? 'Skin',
      intensity: (json['intensity'] as num?)?.toInt() ?? 1,
      painLevel: (json['painLevel'] as num?)?.toInt() ?? 0,
      symptoms: (json['symptoms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      triageLevel: level,
      recommendation: json['recommendation'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static ({TriageLevel level, String recommendation}) evaluate({
    required String area,
    required int intensity,
    required int painLevel,
    required List<String> symptoms,
  }) {
    const emergencyFlags = {
      'Difficulty breathing',
      'Throat or lip swelling',
      'Sudden vision loss',
      'Rapidly spreading rash',
      'Dizziness or fainting',
    };

    final hasEmergencyFlag = symptoms.any(emergencyFlags.contains);
    if (hasEmergencyFlag || (intensity >= 9 && painLevel >= 8)) {
      return (
        level: TriageLevel.emergency,
        recommendation:
            'Seek emergency medical care immediately (call 911 / local emergency number). Redness paired with airway, vision, or systemic symptoms requires urgent evaluation.',
      );
    }

    if (intensity >= 6 ||
        painLevel >= 5 ||
        symptoms.contains('Fever or chills') ||
        symptoms.contains('Pus or oozing') ||
        (area == 'Eye' && symptoms.contains('Light sensitivity'))) {
      return (
        level: TriageLevel.urgent,
        recommendation:
            'Schedule an urgent care or same-day clinician visit. Monitor for spreading borders, increasing pain, or fever.',
      );
    }

    return (
      level: TriageLevel.monitor,
      recommendation:
          'Mild localized redness. Apply a cool compress, avoid known irritants, and re-check in 4–6 hours.',
    );
  }
}
