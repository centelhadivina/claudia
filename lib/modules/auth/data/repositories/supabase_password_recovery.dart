import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../domain/repositories/password_recovery.dart';

class SupabasePasswordRecovery implements PasswordRecovery {
  // A sessão temporária do OTP não deve ser restaurada pelo login do app.
  final _auth = GoTrueClient(
    url: '${SupabaseConstants.supabaseUrl}/auth/v1',
    headers: {'apikey': SupabaseConstants.supabaseAnonKey},
    autoRefreshToken: false,
    flowType: AuthFlowType.implicit,
  );

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AuthException catch (error) {
      if (error.statusCode == '429') throw RecoveryError.rateLimit;
      switch (error.code) {
        case 'otp_expired':
        case 'invalid_otp':
        case 'access_denied':
          throw RecoveryError.invalidCode;
        case 'weak_password':
        case 'same_password':
          throw RecoveryError.passwordRejected;
        default:
          throw RecoveryError.unavailable;
      }
    }
  }

  @override
  Future<void> requestCode(String email) =>
      _run(() => _auth.resetPasswordForEmail(email));

  @override
  Future<void> verifyCode(String email, String code) => _run(() async {
    final result = await _auth.verifyOTP(
      email: email,
      token: code,
      type: OtpType.recovery,
    );
    if (result.session == null) throw RecoveryError.invalidCode;
  });

  @override
  Future<void> changePassword(String password) => _run(() async {
    await _auth.updateUser(UserAttributes(password: password));
    try {
      await _auth.signOut(scope: SignOutScope.global);
    } catch (_) {
      // A senha já foi alterada. O cliente em memória será descartado.
    }
  });

  @override
  void dispose() => _auth.dispose();
}
