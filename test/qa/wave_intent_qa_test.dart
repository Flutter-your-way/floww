import 'package:floww/core/nutrition/services/custom_food_service.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/wave/services/wave_chat_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_habit_service.dart';
import '../fakes/fake_nutrition_log_service.dart';

class _UnusedCustomFoods implements CustomFoodService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedSessions implements WorkoutSessionService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedPlans implements WorkoutPlanService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final service = WaveChatService(
    logService: FakeNutritionLogService(),
    habitService: FakeHabitService(),
    sessionService: _UnusedSessions(),
    customFoodService: _UnusedCustomFoods(),
    planService: _UnusedPlans(),
  );

  group('WAVE-03 pain and diet-plan intent', () {
    test('real pain phrases map to the right muscle group', () {
      expect(service.painAreaOf('my shoulder hurts'), MuscleGroup.shoulders);
      expect(service.painAreaOf('Lower back pain today'), MuscleGroup.back);
      expect(service.painAreaOf('knees feel sore'), MuscleGroup.quadriceps);
      expect(service.painAreaOf('tight hamstrings'), MuscleGroup.hamstrings);
      expect(
        service.painAreaOf('my left delt is tweaked'),
        MuscleGroup.shoulders,
      );
      expect(service.painAreaOf('sore pecs'), MuscleGroup.chest);
      expect(service.painAreaOf('ankle pain'), MuscleGroup.calves);
    });

    test('harmless phrases are not read as injuries', () {
      final falseMatches = [
        for (final text in const [
          'remind me later',
          'be more specific',
          'thanks for the feedback',
          'I want a chocolate shake',
          'that was a great relationship tip',
          'what is a template',
          'show me a chip recipe',
        ])
          if (service.painAreaOf(text) != null) text,
      ];
      expect(falseMatches, isEmpty);
    });

    test('diet plan requests are detected', () {
      expect(service.asksForDietPlan('make me a diet plan'), isTrue);
      expect(service.asksForDietPlan('show my Meal Plan'), isTrue);
      expect(service.asksForDietPlan('what should I eat'), isFalse);
    });
  });
}
