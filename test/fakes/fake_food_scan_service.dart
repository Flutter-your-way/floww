import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/services/food_scan_service.dart';

class FakeFoodScanService implements FoodScanService {
  FakeFoodScanService({this.result, this.error});

  final FoodModel? result;
  final FoodScanException? error;
  final List<String> described = [];

  @override
  Future<FoodModel> describeFood(String text) async {
    described.add(text);
    final error = this.error;
    if (error != null) throw error;
    return result!.copyWith(id: 'described-${described.length}');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
