import 'package:finance_app/domain/entities/wallet_entity.dart';

class WalletModel {
  final int id;
  final String name;
  final int balance;
  final String? icon;
  final String? color;
  final DateTime createdAt;

  WalletModel({
    required this.id,
    required this.name,
    required this.balance,
    this.icon,
    this.color,
    required this.createdAt,
  });

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: map['id'],
      name: map['name'],
      balance: map['balance'],
      icon: map['icon'],
      color: map['color'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'name': name,
      'balance': balance,
      'icon': icon,
      'color': color,
      'created_at': createdAt.toIso8601String(),
    };
  }

  WalletEntity toEntity() {
    return WalletEntity(
      id: id,
      name: name,
      balance: balance,
      icon: icon,
      color: color,
      createdAt: createdAt,
    );
  }

  factory WalletModel.fromEntity(WalletEntity entity) {
    return WalletModel(
      id: entity.id,
      name: entity.name,
      balance: entity.balance,
      icon: entity.icon,
      color: entity.color,
      createdAt: entity.createdAt,
    );
  }
}

extension WalletEntityMapper on WalletEntity {
  WalletModel toModel() => WalletModel.fromEntity(this);
}
