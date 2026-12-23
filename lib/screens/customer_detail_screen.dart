import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/errors/app_error_presenter.dart';
import '../core/utilities/formatters.dart';
import '../features/customers/domain/customer.dart';
import '../features/customers/domain/balance_calculator.dart';
import '../features/customers/domain/customer_repository.dart';
import '../features/authentication/domain/shop_access_controller.dart';
import '../features/authentication/domain/shop_membership.dart';
import '../features/settings/domain/shop_settings.dart';
import '../features/transactions/domain/due_entry.dart';
import '../features/transactions/domain/transaction_repository.dart';
import '../shared/widgets/async_error_view.dart';
import '../widgets/customer_avatar.dart';
import 'add_edit_customer_screen.dart';
import 'add_entry_screen.dart';

/// Displays a customer's profile, net due balance, WhatsApp reminder action, and full entry ledger.
class CustomerDetailScreen extends StatelessWidget {
  final String shopId;
  final String customerId;
  final ShopSettings settings;
  final bool readOnly;

  const CustomerDetailScreen({
    super.key,
    required this.shopId,
    required this.customerId,
    required this.settings,
    this.readOnly = false,
  });

  Future<void> _openWhatsApp(BuildContext context, Customer customer) async {
    try {
      final message = renderWhatsAppMessage(
        template: settings.whatsappTemplate,
        customerName: customer.name,
        balance: customer.balance,
        currencySymbol: settings.currencySymbol,
      );

      final uri = buildWhatsAppUri(
        phone: customer.phone,
        defaultCountryCode: settings.countryCode,
        message: message,
      );

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp on this device.'),
          ),
        );
      }
    } catch (error, stackTrace) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorPresenter.messageFor(
                error,
                operation: 'whatsapp.open_reminder',
                fallbackMessage: 'Could not open WhatsApp on this device.',
                stackTrace: stackTrace,
              ),
            ),
          ),
        );
      }
    }
  }

  void _showFullImage(
    BuildContext context, {
    required String title,
    String? imageUrl,
    String? imagePath,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(title),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: imagePath != null
                    ? Image.file(File(imagePath), fit: BoxFit.contain)
                    : Image.network(imageUrl!, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteEntry(
    BuildContext context,
    TransactionRepository repository,
    DueEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: Text(
          'Remove this ${entry.type.label.toLowerCase()} record of '
          '${formatCurrency(entry.amount, settings.currencySymbol)}? '
          'The customer balance will be adjusted automatically.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await repository.deleteEntry(accountId: shopId, entry: entry);
      } catch (error, stackTrace) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppErrorPresenter.messageFor(
                  error,
                  operation: 'transactions.delete',
                  fallbackMessage: 'Failed to delete record. Please try again.',
                  stackTrace: stackTrace,
                ),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accessState = context.watch<ShopAccessController>().state;
    final isReadOnly = readOnly || accessState != ShopMemberAccessState.active;
    if (accessState == ShopMemberAccessState.revoked) {
      return const Scaffold(
        body: Center(child: Text('You no longer have access to this shop.')),
      );
    }
    final customers = context.read<CustomerRepository>();
    final transactions = context.read<TransactionRepository>();

    return StreamBuilder<Customer?>(
      stream: customers.watchCustomer(shopId, customerId),
      builder: (context, customerSnap) {
        if (customerSnap.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Customer')),
            body: AsyncErrorView(error: customerSnap.error),
          );
        }
        if (customerSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final customer = customerSnap.data;
        if (customer == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Customer')),
            body: const Center(child: Text('Customer not found.')),
          );
        }

        final hasDue = BalanceCalculator.hasReceivable(customer.balance);
        final balanceColor = hasDue
            ? Colors.red.shade700
            : Colors.green.shade700;

        return Scaffold(
          appBar: AppBar(
            title: Text(customer.name),
            actions: isReadOnly
                ? const []
                : [
                    IconButton(
                      tooltip: 'Edit Customer',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditCustomerScreen(
                              shopId: shopId,
                              customer: customer,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
          ),
          body: Column(
            children: [
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap:
                                customer.photoPath != null ||
                                    customer.photoUrl != null
                                ? () => _showFullImage(
                                    context,
                                    title: customer.name,
                                    imageUrl: customer.photoUrl,
                                    imagePath: customer.photoPath,
                                  )
                                : null,
                            child: CustomerAvatar(
                              name: customer.name,
                              photoUrl: customer.photoUrl,
                              photoPath: customer.photoPath,
                              radius: 30,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.name,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  customer.phone,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                hasDue ? 'Total Due' : 'Balance',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              Text(
                                formatCurrency(
                                  customer.balance,
                                  settings.currencySymbol,
                                ),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: balanceColor,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _openWhatsApp(context, customer),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.chat),
                          label: const Text('Send WhatsApp Reminder'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<DueEntry>>(
                  stream: transactions.watchEntries(shopId, customerId),
                  builder: (context, entrySnap) {
                    if (entrySnap.hasError) {
                      return AsyncErrorView(error: entrySnap.error);
                    }
                    if (entrySnap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final entries = entrySnap.data ?? [];
                    if (entries.isEmpty) {
                      return const Center(
                        child: Text('No due or payment records yet.'),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final isDue = entry.type == EntryType.due;
                        final color = isDue
                            ? Colors.red.shade700
                            : Colors.green.shade700;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.12),
                            child: Icon(
                              isDue ? Icons.arrow_upward : Icons.arrow_downward,
                              color: color,
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                formatCurrency(
                                  entry.amount,
                                  settings.currencySymbol,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  entry.type.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(formatDateTime(entry.createdAt)),
                              if (entry.note != null &&
                                  entry.note!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(entry.note!),
                              ],
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if ((entry.receiptPath != null &&
                                      entry.receiptPath!.isNotEmpty) ||
                                  (entry.receiptUrl != null &&
                                      entry.receiptUrl!.isNotEmpty))
                                GestureDetector(
                                  onTap: () => _showFullImage(
                                    context,
                                    title:
                                        'Receipt (${formatDateTime(entry.createdAt)})',
                                    imageUrl: entry.receiptUrl,
                                    imagePath: entry.receiptPath,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: entry.receiptPath != null
                                        ? Image.file(
                                            File(entry.receiptPath!),
                                            width: 44,
                                            height: 44,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.network(
                                            entry.receiptUrl!,
                                            width: 44,
                                            height: 44,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              if (!isReadOnly)
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                  ),
                                  onPressed: () => _confirmDeleteEntry(
                                    context,
                                    transactions,
                                    entry,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          bottomNavigationBar: isReadOnly
              ? const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'This shop is read-only while removal sync completes.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEntryScreen(
                                    shopId: shopId,
                                    customerId: customerId,
                                    customerName: customer.name,
                                    currencySymbol: settings.currencySymbol,
                                    initialType: EntryType.due,
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Due'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEntryScreen(
                                    shopId: shopId,
                                    customerId: customerId,
                                    customerName: customer.name,
                                    currencySymbol: settings.currencySymbol,
                                    initialType: EntryType.paid,
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Record Payment'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
