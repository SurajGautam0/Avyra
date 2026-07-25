import 'user_model.dart';

abstract class AuthRepository {
  Future<UserModel> loginWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(String email, String password, String name);
  Future<UserModel> loginWithGoogle();
  Future<UserModel> loginWithApple();
  Future<void> sendMagicLink(String email);
  Future<void> sendOtp(String phoneNumber);
  Future<UserModel> verifyOtp(String verificationId, String smsCode);
  Future<bool> authenticateWithBiometrics();
  Future<void> signOut();
  UserModel? get currentUser;
}
