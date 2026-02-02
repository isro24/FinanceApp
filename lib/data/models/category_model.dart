import 'package:finance_app/core/enums/category_type.dart';
import '../../domain/entities/category_entity.dart';

class CategoryModel {
  final int id;
  final String name;
  final CategoryType type;
  final bool isSystem;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.isSystem = false,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int,
      name: map['name'] as String,
      type: CategoryType.fromString(map['type'] as String),
      isSystem: (map['is_system'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'name': name,
      'type': type.value,
      'is_system': isSystem ? 1 : 0,
    };
  }

  CategoryEntity toEntity() {
    return CategoryEntity(id: id, name: name, type: type, isSystem: isSystem);
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      isSystem: entity.isSystem,
    );
  }
}

extension CategoryEntityMapper on CategoryEntity {
  CategoryModel toModel() => CategoryModel.fromEntity(this);
}
