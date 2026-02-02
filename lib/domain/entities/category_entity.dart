import 'package:finance_app/core/enums/category_type.dart';

class CategoryEntity {
  final int id;
  final String name;
  final CategoryType type;
  final bool isSystem;

  CategoryEntity({
    required this.id,
    required this.name,
    required this.type,
    this.isSystem = false,
  });

  CategoryEntity copyWith({
    int? id,
    String? name,
    CategoryType? type,
    bool? isSystem,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isSystem: isSystem ?? this.isSystem,
    );
  }
}
