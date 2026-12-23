import 'auth_identity.dart';

abstract interface class AuthRepository {
  Stream<AuthIdentity?> get authStateChanges;

  AuthIdentity? get currentIdentity;

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });

  Future<void> signOut();

  Future<void> requestPasswordOtp({required String email});

  Future<void> confirmPasswordOtp({
    required String email,
    required String otp,
    required String newPassword,
  });
}
