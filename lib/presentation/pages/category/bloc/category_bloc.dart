import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/category/delete_category_usecase.dart';
import 'package:finance_app/domain/usecases/category/get_categories_usecase.dart';
import 'package:finance_app/domain/usecases/category/save_category_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetCategoriesUseCase _getCategoriesUseCase;
  final SaveCategoryUseCase _saveCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;

  CategoryBloc({
    required GetCategoriesUseCase getCategoriesUseCase,
    required SaveCategoryUseCase saveCategoryUseCase,
    required DeleteCategoryUseCase deleteCategoryUseCase,
  }) : _getCategoriesUseCase = getCategoriesUseCase,
       _saveCategoryUseCase = saveCategoryUseCase,
       _deleteCategoryUseCase = deleteCategoryUseCase,
       super(const CategoryInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<AddCategory>(_onAddCategory);
    on<UpdateCategory>(_onUpdateCategory);
    on<DeleteCategory>(_onDeleteCategory);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    try {
      final income = await _getCategoriesUseCase.executeByType(
        CategoryType.income,
      );
      final expense = await _getCategoriesUseCase.executeByType(
        CategoryType.expense,
      );

      emit(
        CategoryLoaded(incomeCategories: income, expenseCategories: expense),
      );
    } catch (e) {
      emit(CategoryError('Gagal memuat kategori: $e'));
    }
  }

  Future<void> _onAddCategory(
    AddCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _saveCategoryUseCase.execute(event.category);
      GlobalEventBus.triggerDataChanged();
      emit(const CategoryActionSuccess('Kategori berhasil ditambahkan'));
      add(const LoadCategories());
    } catch (e) {
      emit(CategoryError('Gagal menambah kategori: $e'));
    }
  }

  Future<void> _onUpdateCategory(
    UpdateCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _saveCategoryUseCase.execute(event.category);
      GlobalEventBus.triggerDataChanged();
      emit(const CategoryActionSuccess('Kategori berhasil diperbarui'));
      add(const LoadCategories());
    } catch (e) {
      emit(CategoryError('Gagal memperbarui kategori: $e'));
    }
  }

  Future<void> _onDeleteCategory(
    DeleteCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _deleteCategoryUseCase.execute(event.id);
      GlobalEventBus.triggerDataChanged();
      emit(const CategoryActionSuccess('Kategori berhasil dihapus'));
      add(const LoadCategories());
    } catch (e) {
      emit(CategoryError('Gagal menghapus kategori: $e'));
    }
  }
}
