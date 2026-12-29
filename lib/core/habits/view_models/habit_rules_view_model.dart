import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/widgets/buttons/select_buttons/weekday_picker.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_reminder_setting.dart';
import 'package:floww/core/habits/models/habit_schedule.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';

class HabitRulesViewModel extends ChangeNotifier {
  HabitRulesViewModel({
    this._metric = HabitMetric.minutes,
    this._goalType = HabitGoalType.build,
    this._schedule = const HabitSchedule.daily(),
    this._source = HabitSource.manual,
    this._reminderMinutes = HabitReminderSetting.fallbackMinutes,
    int? quitDays,
    DateTime? startDate,
    DateTime? endDate,
  }) : _quitDays = quitDays ?? defaultQuitDays,
       _isQuit = quitDays != null,
       _initialStartDate = AppDateUtils.dateOnly(startDate ?? DateTime.now()),
       _startDate = AppDateUtils.dateOnly(startDate ?? DateTime.now()),
       _endDate = endDate == null ? null : AppDateUtils.dateOnly(endDate);

  static const int defaultQuitDays = 90;
  static const List<int> quitDayOptions = [30, 60, 90, 180, 365];

  static const List<int> _defaultWeekdays = [
    DateTime.monday,
    DateTime.wednesday,
    DateTime.friday,
  ];
  static const int _maxRangeDays = 5 * 365;
  static const String _noEndDateId = 'end_none';
  static const String _pickEndDateId = 'end_pick';
  static const int _minTimesPerWeek = 1;
  static const int _maxTimesPerWeek = 6;
  static const String _dailyId = 'daily';
  static const String _weekdaysId = 'weekdays';
  static const String _weeklyPrefix = 'weekly_';
  static const String _reminderOffId = 'reminder_off';
  static const String _reminderCustomId = 'reminder_custom';
  static const String _reminderPrefix = 'reminder_';
  static const int _morningMinutes = 8 * Duration.minutesPerHour;
  static const int _afternoonMinutes = 13 * Duration.minutesPerHour;
  static const int _eveningMinutes = 19 * Duration.minutesPerHour;
  static const List<int> _presetMinutes = [
    _morningMinutes,
    _afternoonMinutes,
    _eveningMinutes,
  ];

  HabitMetric _metric;
  HabitGoalType _goalType;
  HabitSchedule _schedule;
  HabitSource _source;
  int? _reminderMinutes;
  int _quitDays;
  bool _isQuit;
  final DateTime _initialStartDate;
  DateTime _startDate;
  DateTime? _endDate;

  DateTime get _today => AppDateUtils.dateOnly(DateTime.now());

  DateTime get startDate => _startDate;

  bool get isStartDateEdited =>
      !AppDateUtils.isSameDay(_startDate, _initialStartDate);

  DateTime? get endDate => _isQuit ? null : _endDate;

  String get startDateLabel => 'Start Date';

  String get endDateLabel => 'End Date';

  String get startDateSheetTitle => 'Start date';

  String get endDateSheetTitle => 'End date';

  String get endDateSheetSubtitle =>
      'The habit stops tracking and reminding you after this day';

  String get startDateValueLabel => _dateLabel(_startDate);

  String get endDateValueLabel {
    final end = _endDate;
    return end == null ? 'No End Date' : _dateLabel(end);
  }

  String _dateLabel(DateTime date) => AppDateUtils.isSameDay(date, _today)
      ? 'Today'
      : AppDateUtils.monthDayYear(date);

  bool get showsEndDate => !_isQuit;

  DateTime get startPickerFirstDate =>
      _initialStartDate.isBefore(_today) ? _initialStartDate : _today;

  DateTime get startPickerLastDate =>
      AppDateUtils.addDays(_today, _maxRangeDays);

  DateTime get endPickerFirstDate =>
      _startDate.isAfter(_today) ? _startDate : _today;

  DateTime get endPickerLastDate =>
      AppDateUtils.addDays(endPickerFirstDate, _maxRangeDays);

  DateTime get endPickerInitialDate {
    final end = _endDate;
    if (end == null || end.isBefore(endPickerFirstDate)) {
      return endPickerFirstDate;
    }
    return end.isAfter(endPickerLastDate) ? endPickerLastDate : end;
  }

  bool get hasDateRangeError {
    final end = endDate;
    return end != null && end.isBefore(_startDate);
  }

  String get dateRangeError => 'End date can\'t be before the start date';

  bool get isValidDateRange => !hasDateRangeError;

  String get endDateId => _endDate == null ? _noEndDateId : _pickEndDateId;

  List<HabitOptionItem> get endDateItems => [
    const HabitOptionItem(id: _noEndDateId, label: 'No End Date'),
    HabitOptionItem(
      id: _pickEndDateId,
      label: _endDate == null
          ? 'Pick a date'
          : 'Ends · ${AppDateUtils.monthDayYear(_endDate!)}',
    ),
  ];

