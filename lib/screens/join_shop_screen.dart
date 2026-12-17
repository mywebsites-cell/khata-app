import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_error_presenter.dart';
import '../features/authentication/domain/invitation_repository.dart';
import '../features/authentication/domain/shop_invitation.dart';

class JoinShopScreen extends StatefulWidget {
  const JoinShopScreen({super.key});

  @override
  State<JoinShopScreen> createState() => _JoinShopScreenState();
}

class _JoinShopScreenState extends State<JoinShopScreen> {
  final _invitationController = TextEditingController();
  bool _joining = false;
  String? _errorMessage;

  @override
  void dispose() {
    _invitationController.dispose();
    super.dispose();
  }

  Future<void> _join(String rawInvitation) async {
    if (_joining) return;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join a shop')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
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
            const SizedBox(height: 20),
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
                  : () => _join(_invitationController.text),
              child: _joining
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Join shop'),
            ),
          ],
        ),
      ),
    );
  }
}
