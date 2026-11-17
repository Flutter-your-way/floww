import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/services/food_scan_service.dart';

class FakeFoodScanService implements FoodScanService {
  FakeFoodScanService({this.results = const []});

  final List<CatalogFood> results;
  final List<String> queries = [];

  @override
  Future<List<CatalogFood>> searchFoods(String query) async {
    queries.add(query);
    return results;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
