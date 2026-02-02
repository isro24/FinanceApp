import 'dart:async';
import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/core/notifier/theme_notifier.dart';
import 'package:finance_app/domain/usecases/backup/get_last_backup_date_usecase.dart';
import 'package:finance_app/domain/usecases/backup/restore_backup_usecase.dart';
import 'package:finance_app/domain/usecases/backup/sign_in_usecase.dart';
import 'package:finance_app/domain/usecases/backup/upload_backup_usecase.dart';
import 'package:finance_app/domain/usecases/notification/cancel_all_reminders_usecase.dart';
import 'package:finance_app/domain/usecases/notification/request_notification_permission_usecase.dart';
import 'package:finance_app/domain/usecases/notification/schedule_daily_reminder_usecase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'setting_event.dart';
import 'setting_state.dart';

class SettingBloc extends Bloc<SettingEvent, SettingState> {
  final RequestNotificationPermissionUseCase
  _requestNotificationPermissionUseCase;
  final ScheduleDailyReminderUseCase _scheduleDailyReminderUseCase;
  final CancelAllRemindersUseCase _cancelAllRemindersUseCase;
  final UploadBackupUseCase _uploadBackupUseCase;
  final RestoreBackupUseCase _restoreBackupUseCase;
  final SignInUseCase _signInUseCase;
  final GetLastBackupDateUseCase _getLastBackupDateUseCase;
  Timer? _debounceTimer;

  SettingBloc({
    required RequestNotificationPermissionUseCase
    requestNotificationPermissionUseCase,
    required ScheduleDailyReminderUseCase scheduleDailyReminderUseCase,
    required CancelAllRemindersUseCase cancelAllRemindersUseCase,
    required UploadBackupUseCase uploadBackupUseCase,
    required RestoreBackupUseCase restoreBackupUseCase,
    required SignInUseCase signInUseCase,
    required GetLastBackupDateUseCase getLastBackupDateUseCase,
  }) : _requestNotificationPermissionUseCase =
           requestNotificationPermissionUseCase,
       _scheduleDailyReminderUseCase = scheduleDailyReminderUseCase,
       _cancelAllRemindersUseCase = cancelAllRemindersUseCase,
       _uploadBackupUseCase = uploadBackupUseCase,
       _restoreBackupUseCase = restoreBackupUseCase,
       _signInUseCase = signInUseCase,
       _getLastBackupDateUseCase = getLastBackupDateUseCase,
       super(const SettingInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<ToggleTheme>(_onToggleTheme);
    on<ToggleReminder>(_onToggleReminder);
    on<ChangeReminderTime>(_onChangeReminderTime);
    on<PerformBackup>(_onPerformBackup);
    on<PerformRestore>(_onPerformRestore);
    on<ToggleAutoSync>(_onToggleAutoSync);

    GlobalEventBus.onDataChanged.addListener(_onDataChanged);
  }

