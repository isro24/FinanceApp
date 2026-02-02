import 'package:finance_app/data/datasources/local/category_local_datasource.dart';
import 'package:finance_app/data/models/category_model.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource localDataSource;

  CategoryRepositoryImpl(this.localDataSource);

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final result = await localDataSource.getCategories();
    return result.map((m) => m.toEntity()).toList();
  }

  @override
  Future<CategoryEntity> getCategoryById(int id) async {
    final result = await localDataSource.getCategoryById(id);
    return result.toEntity();
  }

  @override
  Future<void> addCategory(CategoryEntity category) {
    return localDataSource.addCategory(category.toModel());
  }

  @override
  Future<void> updateCategory(CategoryEntity category) {
    return localDataSource.updateCategory(category.toModel());
  }

  @override
  Future<void> deleteCategory(int id) {
    return localDataSource.deleteCategory(id);
  }
}
