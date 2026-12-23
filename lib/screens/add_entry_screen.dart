import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_error_presenter.dart';
import '../core/money.dart';
import '../core/utilities/formatters.dart';
import '../features/attachments/domain/attachment_payload.dart';
import '../features/authentication/domain/auth_repository.dart';
import '../features/authentication/domain/shop_access_controller.dart';
import '../features/authentication/domain/shop_membership.dart';
import '../features/transactions/domain/due_entry.dart';
import '../features/transactions/domain/transaction_repository.dart';
import '../widgets/image_picker_helper.dart';

/// Screen to record a new due (lent) or payment (received) with automatic date/time and receipt photo.
class AddEntryScreen extends StatefulWidget {
  final String shopId;
  final String customerId;
  final String customerName;
  final String currencySymbol;
  final EntryType initialType;

  const AddEntryScreen({
    super.key,
    required this.shopId,
    required this.customerId,
    required this.customerName,
    required this.currencySymbol,
    this.initialType = EntryType.due,
  });

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late EntryType _type;
  late DateTime _recordedAt;
  File? _receiptFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _recordedAt = DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    try {
      final file = await pickImageWithSheet(context);
      if (file != null && mounted) {
        setState(() => _receiptFile = file);
      }
    } catch (error, stackTrace) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorPresenter.messageFor(
                error,
                operation: 'attachments.pick_receipt',
                fallbackMessage: 'Unable to select an image. Please try again.',
                stackTrace: stackTrace,
              ),
            ),
          ),
        );
      }
    }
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

    final amount = Money.parse(_amountController.text.trim());
    final authRepository = context.read<AuthRepository>();
    final transactionRepository = context.read<TransactionRepository>();
    final userEmail = authRepository.currentIdentity?.email;
    setState(() => _saving = true);

    try {
      final receiptPayload = _receiptFile == null
          ? null
          : AttachmentPayload(bytes: await _receiptFile!.readAsBytes());
      await transactionRepository.recordEntry(
        accountId: widget.shopId,
        customerId: widget.customerId,
        type: _type,
        amount: amount,
        note: _noteController.text,
        receipt: receiptPayload,
        createdBy: userEmail,
      );
      if (mounted) Navigator.pop(context);
    } catch (error, stackTrace) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorPresenter.messageFor(
                error,
                operation: 'transactions.record',
                fallbackMessage: 'Failed to save record. Please try again.',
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
    final theme = Theme.of(context);
    final isDue = _type == EntryType.due;

    return Scaffold(
      appBar: AppBar(title: Text('Record for ${widget.customerName}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<EntryType>(
                segments: const [
                  ButtonSegment(
                    value: EntryType.due,
                    label: Text('Due (Udhaar)'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: EntryType.paid,
                    label: Text('Payment (Received)'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: _saving
                    ? null
                    : (selection) => setState(() => _type = selection.first),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Auto Date & Time: ${formatDateTime(_recordedAt)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Amount (${widget.currencySymbol})',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = Money.tryParse(v);
                  if (parsed == null || !parsed.isPositive) {
                    return 'Enter an amount greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note / Items (optional)',
                  prefixIcon: Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickReceipt,
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(
                  _receiptFile == null
                      ? 'Attach Receipt Photo (Optional)'
                      : 'Change Receipt Photo',
                ),
              ),
              if (_receiptFile != null) ...[
                const SizedBox(height: 12),
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        _receiptFile!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton.filled(
                      onPressed: _saving
                          ? null
                          : () => setState(() => _receiptFile = null),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: isDue
                      ? Colors.red.shade700
                      : Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(isDue ? 'Save Due' : 'Save Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
