import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class AuthenticateWithBiometrics extends AuthEvent {}

class PINEntered extends AuthEvent {
  final String pin;
  const PINEntered(this.pin);

  @override
  List<Object?> get props => [pin];
}
