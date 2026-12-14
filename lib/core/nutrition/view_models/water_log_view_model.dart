import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/nutrient_input.dart';
import 'package:floww/core/nutrition/models/quick_log_scale.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';

class WaterLogViewModel extends ChangeNotifier {
  WaterLogViewModel(this._logService, this._date);

  static const FoodNutrient nutrient = FoodNutrient.water;
  static const int maxMl = 3000;

  final NutritionLogService _logService;
  final DateTime _date;
  final QuickLogScale scale = QuickLogScale.of(nutrient);
  double _value = 0;
  String _typedText = '';
  int _fieldEpoch = 0;
  bool _isSaving = false;
  String? _errorMessage;
  bool _disposed = false;

  String get title => 'Log Water';

  String get subtitle => 'Slide or type how much you drank';

  String get unit => nutrient.unit;

  String get typeHint => 'Or type it in ml (e.g. 330)';

  String get emptyMessage => 'Slide or type how much water to log.';

  String get tooMuchMessage => 'Log up to $maxMl ml at a time.';

  double get value => _value;

  List<double> get presets => scale.presets;

  String presetLabelOf(double preset) =>
      '${QuickLogScale.format(preset)} $unit';

  int get fieldEpoch => _fieldEpoch;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  void setValue(double value) {
    final hadTyped = _typedText.isNotEmpty;
    if (value == _value && !hadTyped) return;
    _value = value;
    _errorMessage = null;
    if (hadTyped) {
      _typedText = '';
      _fieldEpoch++;
    }
    notifyListeners();
  }

  void setTyped(String text) {
    _typedText = text.trim();
    final amount = int.tryParse(_typedText) ?? 0;
    _value = amount.clamp(0, maxMl).toDouble();
    _errorMessage = amount > maxMl ? tooMuchMessage : null;
    notifyListeners();
  }

  Future<bool> save() async {
    if (_isSaving) return false;
    if (_value <= 0) {
      _errorMessage = emptyMessage;
      notifyListeners();
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _logService.addWaterLog(
        _value,
        AppDateUtils.atTimeOf(_date, DateTime.now()),
      );
      return true;
    } on NutritionLogException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
