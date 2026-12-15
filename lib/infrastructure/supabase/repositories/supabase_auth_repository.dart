import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/authentication/domain/auth_identity.dart';
import '../../../features/authentication/domain/auth_repository.dart';
import '../supabase_error_mapper.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<AuthIdentity?> get authStateChanges {
    return SupabaseErrorMapper.protectStream(
      operation: 'auth.watch_state',
      fallbackMessage: 'Unable to read the current sign-in state.',
      defaultCategory: AppErrorCategory.authentication,
      stream: _client.auth.onAuthStateChange.map(
        (state) => _identityFromUser(state.session?.user),
      ),
    );
  }

  @override
  AuthIdentity? get currentIdentity =>
      _identityFromUser(_client.auth.currentUser);

  @override
  Future<void> signIn({required String email, required String password}) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'auth.sign_in',
      fallbackMessage: 'Unable to sign in. Check your details and try again.',
      defaultCategory: AppErrorCategory.authentication,
      action: () async {
        await _client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
      },
    );
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'auth.sign_up',
      fallbackMessage: 'Unable to create the account. Please try again.',
      defaultCategory: AppErrorCategory.authentication,
      action: () async {
        await _client.auth.signUp(
          email: email.trim(),
          password: password,
          data: {
            'full_name': fullName.trim(),
            'phone': phone.trim(),
          },
        );
      },
    );
  }

  @override
  Future<void> signOut() {
    return SupabaseErrorMapper.protect<void>(
      operation: 'auth.sign_out',
      fallbackMessage: 'Unable to sign out. Please try again.',
      defaultCategory: AppErrorCategory.authentication,
      action: _client.auth.signOut,
    );
  }

  AuthIdentity? _identityFromUser(User? user) {
    if (user == null) return null;
    return AuthIdentity(id: user.id, email: user.email);
  }
}
