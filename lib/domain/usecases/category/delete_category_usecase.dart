import 'package:finance_app/domain/repositories/category_repository.dart';

class DeleteCategoryUseCase {
  final CategoryRepository _repository;

  DeleteCategoryUseCase(this._repository);

  Future<void> execute(int id) async {
    await _repository.deleteCategory(id);
  }
}
