import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';

class GetCategoryByIdUseCase {
  final CategoryRepository _repository;

  GetCategoryByIdUseCase(this._repository);

  Future<CategoryEntity> execute(int id) {
    return _repository.getCategoryById(id);
  }
}
