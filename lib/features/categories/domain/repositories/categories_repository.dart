import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/categories/domain/entities/dairy_category.dart';

/// Pure Dart domain contract for Categories data.
abstract interface class CategoriesRepository {
  Future<Result<List<DairyCategory>>> fetchCategories({Object? cancelToken});
}
