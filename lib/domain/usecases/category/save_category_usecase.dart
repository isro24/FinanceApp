import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';

class SaveCategoryUseCase {
  final CategoryRepository _repository;

  SaveCategoryUseCase(this._repository);

  Future<void> execute(CategoryEntity category) async {
    if (category.id > 0) {
      await _repository.updateCategory(category);
    } else {
      await _repository.addCategory(category);
    }
  }
}
