abstract interface class PasswordRecovery {
  Future<void> requestCode(String email);
  Future<void> verifyCode(String email, String code);
  Future<void> changePassword(String password);
  void dispose();
}

enum RecoveryError { rateLimit, invalidCode, passwordRejected, unavailable }
