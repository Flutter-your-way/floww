import 'package:flutter/foundation.dart';

import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/calisthenics/services/calisthenics_state_service.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';

class CalisthenicsCourseService {
  CalisthenicsCourseService({
    OnboardingAnswersService? answersService,
    CalisthenicsStateService? stateService,
  }) : _answersService = answersService ?? OnboardingAnswersService(),
       stateService = stateService ?? CalisthenicsStateService();

  final OnboardingAnswersService _answersService;
  final CalisthenicsStateService stateService;

  Future<CalisthenicsProfile> loadProfile() async {
    try {
      final answers = await _answersService.loadAnswers();
      final state = await stateService.load();
      return profileOf(answers).copyWith(state: state);
    } catch (error) {
      debugPrint('loadCalisthenicsProfile failed: $error');
      return CalisthenicsProfile.standard;
    }
  }

  static CalisthenicsProfile profileOf(Map<String, dynamic> answers) =>
      CalisthenicsProfileBuilder.profileOf(answers);
}
