import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
// import 'package:local_auth_ios/local_auth_ios.dart'; // Often causes issues if not explicitly in pubspec

abstract class AuthLocalDataSource {
  Future<bool> authenticateBiometric();
  Future<bool> isBiometricAvailable();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalAuthentication _auth;

  AuthLocalDataSourceImpl(this._auth);

  @override
  Future<bool> authenticateBiometric() async {
    final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
    final bool canAuthenticate =
        canAuthenticateWithBiometrics || await _auth.isDeviceSupported();

    if (!canAuthenticate) return false;

    return await _auth.authenticate(
      localizedReason: 'Silakan otentikasi untuk membuka aplikasi',
      authMessages: [
        const AndroidAuthMessages(
          signInTitle: 'Otentikasi Diperlukan',
          cancelButton: 'Batal',
        ),
      ],
    );
  }

  @override
  Future<bool> isBiometricAvailable() async {
    return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
  }
}
