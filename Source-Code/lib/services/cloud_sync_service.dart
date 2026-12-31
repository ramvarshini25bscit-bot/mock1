import '../models/redness_assessment.dart';
import 'local_database.dart';

/// Optional Firebase Authentication & Cloud Firestore synchronization adapter.
///
/// Operates in local-first mode by default; set [isConfigured] to `true` once
/// `firebase_core`, `firebase_auth`, and `cloud_firestore` are initialized.
class CloudSyncService {
  CloudSyncService({this.isConfigured = false});

  final bool isConfigured;

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) return true;
    // Hook for FirebaseAuth.instance.signInWithEmailAndPassword(...)
    return true;
  }

  Future<bool> registerWithEmail({
    required UserProfile profile,
    required String password,
  }) async {
    if (!isConfigured) return true;
    // Hook for FirebaseAuth.instance.createUserWithEmailAndPassword(...)
    // followed by FirebaseFirestore.instance.collection('users').doc(uid).set(profile.toJson())
    return true;
  }

  Future<void> syncAssessmentToFirestore(RednessAssessment assessment) async {
    if (!isConfigured) return;
    // Hook for FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(uid)
    //     .collection('assessments')
    //     .doc(assessment.id)
    //     .set(assessment.toJson());
  }

  Future<void> syncProfileToFirestore(UserProfile profile) async {
    if (!isConfigured) return;
    // Hook for FirebaseFirestore.instance.collection('users').doc(uid).set(profile.toJson());
  }
}
