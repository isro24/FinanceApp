import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

sealed class SettingEvent extends Equatable {
  const SettingEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingEvent {
  const LoadSettings();
}

class ToggleTheme extends SettingEvent {
  final bool isDark;
  const ToggleTheme(this.isDark);

  @override
  List<Object> get props => [isDark];
}

class ToggleReminder extends SettingEvent {
  final bool isEnabled;
  const ToggleReminder(this.isEnabled);

  @override
  List<Object> get props => [isEnabled];
}

class ChangeReminderTime extends SettingEvent {
  final TimeOfDay time;
  const ChangeReminderTime(this.time);

  @override
  List<Object> get props => [time];
}

class PerformBackup extends SettingEvent {
  const PerformBackup();
}

class PerformRestore extends SettingEvent {
  const PerformRestore();
}

class ToggleAutoSync extends SettingEvent {
  final bool isEnabled;
  const ToggleAutoSync(this.isEnabled);

  @override
  List<Object> get props => [isEnabled];
}

class ToggleAppLock extends SettingEvent {
  final bool isEnabled;
  const ToggleAppLock(this.isEnabled);

  @override
  List<Object> get props => [isEnabled];
}

class TogglePrivacyMode extends SettingEvent {
  final bool isEnabled;
  const TogglePrivacyMode(this.isEnabled);

  @override
  List<Object> get props => [isEnabled];
}

class ToggleBiometric extends SettingEvent {
  final bool isEnabled;
  const ToggleBiometric(this.isEnabled);

  @override
  List<Object> get props => [isEnabled];
}

class SetPin extends SettingEvent {
  final String pin;
  const SetPin(this.pin);

  @override
  List<Object> get props => [pin];
}

class ChangeLockMethod extends SettingEvent {
  final String method;
  const ChangeLockMethod(this.method);

  @override
  List<Object> get props => [method];
}
