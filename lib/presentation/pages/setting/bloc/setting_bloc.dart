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
import 'package:finance_app/domain/usecases/auth/auth_usecases.dart';
import 'package:finance_app/domain/usecases/auth/get_app_lock_status_usecase.dart';
import 'package:finance_app/domain/usecases/auth/set_app_lock_status_usecase.dart';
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
  final SetAppLockStatusUseCase _setAppLockStatusUseCase;
  final GetAppLockStatusUseCase _getAppLockStatusUseCase;
  final SavePinUseCase _savePinUseCase;
  final HasPinUseCase _isPinSetUseCase;
  final IsBiometricAvailableUseCase _isBiometricAvailableUseCase;
  final IsBiometricEnabledUseCase _isBiometricEnabledUseCase;
  final SetBiometricEnabledUseCase _setBiometricEnabledUseCase;
  final AuthenticateBiometricUseCase _authenticateBiometricUseCase;
  final GetLockMethodUseCase _getLockMethodUseCase;
  final SetLockMethodUseCase _setLockMethodUseCase;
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
    required SetAppLockStatusUseCase setAppLockStatusUseCase,
    required GetAppLockStatusUseCase getAppLockStatusUseCase,
    required SavePinUseCase savePinUseCase,
    required HasPinUseCase isPinSetUseCase,
    required IsBiometricAvailableUseCase isBiometricAvailableUseCase,
    required IsBiometricEnabledUseCase isBiometricEnabledUseCase,
    required SetBiometricEnabledUseCase setBiometricEnabledUseCase,
    required AuthenticateBiometricUseCase authenticateBiometricUseCase,
    required GetLockMethodUseCase getLockMethodUseCase,
    required SetLockMethodUseCase setLockMethodUseCase,
  }) : _requestNotificationPermissionUseCase =
           requestNotificationPermissionUseCase,
       _scheduleDailyReminderUseCase = scheduleDailyReminderUseCase,
       _cancelAllRemindersUseCase = cancelAllRemindersUseCase,
       _uploadBackupUseCase = uploadBackupUseCase,
       _restoreBackupUseCase = restoreBackupUseCase,
       _signInUseCase = signInUseCase,
       _getLastBackupDateUseCase = getLastBackupDateUseCase,
       _setAppLockStatusUseCase = setAppLockStatusUseCase,
       _getAppLockStatusUseCase = getAppLockStatusUseCase,
       _savePinUseCase = savePinUseCase,
       _isPinSetUseCase = isPinSetUseCase,
       _isBiometricAvailableUseCase = isBiometricAvailableUseCase,
       _isBiometricEnabledUseCase = isBiometricEnabledUseCase,
       _setBiometricEnabledUseCase = setBiometricEnabledUseCase,
       _authenticateBiometricUseCase = authenticateBiometricUseCase,
       _getLockMethodUseCase = getLockMethodUseCase,
       _setLockMethodUseCase = setLockMethodUseCase,
       super(const SettingInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<ToggleTheme>(_onToggleTheme);
    on<ToggleReminder>(_onToggleReminder);
    on<ChangeReminderTime>(_onChangeReminderTime);
    on<PerformBackup>(_onPerformBackup);
    on<PerformRestore>(_onPerformRestore);
    on<ToggleAutoSync>(_onToggleAutoSync);
    on<ToggleAppLock>(_onToggleAppLock);
    on<TogglePrivacyMode>(_onTogglePrivacyMode);
    on<ToggleBiometric>(_onToggleBiometric);
    on<SetPin>(_onSetPin);
    on<ChangeLockMethod>(_onChangeLockMethod);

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
      final isAppLockEnabled = await _getAppLockStatusUseCase.execute();
      final isPrivacyModeEnabled = prefs.getBool('privacy_mode') ?? false;
      final isBiometricSupported = await _isBiometricAvailableUseCase.execute();
      final isBiometricEnabled = await _isBiometricEnabledUseCase.execute();
      final lockMethod = await _getLockMethodUseCase.execute();

      bool finalAppLockStatus = isAppLockEnabled;
      if (isAppLockEnabled && lockMethod == 'app_pin') {
        final hasPin = await _isPinSetUseCase.execute();
        if (!hasPin) {
          finalAppLockStatus = false;
          await _setAppLockStatusUseCase.execute(false);
        }
      }

      emit(
        SettingLoaded(
          themeMode: themeMode,
          isReminderEnabled: isReminderEnabled,
          reminderTime: reminderTime,
          lastBackupDate: lastBackupDate,
          isAutoSyncEnabled: isAutoSyncEnabled,
          isAppLockEnabled: finalAppLockStatus,
          isPrivacyModeEnabled: isPrivacyModeEnabled,
          isBiometricSupported: isBiometricSupported,
          isBiometricEnabled: isBiometricEnabled,
          lockMethod: lockMethod,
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
        final nextState = currentState.copyWith(isBackupLoading: false);
        emit(nextState);
        emit(
          SettingError(
            errorMsg ?? 'Gagal mencadangkan. Pastikan sudah login Google.',
          ),
        );
        emit(nextState);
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
        add(const LoadSettings());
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

  Future<void> _onToggleAppLock(
    ToggleAppLock event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      if (event.isEnabled) {
        // Strict check: Prevent enabling app lock if using app_pin and no PIN is set
        if (currentState.lockMethod == 'app_pin') {
          final hasPin = await _isPinSetUseCase.execute();
          if (!hasPin) {
            emit(const SettingError('Silakan atur PIN terlebih dahulu.'));
            emit(currentState);
            return;
          }
        }
      }

      await _setAppLockStatusUseCase.execute(event.isEnabled);

      final nextState = currentState.copyWith(
        isAppLockEnabled: event.isEnabled,
      );
      emit(nextState);
      emit(
        SettingActionSuccess(
          event.isEnabled
              ? 'Kunci aplikasi diaktifkan'
              : 'Kunci aplikasi dinonaktifkan',
        ),
      );
      emit(nextState);
    }
  }

  Future<void> _onToggleBiometric(
    ToggleBiometric event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      if (event.isEnabled) {
        final success = await _authenticateBiometricUseCase.execute();
        if (!success) {
          emit(
            const SettingError('Otentikasi biometrik gagal atau dibatalkan.'),
          );
          emit(currentState);
          return;
        }
      }

      await _setBiometricEnabledUseCase.execute(event.isEnabled);
      emit(currentState.copyWith(isBiometricEnabled: event.isEnabled));
    }
  }

  Future<void> _onSetPin(SetPin event, Emitter<SettingState> emit) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      await _savePinUseCase.execute(event.pin);
      emit(const SettingActionSuccess('PIN berhasil diperbarui.'));
      emit(currentState);
    }
  }

  Future<void> _onChangeLockMethod(
    ChangeLockMethod event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      if (event.method == 'app_pin') {
        final hasPin = await _isPinSetUseCase.execute();
        if (!hasPin) {
          emit(const SettingError('Silakan atur PIN terlebih dahulu.'));
          emit(currentState);
          return;
        }
      } else if (event.method == 'device' && currentState.isAppLockEnabled) {
        // Optional: you might want to force a biometric check here to see if device can actually lock
      }

      await _setLockMethodUseCase.execute(event.method);
      final nextState = currentState.copyWith(lockMethod: event.method);
      emit(nextState);
      emit(const SettingActionSuccess('Metode kunci berhasil diperbarui.'));
      emit(nextState);
    }
  }

  Future<void> _onTogglePrivacyMode(
    TogglePrivacyMode event,
    Emitter<SettingState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingLoaded) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('privacy_mode', event.isEnabled);

      final nextState = currentState.copyWith(
        isPrivacyModeEnabled: event.isEnabled,
      );
      emit(nextState);
      emit(
        SettingActionSuccess(
          event.isEnabled
              ? 'Mode Privasi diaktifkan'
              : 'Mode Privasi dinonaktifkan',
        ),
      );
      emit(nextState);
    }
  }
}
