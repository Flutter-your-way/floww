import 'package:floww/config/constants/app_api.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/services/app_api_client.dart';
import 'package:floww/core/workout/models/workout_plan_proposal.dart';
import 'package:floww/core/workout/models/workout_plan_request.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';

class WorkoutPlanGeneratorService {
  WorkoutPlanGeneratorService({AppApiClient? apiClient})
    : _apiClient = apiClient ?? AppApiClient();

  static const String _failure =
      'WAVE could not build your plan. Please try again.';

  final AppApiClient _apiClient;

  Future<WorkoutProgramEntity> generate() async =>
      (await _request(const {})).program;

  Future<WorkoutPlanProposal> preview(WorkoutPlanRequest request) =>
      _request({'preview': true, 'request': request.toJson()});

  Future<WorkoutPlanProposal> _request(Map<String, dynamic> body) async {
    try {
      final data = await _apiClient.post(
        AppApi.generateWorkoutPlan,
        body: body,
        timeout: AppApi.aiResponseTimeout,
      );
      if (data['program'] is! Map) throw WorkoutException(_failure);
      return WorkoutPlanProposal.fromJson(data);
    } on AppApiException catch (error) {
      throw WorkoutException(error.message);
    }
  }
}
