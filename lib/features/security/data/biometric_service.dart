import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Availability of device biometrics.
class BiometricAvailability {
  const BiometricAvailability({
    required this.isSupported,
    required this.canCheck,
    required this.enrolled,
    required this.types,
  });

  final bool isSupported;
  final bool canCheck;
  final bool enrolled;
  final List<BiometricType> types;

  /// True when biometric unlock can actually be offered to the user.
  bool get usable => isSupported && canCheck && enrolled;

  static const BiometricAvailability none = BiometricAvailability(
    isSupported: false,
    canCheck: false,
    enrolled: false,
    types: [],
  );
}

enum BiometricResult { success, failed, unavailable, canceled, lockedOut }

/// Wraps `local_auth`, failing closed and never crashing when hardware is
/// missing, not enrolled, or permission is denied.
class BiometricService {
  BiometricService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<BiometricAvailability> availability() async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final types = await _auth.getAvailableBiometrics();
      return BiometricAvailability(
        isSupported: isSupported,
        canCheck: canCheck,
        enrolled: types.isNotEmpty,
        types: types,
      );
    } catch (_) {
      return BiometricAvailability.none;
    }
  }

  Future<BiometricResult> authenticate({
    String reason = 'Unlock HomeVault',
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      return ok ? BiometricResult.success : BiometricResult.failed;
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          return BiometricResult.lockedOut;
        case LocalAuthExceptionCode.noCredentialsSet:
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noBiometricHardware:
        case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
        case LocalAuthExceptionCode.uiUnavailable:
          return BiometricResult.unavailable;
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.userRequestedFallback:
        case LocalAuthExceptionCode.timeout:
        case LocalAuthExceptionCode.authInProgress:
          return BiometricResult.canceled;
        default:
          return BiometricResult.failed;
      }
    } catch (_) {
      return BiometricResult.failed;
    }
  }
}

final biometricServiceProvider =
    Provider<BiometricService>((ref) => BiometricService());

/// Cached availability lookup for UI (re-read when invalidated).
final biometricAvailabilityProvider =
    FutureProvider<BiometricAvailability>((ref) async {
  return ref.watch(biometricServiceProvider).availability();
});
