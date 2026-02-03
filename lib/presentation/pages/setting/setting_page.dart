import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_bloc.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_event.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_state.dart';
import 'package:finance_app/presentation/pages/setting/sections/setting_appearance_section.dart';
import 'package:finance_app/presentation/pages/setting/sections/setting_backup_section.dart';
import 'package:finance_app/presentation/pages/setting/sections/setting_reminder_section.dart';
import 'package:finance_app/presentation/pages/setting/sections/setting_security_section.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:package_info_plus/package_info_plus.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
    context.read<SettingBloc>().add(const LoadSettings());
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = 'v${info.version}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<SettingBloc, SettingState>(
      listener: (context, state) {
        if (state is SettingActionSuccess) {
          SnackBarHelper.showSuccess(context, message: state.message);
        }
        if (state is SettingError) {
          SnackBarHelper.show(context, message: state.message, isError: true);
        }
      },
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        body: BlocBuilder<SettingBloc, SettingState>(
          builder: (context, state) {
            if (state is SettingLoading || state is SettingInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  const AppearanceSection(),
                  const SizedBox(height: 32),
                  const SecuritySection(),
                  const SizedBox(height: 32),
                  const ReminderSection(),
                  const SizedBox(height: 32),
                  const BackupSection(),
                  const SizedBox(height: 40),
                  Center(
                    child: Text(
                      'Finance App $_version',
                      style: TextStyle(
                        color: AppColors.divider.withAlpha(128),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