  void _onDataChanged() {
    final currentState = state;
    if (currentState is SettingLoaded && currentState.isAutoSyncEnabled) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(seconds: 10), () {
        add(const PerformBackup());
      });
    }
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingState> emit,
  ) async {
    emit(const SettingLoading());
    try {
      final prefs = await SharedPreferences.getInstance();

      final themeInt = prefs.getInt('theme_mode') ?? 0;
      final themeMode = ThemeMode.values[themeInt];

      final isReminderEnabled = prefs.getBool('reminder_enabled') ?? false;
      final hour = prefs.getInt('reminder_hour') ?? 20;
      final minute = prefs.getInt('reminder_minute') ?? 0;
      final reminderTime = TimeOfDay(hour: hour, minute: minute);

      final isAutoSyncEnabled = prefs.getBool('auto_sync') ?? false;

      final lastBackupDate = await _getLastBackupDateUseCase.execute();

      emit(
        SettingLoaded(
          themeMode: themeMode,
          isReminderEnabled: isReminderEnabled,
          reminderTime: reminderTime,
          lastBackupDate: lastBackupDate,
          isAutoSyncEnabled: isAutoSyncEnabled,
        ),
      );
    } catch (e) {
      emit(SettingError('Gagal memuat pengaturan: $e'));
    }
  }

  Future<void> _onToggleTheme(
    ToggleTheme event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      final newMode = event.isDark ? ThemeMode.dark : ThemeMode.light;

      await themeNotifier.setTheme(newMode);

      emit(currentState.copyWith(themeMode: newMode));
    }
  }

  Future<void> _onToggleReminder(
    ToggleReminder event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      if (event.isEnabled) {
        final granted = await _requestNotificationPermissionUseCase.execute();
        if (!granted) {
          emit(
            const SettingError(
              'Izin notifikasi ditolak. Silakan aktifkan di pengaturan HP.',
            ),
          );
          emit(currentState);
          return;
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('reminder_enabled', event.isEnabled);

      if (event.isEnabled) {
        await _scheduleDailyReminderUseCase.execute(
          currentState.reminderTime.hour,
          currentState.reminderTime.minute,
        );
      } else {
        await _cancelAllRemindersUseCase.execute();
      }

      emit(currentState.copyWith(isReminderEnabled: event.isEnabled));
    }
  }

  Future<void> _onChangeReminderTime(
    ChangeReminderTime event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('reminder_hour', event.time.hour);
      await prefs.setInt('reminder_minute', event.time.minute);

      if (currentState.isReminderEnabled) {
        await _scheduleDailyReminderUseCase.execute(
          event.time.hour,
          event.time.minute,
        );
      }

      emit(currentState.copyWith(reminderTime: event.time));
    }
  }

  Future<void> _onPerformBackup(
    PerformBackup event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      emit(currentState.copyWith(isBackupLoading: true));

      final (success, errorMsg) = await _uploadBackupUseCase.execute();

      final lastDate = await _getLastBackupDateUseCase.execute();

      if (success) {
        final nextState = currentState.copyWith(
          isBackupLoading: false,
          lastBackupDate: lastDate,
        );
        emit(nextState);
        emit(
          const SettingActionSuccess(
            'Cadangan berhasil diunggah ke Google Drive!',
          ),
        );
        emit(nextState);
      } else {
        emit(currentState.copyWith(isBackupLoading: false));
        emit(
          SettingError(
            errorMsg ?? 'Gagal mencadangkan. Pastikan sudah login Google.',
          ),
        );
        emit(currentState.copyWith(isBackupLoading: false));
      }
    }
  }

  Future<void> _onPerformRestore(
    PerformRestore event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      emit(currentState.copyWith(isBackupLoading: true));

      final (success, errorMsg) = await _restoreBackupUseCase.execute();

      if (success) {
        GlobalEventBus.triggerTransactionUpdate();
        GlobalEventBus.triggerWalletUpdate();
        GlobalEventBus.triggerDebtUpdate();

        final nextState = currentState.copyWith(isBackupLoading: false);
        emit(nextState);
        emit(const SettingActionSuccess('Data berhasil dipulihkan!'));
        emit(nextState);
      } else {
        final nextState = currentState.copyWith(isBackupLoading: false);
        emit(nextState);
        emit(
          SettingError(
            errorMsg ?? 'Gagal memulihkan data. Cadangan tidak ditemukan.',
          ),
        );
        emit(nextState);
      }
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    GlobalEventBus.onDataChanged.removeListener(_onDataChanged);
    return super.close();
  }

  Future<void> _onToggleAutoSync(
    ToggleAutoSync event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      if (event.isEnabled) {
        final (success, errorMsg) = await _signInUseCase.execute();
        if (!success) {
          emit(SettingError(errorMsg ?? 'Gagal login ke Google'));
          emit(currentState);
          return;
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auto_sync', event.isEnabled);

      emit(currentState.copyWith(isAutoSyncEnabled: event.isEnabled));
    }
  }
}
