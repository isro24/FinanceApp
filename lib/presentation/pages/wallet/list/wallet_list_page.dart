import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_event.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_state.dart';
import 'package:finance_app/presentation/pages/wallet/list/sections/wallet_list_content.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class WalletListPage extends StatefulWidget {
  const WalletListPage({super.key});

  @override
  State<WalletListPage> createState() => _WalletListPageState();
}

class _WalletListPageState extends State<WalletListPage> {
  @override
  void initState() {
    super.initState();
    context.read<WalletListBloc>().add(const LoadWallets());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletListBloc, WalletListState>(
      listener: (context, state) {
        if (state is WalletListError) {
          SnackBarHelper.showError(context, message: state.message);
        }
      },
      child: Scaffold(
        appBar: const PrimaryAppBar(title: 'Dompet'),
        body: const WalletListContent(),
        bottomNavigationBar: Builder(
          builder: (context) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withAlpha(13),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: PrimaryButton(
                  text: 'Tambah Dompet Baru',
                  onPressed: () async {
                    await context.push(RoutePaths.walletAdd);
                    if (context.mounted) {
                      context.read<WalletListBloc>().add(const LoadWallets());
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