  bool isPickEndDate(String id) => id == _pickEndDateId;

  void selectEndDateId(String id) {
    if (id == _noEndDateId) setEndDate(null);
  }

  void setStartDate(DateTime date) {
    final day = AppDateUtils.dateOnly(date);
    if (AppDateUtils.isSameDay(day, _startDate)) return;
    _startDate = day;
    notifyListeners();
  }

  void setEndDate(DateTime? date) {
    final day = date == null ? null : AppDateUtils.dateOnly(date);
    if (day == _endDate) return;
    _endDate = day;
    notifyListeners();
  }

  HabitMetric get metric => _isQuit ? HabitMetric.sessions : _metric;

  HabitGoalType get goalType => _isQuit ? HabitGoalType.limit : _goalType;

  HabitSchedule get schedule =>
      _isQuit ? const HabitSchedule.daily() : _schedule;

  bool get isQuit => _isQuit;

  int? get quitDays => _isQuit ? _quitDays : null;

  int get selectedQuitDays => _quitDays;

  String get quitDaysLabel => 'Quit for';

  String labelOfQuitDays(int days) => HabitLabels.days(days);

  String get quitDaysValueLabel => HabitLabels.days(_quitDays);

  String get quitDaysSheetSubtitle =>
      'How many days do you want to stay off this habit?';

  List<HabitOptionItem> get quitDayItems => [
    for (final days in quitDayOptions)
      HabitOptionItem(id: '$days', label: HabitLabels.days(days)),
  ];

  void selectQuitDaysId(String id) {
    final days = int.tryParse(id);
    if (days != null) selectQuitDays(days);
  }

  List<HabitGoalChoice> get goalChoices => HabitGoalChoice.values;

  HabitGoalChoice get goalChoice => _isQuit
      ? HabitGoalChoice.quit
      : (_goalType == HabitGoalType.limit
            ? HabitGoalChoice.limit
            : HabitGoalChoice.build);

  String labelOfGoalChoice(HabitGoalChoice choice) =>
      HabitLabels.goalChoice(choice);

  bool get showsTarget => !_isQuit;

  String get nameHint => _isQuit ? 'What are you quitting?' : 'Name your habit';

  String get descriptionHint => 'Add a note (optional)';

  String get targetHint =>
      _goalType == HabitGoalType.limit ? 'Daily limit' : 'Daily target';

  List<HabitMetric> get metrics => HabitMetric.values;

  String labelOfMetric(HabitMetric metric) => HabitLabels.unit(metric);

  bool get showsSchedule => !_isQuit;

  double resolveTarget(double? target) => _isQuit ? 0 : target ?? 0;

  HabitSource get source => _source;

  int? get reminderMinutes => _reminderMinutes;

  HabitReminderSetting get reminder =>
      HabitReminderSetting.of(_reminderMinutes);

  String get goalLabel => 'Goal';

  String get scheduleLabel => 'Schedule';

  String get scheduleSheetSubtitle => 'Choose the days this habit counts';

  String get sourceLabel => 'Auto-track';

  String get sourceSheetSubtitle => 'Fill your progress in automatically';

  List<HabitGoalType> get goalTypes => HabitGoalType.values;

  String labelOfGoal(HabitGoalType goalType) => HabitLabels.goal(goalType);

  String get scheduleValueLabel => HabitLabels.schedule(_schedule);

  String get scheduleId => switch (_schedule.type) {
    HabitScheduleType.daily => _dailyId,
    HabitScheduleType.weekdays => _weekdaysId,
    HabitScheduleType.weekly => '$_weeklyPrefix${_schedule.timesPerWeek}',
  };

  List<HabitOptionItem> get scheduleItems => [
    const HabitOptionItem(id: _dailyId, label: 'Every day'),
    const HabitOptionItem(id: _weekdaysId, label: 'Specific days'),
    for (var times = _minTimesPerWeek; times <= _maxTimesPerWeek; times++)
      HabitOptionItem(
        id: '$_weeklyPrefix$times',
        label: HabitLabels.timesPerWeek(times),
      ),
  ];

  bool get showsWeekdays =>
      !_isQuit && _schedule.type == HabitScheduleType.weekdays;

  List<WeekdayPickerItem> get weekdayItems => [
    for (final weekday in HabitSchedule.allWeekdays)
      WeekdayPickerItem(
        weekday: weekday,
        label: HabitLabels.weekdayInitial(weekday),
        isSelected: _schedule.weekdays.contains(weekday),
      ),
  ];

  List<HabitSource> get _sources => [
    for (final source in HabitSource.values)
      if (source.supports(_metric)) source,
  ];

  bool get showsSource =>
      !_isQuit && _goalType == HabitGoalType.build && _sources.length > 1;

