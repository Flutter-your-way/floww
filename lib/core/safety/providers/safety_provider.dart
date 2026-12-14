import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/streams/combine_latest.dart';
import 'package:floww/config/utils/streams/switch_map.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';
import 'package:floww/core/onboarding/services/onboarding_catch_up.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/settings/models/onboarding_answers_data.dart';
import 'package:floww/core/safety/models/safety_status.dart';
import 'package:floww/core/safety/services/safety_service.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';

class SafetyProvider extends ChangeNotifier {
  SafetyProvider({
    SafetyService? service,
    OnboardingAnswersService? answersService,
  }) : _service = service ?? SafetyService(),
       _answersService = answersService ?? OnboardingAnswersService();

  final SafetyService _service;
  final OnboardingAnswersService _answersService;

  StreamSubscription<List<Object?>>? _watch;
  bool _disposed = false;
  bool _busy = false;
  bool _hasProfile = false;
  Map<String, dynamic> _answers = const {};
  HealthScreening _screening = HealthScreening.empty;
  SafetyStatus _status = SafetyStatus.empty;

  HealthScreening get screening => _screening;
  SafetyStatus get status => _status;
  bool get isBusy => _busy;
  bool get hasProfile => _hasProfile;

  bool get hasOpenStopSign => _status.hasOpenStopSign;

  bool get needsClearance =>
      _screening.needsClearance && !_status.isHealthCleared;

  bool get isLocked => hasOpenStopSign || needsClearance;

  bool get needsHealthCheck => _hasProfile && !_screening.isComplete;

  List<OnboardingQuestion> get missingAnswers =>
      OnboardingCatchUp.missingOf(_answers);

  bool get needsAnswersCatchUp =>
      _hasProfile && !needsHealthCheck && missingAnswers.isNotEmpty;

  OnboardingAnswerEditArgs? get answersCatchUpArgs {
    final missing = missingAnswers;
    if (missing.isEmpty) return null;
    return OnboardingAnswerEditArgs(
      questionId: missing.first.id,
      answers: Map.of(_answers),
    );
  }

  String get lockTitle =>
      hasOpenStopSign ? 'Training paused' : 'Doctor clearance needed';

  String get lockMessage => hasOpenStopSign
      ? 'You reported ${_status.stopSign?.toLowerCase() ?? 'a warning sign'} '
            'during a session. Please get checked by a doctor before you '
            'train again.'
      : 'Your health check shows you should see a doctor before hard '
            'training. Until then you can walk and do gentle mobility.';

  List<String> get lockReasons =>
      hasOpenStopSign ? const [] : _screening.clearanceReasons;

  OnboardingAnswerEditArgs get catchUpArgs => OnboardingAnswerEditArgs(
    questionId: OnboardingData.healthCheckGroupId,
    answers: {
      for (final entry in _answers.entries)
        if (_screening.isComplete ||
            entry.key != HealthScreening.calisthenicsRisksId)
          entry.key: entry.value,
    },
  );

  void start() {
    _watch?.cancel();
    _watch = FirebaseAuth.instance
        .authStateChanges()
        .switchMap(_sourcesFor)
        .listen(
          _apply,
          onError: (Object error) =>
              debugPrint('SafetyProvider watch failed: $error'),
        );
  }

  Stream<List<Object?>> _sourcesFor(User? user) {
    if (user == null) {
      return Stream.value(const [<String, dynamic>{}, SafetyStatus.empty]);
    }
    return combineLatest([_answersService.watchAnswers(), _service.watch()]);
  }

  @visibleForTesting
  void debugApply(Map<String, dynamic> answers, SafetyStatus status) =>
      _apply([answers, status]);

  void _apply(List<Object?> values) {
    final answers = values.first as Map<String, dynamic>? ?? const {};
    _hasProfile = answers.isNotEmpty;
    _answers = Map.unmodifiable(answers);
    _screening = HealthScreening.fromAnswers(answers);
    _status = values.last as SafetyStatus? ?? SafetyStatus.empty;
    _notify();
  }

  Future<void> reportStopSign(String symptom) =>
      _run(() => _service.reportStopSign(symptom));

  Future<bool> callEmergency() => _service.callEmergency();

  Future<void> confirmDoctorClearance() => _run(
    () => _service.confirmDoctorClearance(
      clearsHealthCheck: _screening.needsClearance,
    ),
  );

  Future<void> _run(Future<void> Function() action) async {
    _busy = true;
    _notify();
    try {
      await action();
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _watch?.cancel();
    super.dispose();
  }
}
