import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:floww/config/constants/app_api.dart';
import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/services/app_api_client.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/diet_plan.dart';

class DietPlanMenuService {
  DietPlanMenuService({AppApiClient? apiClient})
    : _apiClient = apiClient ?? AppApiClient();

  final AppApiClient _apiClient;

  Future<DietPlanMenu?> load({
    required String userId,
    required DateTime startDate,
    required int targetCalories,
  }) async {
    final startKey = AppDateUtils.dateKey(startDate);
    final stored = await _readStored(userId);
    if (stored != null && stored.startDate == startKey) return stored;

    final attemptKey = '$userId:$startKey';
    if (_failedAttempts.contains(attemptKey)) return null;
    try {
      final data = await _apiClient.post(
        AppApi.dietPlan,
        body: {'startDate': startKey, 'calories': targetCalories},
        timeout: AppApi.dietPlanResponseTimeout,
      );
      final menu = DietPlanMenu.fromJson(data);
      if (menu?.startDate == startKey) return menu;
    } catch (e) {
      debugPrint('load diet plan menu failed: $e');
    }
    _failedAttempts.add(attemptKey);
    return null;
  }

  static final Set<String> _failedAttempts = {};

  Future<DietPlanMenu?> _readStored(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(AppCollection.users)
          .doc(userId)
          .collection(AppCollection.settings)
          .doc(AppCollection.dietPlanDoc)
          .get();
      return DietPlanMenu.fromJson(snapshot.data());
    } catch (e) {
      debugPrint('read diet plan menu failed: $e');
      return null;
    }
  }
}
