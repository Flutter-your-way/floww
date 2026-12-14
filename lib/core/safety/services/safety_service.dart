import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/core/safety/data/stop_signs.dart';
import 'package:floww/core/safety/models/safety_status.dart';

class SafetyException implements Exception {
  SafetyException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SafetyService {
  SafetyService();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>>? _doc() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _firestore
        .collection(AppCollection.users)
        .doc(uid)
        .collection(AppCollection.settings)
        .doc(AppCollection.safetyDoc);
  }

  Stream<SafetyStatus> watch() {
    final doc = _doc();
    if (doc == null) return Stream.value(SafetyStatus.empty);
    return doc.snapshots().map(
      (snapshot) => SafetyStatus.fromJson(snapshot.data()),
    );
  }

  Future<void> reportStopSign(String symptom) => _write({
    SafetyStatus.stopSignAtKey: DateTime.now().toIso8601String(),
    SafetyStatus.stopSignKey: symptom,
  }, 'Could not save this. Please stop training and seek help if needed.');

  Future<void> confirmDoctorClearance({required bool clearsHealthCheck}) {
    final now = DateTime.now().toIso8601String();
    return _write({
      SafetyStatus.stopSignClearedAtKey: now,
      if (clearsHealthCheck) SafetyStatus.healthClearedAtKey: now,
    }, 'Could not save your clearance. Please try again.');
  }

  Future<bool> callEmergency() async {
    try {
      return await launchUrl(
        Uri(scheme: 'tel', path: StopSigns.emergencyNumber),
      );
    } catch (e) {
      debugPrint('callEmergency failed: $e');
      return false;
    }
  }

  Future<void> _write(Map<String, dynamic> data, String failure) async {
    final doc = _doc();
    if (doc == null) throw SafetyException('Please sign in again.');
    try {
      await doc.set(data, SetOptions(merge: true));
    } catch (e, stackTrace) {
      debugPrint('SafetyService write failed: $e\n$stackTrace');
      throw SafetyException(failure);
    }
  }
}
