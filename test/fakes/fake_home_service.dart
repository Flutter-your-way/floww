import 'dart:async';

import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/home/services/home_service.dart';

class FakeHomeService implements HomeService {
  FakeHomeService([this._records = HomeRecords.empty]);

  final List<List<Habit>> savedHabitDays = [];
  final List<FlowCheckIn> savedCheckIns = [];

  @override
  Future<void> saveCheckIn(DateTime date, FlowCheckIn checkIn) async {
    savedCheckIns.add(checkIn);
  }

  HomeRecords _records;
  final StreamController<HomeRecords> _controller =
      StreamController<HomeRecords>.broadcast();

  @override
  Stream<HomeRecords> watchRecords(DateTime date) async* {
    yield _records;
    yield* _controller.stream;
  }

  @override
  Future<void> saveHabitDay(
    DateTime date,
    List<Habit> habits, {
    required Set<String> changedIds,
  }) async {
    savedHabitDays.add(habits);
  }

  void emit(HomeRecords records) {
    _records = records;
    _controller.add(records);
  }

  void dispose() => _controller.close();
}
