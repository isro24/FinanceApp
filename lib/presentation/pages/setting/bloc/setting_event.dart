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
