import 'package:flutter/foundation.dart';
import 'package:floww/core/gym/models/gym_placement_record.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/services/gym_profile_builder.dart';
import 'package:floww/core/gym/services/gym_state_service.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';

class GymProfileService {
  GymProfileService({
    OnboardingAnswersService? answersService,
    GymStateService? stateService,
  }) : _answersService = answersService ?? OnboardingAnswersService(),
       _stateService = stateService ?? GymStateService();

  final OnboardingAnswersService _answersService;
  final GymStateService _stateService;

  static GymProfile merge(GymProfile profile, GymPlacementRecord record) =>
      profile.copyWith(
        level: record.level,
        failedScreens: record.failedScreens,
      );

  Future<GymPlacementRecord> loadRecord() => _stateService.load();

  Future<GymProfile> loadProfile() async {
    try {
      final results = await Future.wait<Object>([
        _answersService.loadAnswers(),
        _stateService.load(),
      ]);
      return merge(
        GymProfileBuilder.profileOf(results[0] as Map<String, dynamic>),
        results[1] as GymPlacementRecord,
      );
    } catch (error) {
      debugPrint('loadGymProfile failed: $error');
      return GymProfile.standard;
    }
  }
}
