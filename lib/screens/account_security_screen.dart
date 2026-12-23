import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/security/app_lock_controller.dart';
import '../features/authentication/domain/auth_repository.dart';
import '../screens/password_otp_screen.dart';

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  bool _working = false;

  Future<void> _changePassword() async {
    final email = context.read<AuthRepository>().currentIdentity?.email;
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This account has no email address.')),
      );
      return;
    }
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PasswordOtpScreen(initialEmail: email, isPasswordChange: true),
      ),
    );
    if (mounted && changed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully.')),
      );
    }
  }

  Future<void> _toggleAppLock(bool enabled) async {
    final controller = context.read<AppLockController?>();
    if (controller == null) return;
    setState(() => _working = true);
    try {
      final changed = enabled
          ? await controller.enable()
          : await controller.disable();
      if (!changed && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device verification was cancelled.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You can sign in again with your email and password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _working = true);
    try {
      await context.read<AuthRepository>().signOut();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final identity = context.watch<AuthRepository>().currentIdentity;
    final appLock = context.watch<AppLockController?>();
    return Scaffold(
      appBar: AppBar(title: const Text('Account & security')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('Signed in as'),
              subtitle: Text(identity?.email ?? 'Account email unavailable'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.password_outlined),
                  title: const Text('Change password'),
                  subtitle: const Text(
                    'Verify your email with a one-time code',
                  ),
                  onTap: _working ? null : _changePassword,
                ),
                if (appLock != null) ...[
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.fingerprint),
                    title: const Text('App lock'),
                    subtitle: const Text(
                      'Use this phone’s biometric or screen lock',
                    ),
                    value: appLock.isEnabled,
                    onChanged: _working ? null : _toggleAppLock,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: _working ? null : _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
