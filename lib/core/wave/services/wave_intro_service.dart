import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';

class WaveIntroService {
  WaveIntroService._();

  static const String _seenField = 'waveIntroSeen';

  static final Map<String, bool> _seen = {};

  static String? get _uid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (error) {
      debugPrint('Wave intro auth unavailable: $error');
      return null;
    }
  }

  static DocumentReference<Map<String, dynamic>> _user(String uid) =>
      FirebaseFirestore.instance.collection(AppCollection.users).doc(uid);

  static Future<bool> isSeen() async {
    final uid = _uid;
    if (uid == null) return true;
    final cached = _seen[uid];
    if (cached != null) return cached;
    try {
      final snapshot = await _user(uid).get();
      final seen = snapshot.data()?[_seenField] == true;
      _seen[uid] = seen;
      return seen;
    } catch (error) {
      debugPrint('Wave intro state unavailable: $error');
      return true;
    }
  }

  static Future<void> markSeen() async {
    final uid = _uid;
    if (uid == null || _seen[uid] == true) return;
    _seen[uid] = true;
    try {
      await _user(uid).update({_seenField: true});
    } catch (error) {
      debugPrint('Wave intro state not saved: $error');
    }
  }
}
