import 'package:finance_app/domain/usecases/auth/auth_usecases.dart';
import 'package:finance_app/domain/usecases/auth/get_app_lock_status_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final VerifyPinUseCase _verifyPinUseCase;
  final AuthenticateBiometricUseCase _authenticateBiometricUseCase;
  final IsBiometricAvailableUseCase _isBiometricAvailableUseCase;
  final IsBiometricEnabledUseCase _isBiometricEnabledUseCase;
  final GetAppLockStatusUseCase _getAppLockStatusUseCase;
  final GetLockMethodUseCase _getLockMethodUseCase;
  final HasPinUseCase _hasPinUseCase;

  AuthBloc({
    required VerifyPinUseCase verifyPinUseCase,
    required AuthenticateBiometricUseCase authenticateBiometricUseCase,
    required IsBiometricAvailableUseCase isBiometricAvailableUseCase,
    required IsBiometricEnabledUseCase isBiometricEnabledUseCase,
    required GetAppLockStatusUseCase getAppLockStatusUseCase,
    required GetLockMethodUseCase getLockMethodUseCase,
    required HasPinUseCase hasPinUseCase,
  }) : _verifyPinUseCase = verifyPinUseCase,
       _authenticateBiometricUseCase = authenticateBiometricUseCase,
       _isBiometricAvailableUseCase = isBiometricAvailableUseCase,
       _isBiometricEnabledUseCase = isBiometricEnabledUseCase,
       _getAppLockStatusUseCase = getAppLockStatusUseCase,
       _getLockMethodUseCase = getLockMethodUseCase,
       _hasPinUseCase = hasPinUseCase,
       super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<AuthenticateWithBiometrics>(_onAuthenticateWithBiometrics);
    on<PINEntered>(_onPINEntered);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    final isLocked = await _getAppLockStatusUseCase.execute();
    if (isLocked) {
      final lockMethod = await _getLockMethodUseCase.execute();

      // Fail-safe: If method is app_pin but no PIN is set, bypass lock to prevent permanent lockout
      if (lockMethod == 'app_pin') {
        final hasPin = await _hasPinUseCase.execute();
        if (!hasPin) {
          emit(AuthUnlocked());
          return;
        }
      }

      final isBioAvailable = await _isBiometricAvailableUseCase.execute();
      final isBioEnabled = await _isBiometricEnabledUseCase.execute();

      emit(
        AuthLocked(
          isBiometricAvailable: isBioAvailable && isBioEnabled,
          lockMethod: lockMethod,
        ),
      );

      if (lockMethod == 'device') {
        add(AuthenticateWithBiometrics());
      } else if (isBioAvailable && isBioEnabled) {
        add(AuthenticateWithBiometrics());
      }
    } else {
      emit(AuthUnlocked());
    }
  }

  Future<void> _onAuthenticateWithBiometrics(
    AuthenticateWithBiometrics event,
    Emitter<AuthState> emit,
  ) async {
    final success = await _authenticateBiometricUseCase.execute();
    if (success) {
      emit(AuthUnlocked());
    } else {
      final lockMethod = await _getLockMethodUseCase.execute();
      final isBioAvailable = await _isBiometricAvailableUseCase.execute();
      final isBioEnabled = await _isBiometricEnabledUseCase.execute();

      emit(
        AuthLocked(
          isBiometricAvailable: isBioAvailable && isBioEnabled,
          lockMethod: lockMethod,
          error: 'Otentikasi biometrik gagal atau dibatalkan.',
        ),
      );
    }
  }

  Future<void> _onPINEntered(PINEntered event, Emitter<AuthState> emit) async {
    final success = await _verifyPinUseCase.execute(event.pin);
    if (success) {
      emit(AuthUnlocked());
    } else {
      final lockMethod = await _getLockMethodUseCase.execute();
      final isBioAvailable = await _isBiometricAvailableUseCase.execute();
      final isBioEnabled = await _isBiometricEnabledUseCase.execute();

      emit(
        AuthLocked(
          isBiometricAvailable: isBioAvailable && isBioEnabled,
          lockMethod: lockMethod,
          error: 'PIN Salah. Silakan coba lagi.',
        ),
      );
    }
  }
}
