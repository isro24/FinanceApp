import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';

class GetCategoriesUseCase {
  final CategoryRepository _repository;

  GetCategoriesUseCase(this._repository);

  Future<List<CategoryEntity>> execute() {
    return _repository.getCategories();
  }

  Future<List<CategoryEntity>> executeByType(CategoryType type) async {
    final all = await _repository.getCategories();
    final filtered = all.where((c) => c.type == type).toList();

    filtered.sort((a, b) {
      if (a.isSystem && !b.isSystem) return 1;
      if (!a.isSystem && b.isSystem) return -1;
      return 0;
    });

    return filtered;
  }
}
