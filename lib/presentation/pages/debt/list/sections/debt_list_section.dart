import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_bloc.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_event.dart';
import 'package:finance_app/presentation/pages/debt/list/widgets/debt_item_card.dart';
import 'package:finance_app/presentation/widgets/shared/empty_state_widget.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DebtListSection extends StatelessWidget {
  final List<DebtEntity> debts;
  final Function(DebtEntity) onTap;
  final Function(DebtEntity) onEdit;

  const DebtListSection({
    super.key,
    required this.debts,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daftar Catatan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Icon(Icons.touch_app_outlined, size: 20, color: AppColors.divider),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.warning.withAlpha(26),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.warning.withAlpha(51)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 16,
                color: AppColors.warning,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Ketuk 2x (Double Tap) di kartu untuk ubah status lunas.',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (debts.isEmpty)
          const EmptyStateWidget(
            message: 'Belum ada catatan utang piutang',
            icon: Icons.receipt_long_outlined,
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: debts.length,
            itemBuilder: (context, index) {
              final debt = debts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DebtItemCard(
                  debt: debt,
                  onTap: () => onTap(debt),
                  onEdit: () => onEdit(debt),
                  onDoubleTap: () {
                    final newStatus = !debt.isPaid;

                    context.read<DebtListBloc>().add(
                      UpdateDebtStatusEvent(debt.id!, newStatus),
                    );

                    final statusMessage = newStatus
                        ? 'Catatan ditandai Lunas'
                        : 'Catatan ditandai Belum Lunas';

                    SnackBarHelper.show(
                      context,
                      message: statusMessage,
                      duration: const Duration(milliseconds: 1500),
                      isError: !newStatus,
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}
