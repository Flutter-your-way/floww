import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/nutrition/models/custom_food.dart';
import 'package:floww/core/nutrition/models/custom_food_field.dart';
import 'package:floww/core/nutrition/models/food_photo_source.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/providers/food_photo_provider.dart';
import 'package:floww/core/nutrition/services/custom_food_service.dart';
import 'package:floww/core/nutrition/services/food_entry_service.dart';
import 'package:floww/core/nutrition/services/food_image_service.dart';
import 'package:floww/core/nutrition/services/food_scan_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';

class CreateFoodViewModel extends ChangeNotifier {
  CreateFoodViewModel(
    this._date,
    this.meal,
    this._photos, {
    CustomFoodService? foodService,
    NutritionLogService? logService,
    FoodScanService? aiService,
  }) : _foodService = foodService ?? CustomFoodService(),
       _entries = FoodEntryService(logService ?? NutritionLogService()),
       _aiService = aiService ?? FoodScanService();

  static const String invalidMessage =
      'Add a name and the calories per serving.';
  static const String filledMessage =
      'Filled in by WAVE. Change anything that looks off.';
  static const String _fillFailedMessage =
      'WAVE could not fill this in. Please try again.';
  static const int _minNameLength = 2;
  static const int _maxRequestLength = 300;
  static const double _wholeNumberFrom = 100;

  final DateTime _date;
  final MealType meal;
  final FoodPhotoProvider _photos;
  final CustomFoodService _foodService;
  final FoodEntryService _entries;
  final FoodScanService _aiService;

  final Map<CustomFoodField, String> _texts = {};
  final Set<CustomFoodField> _typed = {};
  Uint8List? _photo;
  FoodPhotoSource _photoSource = FoodPhotoSource.library;
  int _fillRevision = 0;
  bool _isFilling = false;
  bool _isSaving = false;
  bool _isQuotaReached = false;
  String? _errorMessage;
  bool _disposed = false;

  Uint8List? get photo => _photo;

  int get fillRevision => _fillRevision;

  bool get isFilling => _isFilling;

  bool get isSaving => _isSaving;

  bool get isBusy => _isFilling || _isSaving;

  bool get isQuotaReached => _isQuotaReached;

  bool get isFilled => _fillRevision > 0;

  String? get errorMessage => _errorMessage;

  bool get canFill =>
      !isBusy && textOf(CustomFoodField.name).trim().length >= _minNameLength;

  String textOf(CustomFoodField field) => _texts[field] ?? '';

  void update(CustomFoodField field, String text) {
    final couldFill = canFill;
    _texts[field] = text;
    if (text.trim().isEmpty) {
      _typed.remove(field);
    } else {
      _typed.add(field);
    }
    if (canFill != couldFill) notifyListeners();
  }

  Future<void> pickPhoto(FoodPhotoSource source) async {
    try {
      final bytes = await _photos.pick(source);
      if (bytes == null) return;
      _photo = bytes;
      _photoSource = source;
    } on FoodImageException catch (e) {
      _errorMessage = e.message;
    }
    notifyListeners();
  }

  Future<bool> fill() async {
    if (!canFill) return false;
    _isFilling = true;
    _isQuotaReached = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final food = await _aiService.describeFood(_request);
      _applyEstimate(CustomFoodDraft.fromFood(food));
      _fillRevision++;
      return true;
    } on FoodScanException catch (e) {
      _isQuotaReached = e.code == FoodScanErrorCode.quotaExceeded;
      _errorMessage = e.message;
    } catch (e, stackTrace) {
      debugPrint('fill food with AI failed: $e\n$stackTrace');
      _errorMessage = _fillFailedMessage;
    } finally {
      _isFilling = false;
      notifyListeners();
    }
    return false;
  }

  String get _request {
    final parts = [
      textOf(CustomFoodField.name).trim(),
      if (_typed.contains(CustomFoodField.serving))
        textOf(CustomFoodField.serving).trim(),
      if (_typed.contains(CustomFoodField.weight))
        '${textOf(CustomFoodField.weight).trim()} g',
    ].join(', ');
    return parts.length <= _maxRequestLength
        ? parts
        : parts.substring(0, _maxRequestLength);
  }

  void _applyEstimate(CustomFoodDraft estimate) {
    final values = {
      CustomFoodField.serving: estimate.serving,
      CustomFoodField.weight: _format(estimate.weightG),
      CustomFoodField.calories: _format(estimate.calories),
      CustomFoodField.protein: _format(estimate.proteinG),
      CustomFoodField.carbs: _format(estimate.carbsG),
      CustomFoodField.fat: _format(estimate.fatG),
      CustomFoodField.fiber: _format(estimate.fiberG),
      CustomFoodField.sugar: _format(estimate.sugarG),
      CustomFoodField.sodium: _format(estimate.sodiumMg),
      CustomFoodField.water: _format(estimate.waterMl),
    };
    for (final MapEntry(:key, :value) in values.entries) {
      if (!_typed.contains(key)) _texts[key] = value;
    }
  }

  static String _format(double value) => value >= _wholeNumberFrom
      ? value.round().toString()
      : NumberFormatter.trimmed((value * 10).round() / 10);

  double _valueOf(CustomFoodField field) =>
      double.tryParse(textOf(field).trim()) ?? 0;

  Future<bool> save() async {
    if (isBusy) return false;
    final draft = CustomFoodDraft(
      name: textOf(CustomFoodField.name),
      serving: textOf(CustomFoodField.serving),
      weightG: _valueOf(CustomFoodField.weight),
      calories: _valueOf(CustomFoodField.calories),
      proteinG: _valueOf(CustomFoodField.protein),
      carbsG: _valueOf(CustomFoodField.carbs),
      fatG: _valueOf(CustomFoodField.fat),
      fiberG: _valueOf(CustomFoodField.fiber),
      sugarG: _valueOf(CustomFoodField.sugar),
      sodiumMg: _valueOf(CustomFoodField.sodium),
      waterMl: _valueOf(CustomFoodField.water),
    );
    if (!draft.isValid) {
      _errorMessage = invalidMessage;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final food = await _foodService.create(draft);
      await _log(food);
      unawaited(_savePhoto(food.name));
      return true;
    } on CustomFoodException catch (e) {
      _errorMessage = e.message;
    } on NutritionLogException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
    return false;
  }

  Future<void> _log(CustomFood food) async {
    try {
      await _entries.addServing(food.catalog, date: _date, meal: meal);
    } on NutritionLogException {
      await _foodService.delete(food.id);
      rethrow;
    }
  }

  Future<void> _savePhoto(String name) async {
    final photo = _photo;
    if (photo == null) return;
    try {
      await _photos.savePhoto(name, photo, _photoSource);
    } on FoodImageException catch (e) {
      debugPrint('save custom food photo failed: $e');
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
