import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/features/authentication/domain/auth_identity.dart';
import 'package:khata_app/features/authentication/domain/auth_repository.dart';
import 'package:khata_app/screens/login_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('sign-up asks for profile, contact and matching credentials', (
    tester,
  ) async {
    final auth = _FakeAuthRepository();
    await tester.pumpWidget(
      Provider<AuthRepository>.value(
        value: auth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.text('New member? Create individual account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' Ahmad Afridi ');
    await tester.enterText(fields.at(1), '+92 300 1234567');
    await tester.enterText(fields.at(2), 'ahmad@example.test');
    await tester.enterText(fields.at(3), 'SecurePass123');
    await tester.enterText(fields.at(4), 'SecurePass123');

    await tester.ensureVisible(find.text('Create My Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create My Account'));
    await tester.pumpAndSettle();

    expect(auth.signUpCalls, 1);
    expect(auth.email, 'ahmad@example.test');
    expect(auth.fullName, 'Ahmad Afridi');
    expect(auth.phone, '+92 300 1234567');
    expect(auth.password, 'SecurePass123');
    expect(
      find.textContaining('Account created. Check your email'),
      findsOneWidget,
    );
  });

  testWidgets('sign-up rejects an invalid phone and mismatched passwords', (
    tester,
  ) async {
    final auth = _FakeAuthRepository();
    await tester.pumpWidget(
      Provider<AuthRepository>.value(
        value: auth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.text('New member? Create individual account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ahmad Afridi');
    await tester.enterText(fields.at(1), '123');
    await tester.enterText(fields.at(2), 'ahmad@example.test');
    await tester.enterText(fields.at(3), 'SecurePass123');
    await tester.enterText(fields.at(4), 'DifferentPass123');

    await tester.ensureVisible(find.text('Create My Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create My Account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid phone number'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(auth.signUpCalls, 0);
  });
}

class _FakeAuthRepository implements AuthRepository {
  int signUpCalls = 0;
  String? email;
  String? password;
  String? fullName;
  String? phone;

  @override
  Stream<AuthIdentity?> get authStateChanges => const Stream.empty();

  @override
  AuthIdentity? get currentIdentity => null;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    signUpCalls++;
    this.email = email;
    this.password = password;
    this.fullName = fullName;
    this.phone = phone;
  }
}
