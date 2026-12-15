import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

enum DeviceAuthResult { success, failed, unavailable }

abstract interface class DeviceAuthenticator {
  Future<DeviceAuthResult> authenticate({required String reason});
}

class LocalDeviceAuthenticator implements DeviceAuthenticator {
  LocalDeviceAuthenticator([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<DeviceAuthResult> authenticate({required String reason}) async {
    try {
      if (!await _auth.isDeviceSupported()) return DeviceAuthResult.unavailable;
      final ok = await _auth.authenticate(localizedReason: reason);
      return ok ? DeviceAuthResult.success : DeviceAuthResult.failed;
    } catch (_) {
      // Cancelled, locked out or no credentials: the details stay hidden.
      return DeviceAuthResult.failed;
    }
  }
}

final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>(
  (ref) => LocalDeviceAuthenticator(),
);