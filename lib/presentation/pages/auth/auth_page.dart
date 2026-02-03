import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/auth/bloc/auth_bloc.dart';
import 'package:finance_app/presentation/pages/auth/bloc/auth_event.dart';
import 'package:finance_app/presentation/pages/auth/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:pinput/pinput.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final defaultPinTheme = PinTheme(
      width: 45,
      height: 55,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withOpacity(0.2)),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.primary),
      ),
    );

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnlocked) {
            context.go(RoutePaths.home);
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            bool isBiometricAvailable = false;
            String lockMethod = 'app_pin';
            String? errorMessage;

            if (state is AuthLocked) {
              isBiometricAvailable = state.isBiometricAvailable;
              lockMethod = state.lockMethod;
              errorMessage = state.error;
            } else if (state is AuthError) {
              isBiometricAvailable = true;
              errorMessage = state.message;
              lockMethod = state.lockMethod;
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    // Header Section
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.1),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        lockMethod == 'device'
                            ? Icons.phonelink_lock_rounded
                            : Icons.lock_person_rounded,
                        size: 72,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Aplikasi Terkunci',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      lockMethod == 'device'
                          ? 'Gunakan keamanan perangkat Anda untuk membuka kunci'
                          : 'Masukkan PIN 6-digit Anda untuk melanjutkan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : Colors.black54,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const Spacer(flex: 1),

                    // Input Section
                    if (lockMethod == 'app_pin')
                      Column(
                        children: [
                          Pinput(
                            length: 6,
                            obscureText: true,
                            autofocus: true,
                            defaultPinTheme: defaultPinTheme,
                            focusedPinTheme: focusedPinTheme,
                            onCompleted: (pin) {
                              context.read<AuthBloc>().add(PINEntered(pin));
                            },
                          ),
                          if (isBiometricAvailable) ...[
                            const SizedBox(height: 32),
                            TextButton.icon(
                              onPressed: () {
                                context.read<AuthBloc>().add(
                                  AuthenticateWithBiometrics(),
                                );
                              },
                              icon: const Icon(Icons.fingerprint_rounded),
                              label: const Text('Gunakan Biometrik'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<AuthBloc>().add(
                            AuthenticateWithBiometrics(),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.lock_open_rounded),
                        label: const Text(
                          'Buka Kunci',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),
                    if (errorMessage != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          errorMessage,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const Spacer(flex: 3),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
