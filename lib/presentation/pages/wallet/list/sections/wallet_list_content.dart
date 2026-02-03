import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_event.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_state.dart';
import 'package:finance_app/presentation/pages/wallet/list/widgets/wallet_item_card.dart';
import 'package:finance_app/presentation/widgets/shared/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class WalletListContent extends StatelessWidget {
  const WalletListContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;

    return BlocBuilder<WalletListBloc, WalletListState>(
      builder: (context, state) {
        if (state is WalletListLoading || state is WalletListInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is WalletListLoaded) {
          if (state.wallets.isEmpty) {
            return const EmptyStateWidget(
              message: 'Belum ada dompet',
              icon: Icons.account_balance_wallet_outlined,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: state.wallets.length,
            itemBuilder: (context, index) {
              final wallet = state.wallets[index];
              Color displayColor = cardColor;

              if (wallet.color != null) {
                final intColor = int.tryParse(wallet.color!);
                if (intColor != null) {
                  displayColor = Color(intColor).withOpacity(0.15);
                  if (isDark) {
                    displayColor = Color(intColor).withOpacity(0.2);
                  }
                }
              }

              return WalletItemCard(
                wallet: wallet,
                cardColor: displayColor,
                showBalance: state.showBalance,
                onTap: () {
                  context.push(RoutePaths.walletDetail, extra: wallet.id);
                },
                onEdit: () async {
                  await context.push(RoutePaths.walletAdd, extra: wallet.id);
                  if (context.mounted) {
                    context.read<WalletListBloc>().add(const LoadWallets());
                  }
                },
              );
            },
          );
        }

        return const Center(child: Text('Terjadi kesalahan data'));
      },
    );
  }
}
