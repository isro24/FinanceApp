import 'package:finance_app/core/db/database_helper.dart';
import 'package:finance_app/data/models/category_model.dart';

class CategoryLocalDataSource {
  final DatabaseHelper _databaseHelper;

  CategoryLocalDataSource(this._databaseHelper);

  Future<List<CategoryModel>> getCategories() async {
    final db = await _databaseHelper.database;
    final result = await db.query('categories', orderBy: 'name ASC');
    return result.map((e) => CategoryModel.fromMap(e)).toList();
  }

  Future<CategoryModel> getCategoryById(int id) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) {
      throw Exception('Category not found');
    }
    return CategoryModel.fromMap(result.first);
  }

  Future<void> addCategory(CategoryModel category) async {
    final db = await _databaseHelper.database;
    await db.insert('categories', category.toMap());
  }

  Future<void> updateCategory(CategoryModel category) async {
    final db = await _databaseHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(int id) async {
    final db = await _databaseHelper.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
