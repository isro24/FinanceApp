import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

sealed class SettingState extends Equatable {
  const SettingState();

  @override
  List<Object?> get props => [];
}

final class SettingInitial extends SettingState {
  const SettingInitial();
}

final class SettingLoading extends SettingState {
  const SettingLoading();
}

final class SettingLoaded extends SettingState {
  final ThemeMode themeMode;
  final bool isReminderEnabled;
  final TimeOfDay reminderTime;
  final String? lastBackupDate;
  final bool isBackupLoading;
  final bool isAutoSyncEnabled;
  final bool isAppLockEnabled;
  final bool isPrivacyModeEnabled;
  final bool isBiometricSupported;
  final bool isBiometricEnabled;
  final String lockMethod; // 'device' or 'app_pin'

  const SettingLoaded({
    required this.themeMode,
    required this.isReminderEnabled,
    required this.reminderTime,
    this.lastBackupDate,
    this.isBackupLoading = false,
    this.isAutoSyncEnabled = false,
    this.isAppLockEnabled = false,
    this.isPrivacyModeEnabled = false,
    this.isBiometricSupported = false,
    this.isBiometricEnabled = false,
    this.lockMethod = 'app_pin',
  });

  @override
  List<Object?> get props => [
    themeMode,
    isReminderEnabled,
    reminderTime,
    lastBackupDate,
    isBackupLoading,
    isAutoSyncEnabled,
    isAppLockEnabled,
    isPrivacyModeEnabled,
    isBiometricSupported,
    isBiometricEnabled,
    lockMethod,
  ];

  SettingLoaded copyWith({
    ThemeMode? themeMode,
    bool? isReminderEnabled,
    TimeOfDay? reminderTime,
    String? lastBackupDate,
    bool? isBackupLoading,
    bool? isAutoSyncEnabled,
    bool? isAppLockEnabled,
    bool? isPrivacyModeEnabled,
    bool? isBiometricSupported,
    bool? isBiometricEnabled,
    String? lockMethod,
  }) {
    return SettingLoaded(
      themeMode: themeMode ?? this.themeMode,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
      isBackupLoading: isBackupLoading ?? this.isBackupLoading,
      isAutoSyncEnabled: isAutoSyncEnabled ?? this.isAutoSyncEnabled,
      isAppLockEnabled: isAppLockEnabled ?? this.isAppLockEnabled,
      isPrivacyModeEnabled: isPrivacyModeEnabled ?? this.isPrivacyModeEnabled,
      isBiometricSupported: isBiometricSupported ?? this.isBiometricSupported,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      lockMethod: lockMethod ?? this.lockMethod,
    );
  }
}

final class SettingActionSuccess extends SettingState {
  final String message;
  const SettingActionSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class SettingError extends SettingState {
  final String message;
  const SettingError(this.message);

  @override
  List<Object> get props => [message];
}
