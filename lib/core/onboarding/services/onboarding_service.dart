import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:floww/config/constants/app_api.dart';
import 'package:floww/config/entities/onboarding_details_entity.dart';
import 'package:floww/config/services/app_api_client.dart';
import 'package:floww/config/utils/text/wave_text.dart';
import 'package:floww/core/habits/services/habit_catalog_data.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/health/services/health_service.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/onboarding_analysis.dart';
import '../models/onboarding_wave_request.dart';
import 'onboarding_progress_store.dart';

class OnboardingException implements Exception {
  OnboardingException(this.message);

  final String message;

  @override
  String toString() => message;
}

class OnboardingService {
  OnboardingService({AppApiClient? apiClient})
    : _apiClient = apiClient ?? AppApiClient();

  final AppApiClient _apiClient;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  Map<String, dynamic> _detailsOf(Map<String, dynamic> answers) {
    final now = DateTime.now();
    return OnboardingDetailsEntity.fromAnswers(
      uid: _auth.currentUser!.uid,
      answers: answers,
      startedAt: now,
      completedAt: now,
      updatedAt: now,
    ).toJson();
  }

  Future<OnboardingAnalysis> analyzeOnboardingAnswers(
    Map<String, dynamic> answers,
  ) async {
    try {
      final data = await _apiClient.post(
        AppApi.analyzeOnboarding,
        body: {'details': _detailsOf(answers)},
        timeout: AppApi.aiResponseTimeout,
      );
      return OnboardingAnalysis.fromJson(data);
    } on AppApiException catch (e) {
      throw OnboardingException(e.message);
    } catch (e, stackTrace) {
      debugPrint('analyzeOnboardingAnswers failed: $e\n$stackTrace');
      throw OnboardingException(
        'WAVE could not analyze your profile. Please try again.',
      );
    }
  }

  Future<String?> waveReply(OnboardingWaveRequest request) async {
    try {
      final data = await _apiClient.post(
        AppApi.onboardingReply,
        body: request.toJson(),
        timeout: AppApi.onboardingReplyTimeout,
      );
      final reply = data['reply'];
      return reply is String && reply.trim().isNotEmpty
          ? WaveText.withoutDashes(reply).trim()
          : null;
    } catch (e) {
      debugPrint('waveReply failed: $e');
      return null;
    }
  }

  Future<void> submitOnboardingAnswers(Map<String, dynamic> answers) async {
    try {
      await _apiClient.post(
        AppApi.submitOnboarding,
        body: {'details': _detailsOf(answers)},
      );
      unawaited(MuscleMapService.useBiologicalSex(answers['biological_sex']));
    } catch (e, stackTrace) {
      debugPrint('submitOnboardingAnswers failed: $e\n$stackTrace');
      throw OnboardingException(
        'Could not save your answers. Please try again.',
      );
    }
  }

  Future<void> markWearablesStepDone(bool connected) async {
    try {
      await _apiClient.post(
        AppApi.completeOnboarding,
        body: {'wearablesConnected': connected},
      );
    } catch (e, stackTrace) {
      debugPrint('markWearablesStepDone failed: $e\n$stackTrace');
      throw OnboardingException('Something went wrong. Please try again.');
    }
    await _addStarterHabits();
  }

  Future<void> completeSubmitted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await markWearablesStepDone(
        prefs.getBool(HealthService.connectedKey) ?? false,
      );
      await OnboardingProgressStore().clear();
    } catch (e) {
      debugPrint('completeSubmitted failed: ${e.runtimeType}');
    }
  }

  Future<void> _addStarterHabits() async {
    try {
      final account = await ProfileService().loadAccount();
      await HabitService().addMissing(
        HabitCatalogData.starterSuggestions(
          waterLiters: account.waterTargetLiters,
          sleepHours: account.sleepTargetHours,
          steps: account.stepsTarget,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('starter habits failed: $e\n$stackTrace');
    }
  }
}
