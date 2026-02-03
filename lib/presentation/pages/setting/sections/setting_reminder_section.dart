import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_bloc.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_event.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_state.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_card.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_section.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReminderSection extends StatelessWidget {
  const ReminderSection({super.key});

  Future<void> _selectTime(BuildContext context, TimeOfDay initialTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null && picked != initialTime) {
      if (context.mounted) {
        context.read<SettingBloc>().add(ChangeReminderTime(picked));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return BlocBuilder<SettingBloc, SettingState>(
      buildWhen: (previous, current) =>
          current is SettingLoaded &&
          (previous is! SettingLoaded ||
              previous.isReminderEnabled != current.isReminderEnabled ||
              previous.reminderTime != current.reminderTime),
      builder: (context, state) {
        if (state is SettingLoaded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingSection(title: 'Pengingat'),
              const SizedBox(height: 12),
              SettingCard(
                cardColor: cardColor,
                child: Column(
                  children: [
                    SettingTile(
                      icon: Icons.notifications_active_rounded,
                      iconColor: AppColors.warning,
                      title: 'Pengingat Harian',
                      subtitle: 'Bantu jaga kedisiplinan mencatat',
                      trailing: Switch(
                        value: state.isReminderEnabled,
                        activeColor: AppColors.lightPrimary,
                        onChanged: (val) {
                          context.read<SettingBloc>().add(ToggleReminder(val));
                        },
                      ),
                      onTap: () {
                        context.read<SettingBloc>().add(
                          ToggleReminder(!state.isReminderEnabled),
                        );
                      },
                    ),
                    if (state.isReminderEnabled) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(
                          height: 1,
                          color: isDark ? Colors.white10 : Colors.black12,
                        ),
                      ),
                      SettingTile(
                        icon: Icons.access_time_filled_rounded,
                        iconColor: AppColors.primary,
                        title: 'Waktu Pengingat',
                        subtitle: state.reminderTime.format(context),
                        trailing: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.white10
                                : AppColors.black12,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_right_rounded,
                            size: 20,
                            color: AppColors.divider,
                          ),
                        ),
                        onTap: () => _selectTime(context, state.reminderTime),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