  String get sourceValueLabel => HabitLabels.source(_source);

  List<HabitOptionItem> get sourceItems => [
    for (final source in _sources)
      HabitOptionItem(id: source.name, label: HabitLabels.source(source)),
  ];

  String get reminderLabel => 'Reminder';

  String get reminderSheetSubtitle =>
      'Pick when you want a nudge for this habit';

  String get reminderValueLabel {
    final minutes = _reminderMinutes;
    return minutes == null ? 'Off' : HabitLabels.timeOfDay(minutes);
  }

  String get reminderId {
    final minutes = _reminderMinutes;
    if (minutes == null) return _reminderOffId;
    if (_presetMinutes.contains(minutes)) return '$_reminderPrefix$minutes';
    return _reminderCustomId;
  }

  int get reminderPickerMinutes =>
      _reminderMinutes ?? HabitReminderSetting.fallbackMinutes;

  List<HabitOptionItem> get reminderItems => [
    const HabitOptionItem(id: _reminderOffId, label: 'Off'),
    HabitOptionItem(
      id: '$_reminderPrefix$_morningMinutes',
      label: 'Morning · ${HabitLabels.timeOfDay(_morningMinutes)}',
    ),
    HabitOptionItem(
      id: '$_reminderPrefix$_afternoonMinutes',
      label: 'Afternoon · ${HabitLabels.timeOfDay(_afternoonMinutes)}',
    ),
    HabitOptionItem(
      id: '$_reminderPrefix$_eveningMinutes',
      label: 'Evening · ${HabitLabels.timeOfDay(_eveningMinutes)}',
    ),
    HabitOptionItem(
      id: _reminderCustomId,
      label: reminderId == _reminderCustomId
          ? 'Custom · $reminderValueLabel'
          : 'Custom time',
    ),
  ];

  bool isCustomReminder(String id) => id == _reminderCustomId;

  void selectReminder(String id) {
    if (id == _reminderOffId) {
      setReminder(null);
    } else if (id.startsWith(_reminderPrefix) && id != _reminderCustomId) {
      final minutes = int.tryParse(id.substring(_reminderPrefix.length));
      if (minutes != null) setReminder(minutes);
    }
  }

  void setReminder(int? minutes) {
    if (minutes == _reminderMinutes) return;
    _reminderMinutes = minutes;
    notifyListeners();
  }

  bool isValidTarget(double? target) {
    if (_isQuit) return true;
    if (target == null) return false;
    return _goalType == HabitGoalType.limit ? target >= 0 : target > 0;
  }

  void selectMetric(HabitMetric metric) {
    if (metric == _metric) return;
    _metric = metric;
    if (!_source.supports(metric)) _source = HabitSource.manual;
    notifyListeners();
  }

  void selectGoal(HabitGoalType goalType) {
    if (goalType == _goalType && !_isQuit) return;
    _goalType = goalType;
    _isQuit = false;
    if (goalType == HabitGoalType.limit) _source = HabitSource.manual;
    notifyListeners();
  }

  void selectGoalChoice(HabitGoalChoice choice) {
    switch (choice) {
      case HabitGoalChoice.build:
        selectGoal(HabitGoalType.build);
      case HabitGoalChoice.limit:
        selectGoal(HabitGoalType.limit);
      case HabitGoalChoice.quit:
        if (_isQuit) return;
        _isQuit = true;
        _source = HabitSource.manual;
        notifyListeners();
    }
  }

  void selectQuitDays(int days) {
    if (days == _quitDays) return;
    _quitDays = days;
    notifyListeners();
  }

  void selectSchedule(String id) {
    if (id == scheduleId) return;
    if (id == _dailyId) {
      _schedule = const HabitSchedule.daily();
    } else if (id == _weekdaysId) {
      _schedule = const HabitSchedule.weekdays(_defaultWeekdays);
    } else if (id.startsWith(_weeklyPrefix)) {
      final times = int.tryParse(id.substring(_weeklyPrefix.length));
      if (times == null) return;
      _schedule = HabitSchedule.weekly(times);
    }
    notifyListeners();
  }

  void toggleWeekday(int weekday) {
    if (!showsWeekdays) return;
    final days = [..._schedule.weekdays];
    if (days.contains(weekday)) {
      if (days.length == 1) return;
      days.remove(weekday);
    } else {
      days.add(weekday);
    }
    days.sort();
    _schedule = days.length == DateTime.daysPerWeek
        ? const HabitSchedule.daily()
        : HabitSchedule.weekdays(days);
    notifyListeners();
  }

  void selectSource(String id) {
    final source = HabitSource.values
        .where((source) => source.name == id)
        .firstOrNull;
    if (source == null || source == _source || !source.supports(_metric)) {
      return;
    }
    _source = source;
    notifyListeners();
  }
}
