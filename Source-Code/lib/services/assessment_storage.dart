import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/redness_assessment.dart';

class AssessmentStorage {
  static const _storageKey = 'checkora_assessments_v1';

  Future<List<RednessAssessment>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = decoded
        .whereType<Map<String, dynamic>>()
        .map(RednessAssessment.fromJson)
        .toList();
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  Future<void> save(RednessAssessment assessment) async {
    final items = await loadAll();
    items.insert(0, assessment);
    await _persist(items);
  }

  Future<void> deleteById(String id) async {
    final items = await loadAll();
    items.removeWhere((e) => e.id == id);
    await _persist(items);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> _persist(List<RednessAssessment> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
