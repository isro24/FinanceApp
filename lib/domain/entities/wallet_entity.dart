class WalletEntity {
  final int id;
  final String name;
  final int balance;
  final String? icon;
  final String? color;
  final DateTime createdAt;

  WalletEntity({
    required this.id,
    required this.name,
    required this.balance,
    this.icon,
    this.color,
    required this.createdAt,
  });

  WalletEntity copyWith({
    int? id,
    String? name,
    int? balance,
    String? icon,
    String? color,
    DateTime? createdAt,
  }) {
    return WalletEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
