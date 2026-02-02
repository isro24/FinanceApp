import 'package:flutter/material.dart';

class WalletBrand {
  final String? imageAsset;
  final String id;
  final String name;
  final Color color;
  final IconData defaultIcon;

  const WalletBrand({
    required this.id,
    required this.name,
    required this.color,
    required this.defaultIcon,
    this.imageAsset,
  });

  static const List<WalletBrand> brands = [
    WalletBrand(
      id: 'gopay',
      name: 'GoPay',
      color: Color(0xFF00AED6),
      defaultIcon: Icons.account_balance_wallet_rounded,
      imageAsset: 'assets/images/wallets/gopay.png',
    ),
    WalletBrand(
      id: 'ovo',
      name: 'OVO',
      color: Color(0xFF4C2A86),
      defaultIcon: Icons.account_balance_wallet_rounded,
      imageAsset: 'assets/images/wallets/ovo.png',
    ),
    WalletBrand(
      id: 'dana',
      name: 'DANA',
      color: Color(0xFF118EEA),
      defaultIcon: Icons.account_balance_wallet_rounded,
      imageAsset: 'assets/images/wallets/dana.webp',
    ),
    WalletBrand(
      id: 'shopeepay',
      name: 'ShopeePay',
      color: Color(0xFFEE4D2D),
      defaultIcon: Icons.account_balance_wallet_rounded,
      imageAsset: 'assets/images/wallets/shopeepay.png',
    ),
    WalletBrand(
      id: 'linkaja',
      name: 'LinkAja',
      color: Color(0xFFE31F26),
      defaultIcon: Icons.account_balance_wallet_rounded,
      imageAsset: 'assets/images/wallets/linkaja.png',
    ),
    WalletBrand(
      id: 'bca',
      name: 'BCA',
      color: Color(0xFF003D82),
      defaultIcon: Icons.account_balance_rounded,
      imageAsset: 'assets/images/wallets/bca.png',
    ),
    WalletBrand(
      id: 'bni',
      name: 'BNI',
      color: Color(0xFF005E6A),
      defaultIcon: Icons.account_balance_rounded,
      imageAsset: 'assets/images/wallets/bni.png',
    ),
    WalletBrand(
      id: 'bri',
      name: 'BRI',
      color: Color(0xFF00529C),
      defaultIcon: Icons.account_balance_rounded,
      imageAsset: 'assets/images/wallets/bri.png',
    ),
    WalletBrand(
      id: 'mandiri',
      name: 'Mandiri',
      color: Color(0xFF003366),
      defaultIcon: Icons.account_balance_rounded,
      imageAsset: 'assets/images/wallets/mandiri.png',
    ),
    WalletBrand(
      id: 'cash',
      name: 'Tunai',
      color: Color(0xFF4CAF50),
      defaultIcon: Icons.payments_rounded,
      imageAsset: 'assets/images/wallets/cash.png',
    ),
  ];
}
