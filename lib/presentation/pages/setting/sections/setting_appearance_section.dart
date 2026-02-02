import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_bloc.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_event.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_state.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_card.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_section.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return BlocBuilder<SettingBloc, SettingState>(
      buildWhen: (previous, current) =>
          current is SettingLoaded &&
          (previous is! SettingLoaded ||
              previous.themeMode != current.themeMode),
      builder: (context, state) {
        if (state is SettingLoaded) {
          final mode = state.themeMode;
          final isDarkMode = mode == ThemeMode.dark;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingSection(title: 'Tampilan'),
              const SizedBox(height: 12),
              SettingCard(
                cardColor: cardColor,
                child: SettingTile(
                  icon: isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  iconColor: isDarkMode ? AppColors.warning : AppColors.divider,
                  title: 'Mode Gelap',
                  subtitle: isDarkMode ? 'Aktif' : 'Nonaktif',
                  trailing: Switch(
                    value: isDarkMode,
                    activeColor: isDark
                        ? AppColors.darkFab
                        : AppColors.lightPrimary,
                    onChanged: (val) {
                      context.read<SettingBloc>().add(ToggleTheme(val));
                    },
                  ),
                  onTap: () {
                    context.read<SettingBloc>().add(ToggleTheme(!isDarkMode));
                  },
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
