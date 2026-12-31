import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class TrainingContentService {
  TrainingContentService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _injectedAuth = auth,
      _injectedFirestore = firestore;

  static const String _cacheKey = 'training_content_cache';
  static const String _payloadField = 'payload';
  static const String _revisionField = 'rev';

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;

  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  Stream<String?> watchUserId() =>
      _auth.authStateChanges().map((user) => user?.uid).distinct();

  Stream<Map<String, dynamic>> watch() => _firestore
      .collection(AppCollection.trainingContent)
      .snapshots()
      .where(
        (snapshot) => !(snapshot.metadata.isFromCache && snapshot.docs.isEmpty),
      )
      .map(
        (snapshot) => {
          for (final doc in snapshot.docs)
            doc.id: {
              _revisionField: doc.data()[_revisionField],
              _payloadField: doc.data()[_payloadField],
            },
        },
      );

  static ContentOverrides parse(Map<String, dynamic> documents) {
    final payloads = <String, String>{};
    final revisions = <String, int>{};
    for (final entry in documents.entries) {
      final value = entry.value;
      if (value is! Map) continue;
      if (value[_payloadField] case final String payload) {
        payloads[entry.key] = payload;
      }
      if (value[_revisionField] case final num revision) {
        revisions[entry.key] = revision.toInt();
      }
    }
    return ContentOverrides.parse(payloads, revisions: revisions);
  }

  static void restore(SharedPreferences prefs) {
    final cached = prefs.getString(_cacheKey);
    if (cached == null) return;
    try {
      final documents = jsonDecode(cached);
      if (documents is Map<String, dynamic>) {
        TrainingContent.apply(parse(documents));
      }
    } on FormatException catch (error) {
      debugPrint('Skipped cached training content: $error');
    }
  }

  Future<void> cache(Map<String, dynamic> documents) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(documents));
  }
}
