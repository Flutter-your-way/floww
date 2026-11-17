import 'package:floww/core/nutrition/models/custom_food.dart';
import 'package:floww/core/nutrition/services/custom_food_service.dart';

class FakeCustomFoodService implements CustomFoodService {
  FakeCustomFoodService({List<CustomFood>? foods}) : foods = foods ?? [];

  final List<CustomFood> foods;
  final List<CustomFoodDraft> savedDrafts = [];

  @override
  Stream<List<CustomFood>> watchFoods() => Stream.value(List.of(foods));

  @override
  Future<List<CustomFood>> loadFoods() async => List.of(foods);

  @override
  Future<CustomFood> create(CustomFoodDraft draft) async => _store(draft);

  @override
  Future<CustomFood> saveEstimate(CustomFoodDraft draft) async => _store(draft);

  @override
  Future<void> delete(String id) async =>
      foods.removeWhere((food) => food.id == id);

  CustomFood _store(CustomFoodDraft draft) {
    savedDrafts.add(draft);
    final food = CustomFood(
      id: 'custom-${foods.length + 1}',
      name: draft.name,
      serving: draft.serving,
      weightG: draft.weightG,
      calories: draft.calories,
      proteinG: draft.proteinG,
      carbsG: draft.carbsG,
      fatG: draft.fatG,
      fiberG: draft.fiberG,
      sugarG: draft.sugarG,
      sodiumMg: draft.sodiumMg,
      waterMl: draft.waterMl,
      createdAt: DateTime(2026, 11, 17),
    );
    foods.add(food);
    return food;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
