import '../domain/auth_repository.dart';
import '../domain/user_model.dart';

class MockAuthRepository implements AuthRepository {
  UserModel? _user;

  @override
  UserModel? get currentUser => _user;

  @override
  Future<UserModel> loginWithEmail(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(
      uid: 'usr_mock_123',
      email: email,
      displayName: email.split('@').first,
      createdAt: DateTime.now(),
    );
    return _user!;
  }

  @override
  Future<UserModel> signUpWithEmail(String email, String password, String name) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(
      uid: 'usr_mock_123',
      email: email,
      displayName: name,
      createdAt: DateTime.now(),
    );
    return _user!;
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(
      uid: 'usr_google_123',
      email: 'student@gmail.com',
      displayName: 'Alex Rivers',
      photoUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80',
      createdAt: DateTime.now(),
    );
    return _user!;
  }

  @override
  Future<UserModel> loginWithApple() async {
    return loginWithGoogle();
  }

  @override
  Future<void> sendMagicLink(String email) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<void> sendOtp(String phoneNumber) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<UserModel> verifyOtp(String verificationId, String smsCode) async {
    return loginWithGoogle();
  }

  @override
  Future<bool> authenticateWithBiometrics() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return true;
  }

  @override
  Future<void> signOut() async {
    _user = null;
  }
}
