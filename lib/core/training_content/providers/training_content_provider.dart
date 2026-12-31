import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/training_content/services/training_content_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';

class TrainingContentProvider {
  TrainingContentProvider(this._service, this._planService);

  final TrainingContentService _service;
  final WorkoutPlanService _planService;

  static const Duration _retryDelay = Duration(seconds: 30);

  StreamSubscription<String?>? _userWatch;
  StreamSubscription<Map<String, dynamic>>? _contentWatch;
  Timer? _retry;
  Future<void> _queue = Future.value();

  void start() {
    _userWatch ??= _service.watchUserId().listen((uid) {
      _retry?.cancel();
      _contentWatch?.cancel();
      _contentWatch = null;
      if (uid != null) _watch();
    }, onError: _onError);
  }

  void _watch() {
    _contentWatch = _service.watch().listen(
      (documents) => _queue = _queue.then((_) => _apply(documents)),
      onError: (Object error) {
        _onError(error);
        _retry?.cancel();
        _retry = Timer(_retryDelay, _watch);
      },
    );
  }

  Future<void> _apply(Map<String, dynamic> documents) async {
    try {
      TrainingContent.publish(TrainingContentService.parse(documents));
      await _service.cache(documents);
      if (await _planService.refreshForContent()) {
        TrainingContent.announcePlans();
      }
    } catch (error) {
      _onError(error);
    }
  }

  void _onError(Object error) =>
      debugPrint('training content update failed: $error');

  void dispose() {
    _retry?.cancel();
    _userWatch?.cancel();
    _contentWatch?.cancel();
  }
}
