import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/auth_repository.dart';
import '../domain/user_model.dart';
import '../../../core/services/api_service.dart';

class RealAuthRepository implements AuthRepository {
  final ApiService _api;
  UserModel? _user;

  RealAuthRepository(this._api);

  @override
  UserModel? get currentUser => _user;

  UserModel _fromApi(Map<String, dynamic> data) {
    final userData = (data['user'] ?? data) as Map<String, dynamic>;
    final token = data['token'] as String?;
    if (token != null) _api.setToken(token);
    return UserModel(
      uid: userData['id'] ?? userData['uid'] ?? '',
      email: userData['email'] ?? '',
      displayName: userData['displayName'] ?? '',
      photoUrl: userData['photoUrl'],
      role: userData['role'] ?? 'student',
      createdAt: userData['createdAt'] != null
          ? DateTime.tryParse(userData['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  Future<UserModel> loginWithEmail(String email, String password) async {
    final data = await _api.login(email, password);
    _user = _fromApi(data);
    return _user!;
  }

  @override
  Future<UserModel> signUpWithEmail(String email, String password, String name) async {
    final data = await _api.register(email, password, name);
    _user = _fromApi(data);
    return _user!;
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    throw UnimplementedError('Google login not yet implemented');
  }

  @override
  Future<UserModel> loginWithApple() async {
    throw UnimplementedError('Apple login not yet implemented');
  }

  @override
  Future<void> sendMagicLink(String email) async {
    throw UnimplementedError('Magic link not yet implemented');
  }

  @override
  Future<void> sendOtp(String phoneNumber) async {
    throw UnimplementedError('OTP not yet implemented via this method');
  }

  @override
  Future<UserModel> verifyOtp(String verificationId, String smsCode) async {
    throw UnimplementedError('OTP verify not yet implemented');
  }

  @override
  Future<bool> authenticateWithBiometrics() async {
    return false;
  }

  @override
  Future<void> signOut() async {
    _user = null;
  }
}

final realAuthRepositoryProvider = Provider<AuthRepository>((ref) {
  final api = ref.watch(apiServiceProvider);
  return RealAuthRepository(api);
});
