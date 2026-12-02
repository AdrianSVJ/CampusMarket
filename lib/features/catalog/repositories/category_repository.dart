import '../models/category.dart';

abstract interface class CategoryRepository {
  Future<List<Category>> listActive();
  Future<Category?> getById(int categoryId);
}
