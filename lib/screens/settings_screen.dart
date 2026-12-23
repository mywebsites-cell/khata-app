import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_error_presenter.dart';
import '../features/authentication/domain/shop_access_controller.dart';
import '../features/authentication/domain/shop_membership.dart';
import '../features/settings/domain/settings_repository.dart';
import '../features/settings/domain/shop_settings.dart';
import '../features/synchronization/domain/sync_service.dart';
import 'account_security_screen.dart';
import 'shop_team_screen.dart';

/// Screen to configure shop name, country code, currency, and WhatsApp message template.
class SettingsScreen extends StatefulWidget {
  final String shopId;
  final ShopSettings initialSettings;
  final bool isAdministrator;
  final SyncService? syncService;

  const SettingsScreen({
    super.key,
    required this.shopId,
    required this.initialSettings,
    required this.isAdministrator,
    this.syncService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopNameController;
  late final TextEditingController _countryCodeController;
  late final TextEditingController _currencyController;
  late final TextEditingController _templateController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _shopNameController = TextEditingController(
      text: widget.initialSettings.shopName,
    );
    _countryCodeController = TextEditingController(
      text: widget.initialSettings.countryCode,
    );
    _currencyController = TextEditingController(
      text: widget.initialSettings.currencySymbol,
    );
    _templateController = TextEditingController(
      text: widget.initialSettings.whatsappTemplate,
    );
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _countryCodeController.dispose();
    _currencyController.dispose();
    _templateController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (context.read<ShopAccessController>().state !=
        ShopMemberAccessState.active) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This shop is read-only during removal.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final updated = ShopSettings(
        shopName: _shopNameController.text.trim(),
        countryCode: _countryCodeController.text.replaceAll(RegExp(r'\D'), ''),
        currencySymbol: _currencyController.text.trim(),
        whatsappTemplate: _templateController.text.trim(),
      );
      await context.read<SettingsRepository>().updateSettings(
        widget.shopId,
        updated,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Settings saved')));
        Navigator.pop(context);
      }
    } catch (error, stackTrace) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorPresenter.messageFor(
                error,
                operation: 'settings.update',
                fallbackMessage: 'Failed to save settings. Please try again.',
                stackTrace: stackTrace,
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AccountSecurityScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.security_outlined),
                label: const Text('Account & security'),
              ),
              const SizedBox(height: 16),
              if (widget.isAdministrator) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopTeamScreen(
                          shopId: widget.shopId,
                          isAdministrator: true,
                          syncService: widget.syncService,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.groups_outlined),
                  label: const Text('Manage shop team and devices'),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _shopNameController,
                decoration: const InputDecoration(
                  labelText: 'Shop Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter shop name' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _countryCodeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default Country Code',
                        hintText: '92',
                        prefixText: '+',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _currencyController,
                      decoration: const InputDecoration(
                        labelText: 'Currency Symbol',
                        hintText: 'Rs.',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _templateController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp Reminder Template',
                  helperText:
                      'Use {name} for customer name and {amount} for due amount.',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Template cannot be empty'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: const Text('Save Settings'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
