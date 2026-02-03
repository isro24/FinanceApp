import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_bloc.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_event.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_state.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_card.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_section.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

class SecuritySection extends StatelessWidget {
  const SecuritySection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return BlocBuilder<SettingBloc, SettingState>(
      buildWhen: (previous, current) =>
          current is SettingLoaded &&
          (previous is! SettingLoaded ||
              previous.isAppLockEnabled != current.isAppLockEnabled ||
              previous.lockMethod != current.lockMethod ||
              previous.isPrivacyModeEnabled != current.isPrivacyModeEnabled ||
              previous.isBiometricEnabled != current.isBiometricEnabled ||
              previous.isBiometricSupported != current.isBiometricSupported),
      builder: (context, state) {
        if (state is SettingLoaded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingSection(title: 'Keamanan'),
              const SizedBox(height: 12),
              SettingCard(
                cardColor: cardColor,
                child: Column(
                  children: [
                    SettingTile(
                      icon: Icons.security_rounded,
                      iconColor: AppColors.primary,
                      title: 'Kunci Aplikasi',
                      subtitle: 'Wajibkan otentikasi saat membuka aplikasi',
                      trailing: Switch(
                        value: state.isAppLockEnabled,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          context.read<SettingBloc>().add(ToggleAppLock(val));
                        },
                      ),
                      onTap: () {
                        context.read<SettingBloc>().add(
                          ToggleAppLock(!state.isAppLockEnabled),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        height: 1,
                        color: isDark ? AppColors.white10 : AppColors.black12,
                      ),
                    ),
                    SettingTile(
                      icon: Icons.settings_suggest_rounded,
                      iconColor: AppColors.primary,
                      title: 'Atur Kunci & Keamanan',
                      subtitle: 'Atur PIN dan Metode Kunci',
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.divider.withOpacity(0.5),
                      ),
                      onTap: () => _showSecuritySettingsDialog(context, state),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        height: 1,
                        color: isDark ? AppColors.white10 : AppColors.black12,
                      ),
                    ),
                    SettingTile(
                      icon: Icons.visibility_off_rounded,
                      iconColor: AppColors.primary,
                      title: 'Mode Privasi',
                      subtitle: 'Sembunyikan nominal saldo',
                      trailing: Switch(
                        value: state.isPrivacyModeEnabled,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          context.read<SettingBloc>().add(
                            TogglePrivacyMode(val),
                          );
                        },
                      ),
                      onTap: () {
                        context.read<SettingBloc>().add(
                          TogglePrivacyMode(!state.isPrivacyModeEnabled),
                        );
                      },
                    ),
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

  void _showSecuritySettingsDialog(BuildContext context, SettingLoaded state) {
    final settingBloc = context.read<SettingBloc>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: settingBloc,
        child: BlocBuilder<SettingBloc, SettingState>(
          builder: (context, state) {
            if (state is! SettingLoaded) return const SizedBox.shrink();

            return Dialog(
              backgroundColor: isDark
                  ? AppColors.darkCard
                  : AppColors.lightCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Metode Kunci',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildMethodOption(
                      context,
                      title: 'Keamanan Perangkat',
                      subtitle: 'PIN, Pola, atau Biometrik HP',
                      icon: Icons.phonelink_lock_rounded,
                      value: 'device',
                      selectedValue: state.lockMethod,
                      onTap: () =>
                          settingBloc.add(const ChangeLockMethod('device')),
                    ),
                    const SizedBox(height: 12),
                    _buildMethodOption(
                      context,
                      title: 'PIN Aplikasi',
                      subtitle: '6 digit angka khusus aplikasi',
                      icon: Icons.pin_rounded,
                      value: 'app_pin',
                      selectedValue: state.lockMethod,
                      onTap: () =>
                          settingBloc.add(const ChangeLockMethod('app_pin')),
                    ),
                    if (state.lockMethod == 'app_pin') ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Divider(
                          height: 1,
                          color: isDark ? AppColors.white10 : AppColors.black12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          _showPinSetup(context);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.2),
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.edit_note_rounded,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Setel / Ganti PIN',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Spacer(),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Selesai',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMethodOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
    required String selectedValue,
    required VoidCallback onTap,
  }) {
    final isSelected = value == selectedValue;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.08)
              : (isDark
                    ? AppColors.white.withOpacity(0.03)
                    : AppColors.grey.withOpacity(0.03)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary.withOpacity(0.5)
                : AppColors.divider.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.2)
                    : (isDark ? AppColors.white10 : AppColors.black12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? Colors.white60 : Colors.black54),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? Colors.white : Colors.black),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? AppColors.primary.withAlpha(180)
                          : (isDark ? Colors.white38 : Colors.black38),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _showPinSetup(BuildContext context) {
    final settingBloc = context.read<SettingBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          BlocProvider.value(value: settingBloc, child: const PinSetupSheet()),
    );
  }
}

class PinSetupSheet extends StatefulWidget {
  const PinSetupSheet({super.key});

  @override
  State<PinSetupSheet> createState() => _PinSetupSheetState();
}

class _PinSetupSheetState extends State<PinSetupSheet> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isConfirming = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pinTheme = PinTheme(
      width: 50,
      height: 60,
      textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.white.withAlpha(300)
            : AppColors.grey.withAlpha(300),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withOpacity(0.2)),
      ),
    );

    return Container(
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _isConfirming ? 'Konfirmasi PIN Anda' : 'Buat PIN Baru',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Masukkan 6 digit angka rahasia Anda',
            style: TextStyle(color: isDark ? Colors.white60 : Colors.black54),
          ),
          const SizedBox(height: 32),
          Pinput(
            key: ValueKey(_isConfirming ? 'confirm' : 'setup'),
            length: 6,
            controller: _isConfirming ? _confirmController : _pinController,
            obscureText: true,
            autofocus: true,
            defaultPinTheme: pinTheme,
            onCompleted: (pin) {
              if (!_isConfirming) {
                setState(() => _isConfirming = true);
              } else {
                if (_pinController.text == _confirmController.text) {
                  context.read<SettingBloc>().add(SetPin(pin));
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PIN tidak cocok, silakan coba lagi.'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  setState(() {
                    _isConfirming = false;
                    _pinController.clear();
                    _confirmController.clear();
                  });
                }
              }
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
