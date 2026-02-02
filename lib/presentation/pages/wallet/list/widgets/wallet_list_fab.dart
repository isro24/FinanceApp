import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_event.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class WalletListFab extends StatelessWidget {
  const WalletListFab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppColors.darkFab : AppColors.lightPrimary)
                  .withAlpha(80),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: PrimaryButton(
          text: 'Tambah Dompet Baru',
          onPressed: () async {
            await context.push('/wallet/add');
            if (context.mounted) {
              context.read<WalletListBloc>().add(const LoadWallets());
            }
          },
        ),
      ),
    );
  }
}
