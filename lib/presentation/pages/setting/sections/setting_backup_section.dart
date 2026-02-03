import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_bloc.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_event.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_state.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_card.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_section.dart';
import 'package:finance_app/presentation/pages/setting/widgets/setting_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  Future<void> _handleRestore(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pulihkan Data?'),
        content: const Text(
          'Semua data lokal saat ini akan DIHAPUS permanen dan diganti dengan data cadangan di Google Drive. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Ya, Pulihkan',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      context.read<SettingBloc>().add(const PerformRestore());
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
              previous.lastBackupDate != current.lastBackupDate ||
              previous.isBackupLoading != current.isBackupLoading ||
              previous.isAutoSyncEnabled != current.isAutoSyncEnabled),
      builder: (context, state) {
        if (state is SettingLoaded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingSection(title: 'Backup & Sinkronisasi'),
              const SizedBox(height: 12),
              SettingCard(
                cardColor: cardColor,
                child: Column(
                  children: [
                    SettingTile(
                      icon: Icons.cloud_upload_rounded,
                      iconColor: AppColors.primary,
                      title: 'Cadangan Cloud',
                      subtitle: state.lastBackupDate == null
                          ? 'Belum ada cadangan'
                          : 'Terakhir: ${DateFormat('dd MMM, HH:mm').format(DateTime.parse(state.lastBackupDate!))}',
                      trailing: state.isBackupLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              onPressed: () {
                                context.read<SettingBloc>().add(
                                  const PerformBackup(),
                                );
                              },
                              icon: const Icon(
                                Icons.sync_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                      onTap: state.isBackupLoading
                          ? null
                          : () {
                              context.read<SettingBloc>().add(
                                const PerformBackup(),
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
                      icon: Icons.sync_lock_rounded,
                      iconColor: Colors.purple,
                      title: 'Sinkronisasi Otomatis',
                      subtitle: 'Backup otomatis saat data berubah',
                      trailing: Switch(
                        value: state.isAutoSyncEnabled,
                        activeColor: AppColors.lightPrimary,
                        onChanged: (val) {
                          context.read<SettingBloc>().add(ToggleAutoSync(val));
                        },
                      ),
                      onTap: () {
                        context.read<SettingBloc>().add(
                          ToggleAutoSync(!state.isAutoSyncEnabled),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        height: 1,
                        color: isDark ? Colors.white10 : Colors.black12,
                      ),
                    ),
                    SettingTile(
                      icon: Icons.settings_backup_restore_rounded,
                      iconColor: Colors.green,
                      title: 'Pulihkan Data',
                      subtitle: 'Ambil data dari Google Drive',
                      trailing: IconButton(
                        onPressed: state.isBackupLoading
                            ? null
                            : () => _handleRestore(context),
                        icon: const Icon(
                          Icons.download_rounded,
                          color: Colors.green,
                        ),
                      ),
                      onTap: state.isBackupLoading
                          ? null
                          : () => _handleRestore(context),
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
}
