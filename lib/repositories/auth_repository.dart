import 'package:local_auth/local_auth.dart';

class AuthRepository {
  AuthRepository({LocalAuthentication? plugin})
    : _auth = plugin ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<bool> canCheckBiomaetrics() async {
    final has = await _auth.canCheckBiometrics;
    final support = await _auth.isDeviceSupported();
    final listofbiometrics = _auth.getAvailableBiometrics();
    print('Available biometrics: $listofbiometrics');
    return has || support;
  }

  Future<bool> isEnrolled() async {
    final available = await _auth.getAvailableBiometrics();
    return available.isNotEmpty || await _auth.isDeviceSupported();
  }

  Future<bool> authenticate() {
    return _auth.authenticate(
      localizedReason: "Unlock Bloc MVP",
      biometricOnly: false,
      persistAcrossBackgrounding: true,
      sensitiveTransaction: true,

    );
  }
}
