import 'package:equatable/equatable.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLocked extends AuthState {
  final bool isBiometricAvailable;
  final String lockMethod; // 'device' or 'app_pin'
  final String? error;

  const AuthLocked({
    this.isBiometricAvailable = false,
    this.lockMethod = 'app_pin',
    this.error,
  });

  @override
  List<Object?> get props => [isBiometricAvailable, lockMethod, error];
}

class AuthUnlocked extends AuthState {}

class AuthError extends AuthState {
  final String message;
  final String lockMethod;

  const AuthError(this.message, {this.lockMethod = 'app_pin'});

  @override
  List<Object?> get props => [message, lockMethod];
}
