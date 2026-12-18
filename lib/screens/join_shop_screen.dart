import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_error_presenter.dart';
import '../features/authentication/domain/auth_repository.dart';
import '../features/authentication/domain/invitation_repository.dart';
import '../features/authentication/domain/join_intent.dart';
import '../features/authentication/domain/shop_invitation.dart';

class JoinShopScreen extends StatefulWidget {
  const JoinShopScreen({super.key, this.initialToken, this.initialCode});

  /// An invitation token captured before sign-in, applied once authenticated.
  final String? initialToken;

  /// A 6-digit code captured before sign-in, applied once authenticated.
  final String? initialCode;

  @override
  State<JoinShopScreen> createState() => _JoinShopScreenState();
}

class _JoinShopScreenState extends State<JoinShopScreen> {
  final _invitationController = TextEditingController();
  final _codeController = TextEditingController();
  bool _joining = false;
  bool _enteringCode = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = widget.initialToken;
      final code = widget.initialCode;
      if (token != null) {
        _join(token);
      } else if (code != null) {
        _codeController.text = code;
        _joinWithCode();
      }
    });
  }

  @override
  void dispose() {
    _invitationController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _join(String rawInvitation) async {
    if (_joining) return;
    final token = InvitationPayload.tryParseToken(rawInvitation);
    if (token == null) {
      setState(() {
        _errorMessage = 'That is not a valid Khata invitation.';
      });
      return;
    }
    if (!_requireAuthentication(token: token)) return;
    setState(() {
      _joining = true;
      _errorMessage = null;
    });

    try {
      final invitation = InvitationPayload.parse(rawInvitation);
      await context.read<InvitationRepository>().redeemInvitation(
        invitation.token,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error, stackTrace) {
      if (mounted) {
        setState(() {
          _errorMessage = AppErrorPresenter.messageFor(
            error,
            operation: 'invitations.redeem',
            fallbackMessage:
                'Could not join this shop. Check the invitation and try again.',
            stackTrace: stackTrace,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _joinWithCode() async {
    if (_joining) return;
    final code = _codeController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() {
        _errorMessage = 'Enter the 6-digit code shown by the administrator.';
      });
      return;
    }
    if (!_requireAuthentication(code: code)) return;
    setState(() {
      _joining = true;
      _errorMessage = null;
    });

    try {
      await context.read<InvitationRepository>().redeemInvitationByCode(code);
      if (mounted) Navigator.pop(context, true);
    } catch (error, stackTrace) {
      if (mounted) {
        setState(() {
          _errorMessage = AppErrorPresenter.messageFor(
            error,
            operation: 'invitations.redeem',
            fallbackMessage:
                'Could not join this shop. Check the code and try again.',
            stackTrace: stackTrace,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  /// Ensures the user is signed in before redeeming an invitation.
  ///
  /// When invoked from the sign-in screen the account is not yet
  /// authenticated, so the captured invitation is stored and the user is sent
  /// back to sign in; it is applied automatically afterwards.
  bool _requireAuthentication({String? token, String? code}) {
    if (context.read<AuthRepository>().currentIdentity != null) return true;

    final intent = context.read<JoinIntent>();
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign in to join'),
        content: const Text(
          'You need to sign in or create an account to join this shop. '
          'Your invitation will be remembered and applied automatically '
          'after you sign in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign in'),
          ),
        ],
      ),
    ).then((signIn) {
      if (signIn != true || !mounted) return;
      if (code != null) {
        intent.setCode(code);
      } else if (token != null) {
        intent.setToken(token);
      }
      Navigator.pop(context);
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join a shop')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Scan QR'),
                  icon: Icon(Icons.qr_code_scanner),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Enter code'),
                  icon: Icon(Icons.pin_outlined),
                ),
              ],
              selected: {_enteringCode},
              onSelectionChanged: _joining
                  ? null
                  : (selection) =>
                        setState(() => _enteringCode = selection.first),
            ),
            const SizedBox(height: 16),
            if (!_enteringCode) ...[
              Text(
                'Scan the QR invitation shared by the shop administrator.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: MobileScanner(
                    onDetect: (capture) {
                      for (final barcode in capture.barcodes) {
                        final value = barcode.rawValue;
                        if (value != null) {
                          _join(value);
                          break;
                        }
                      }
                    },
                  ),
                ),
              ),
            ] else ...[
              Text(
                'Enter the 6-digit code shown by the shop administrator.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                autofocus: true,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
                decoration: const InputDecoration(
                  hintText: '••••••',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Or paste the invitation text',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _invitationController,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                hintText: 'khata-join://1/?t=...',
                border: OutlineInputBorder(),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _joining
                  ? null
                  : _enteringCode
                      ? _joinWithCode
                      : () => _join(_invitationController.text),
              child: _joining
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_enteringCode ? 'Join with code' : 'Join shop'),
            ),
          ],
        ),
      ),
    );
  }
}
