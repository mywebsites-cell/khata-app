import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utilities/formatters.dart';
import '../features/authentication/domain/auth_repository.dart';
import '../features/customers/domain/balance_calculator.dart';
import '../features/customers/domain/customer.dart';
import '../features/customers/domain/customer_repository.dart';
import '../features/customers/domain/customer_search.dart';
import '../features/settings/domain/settings_repository.dart';
import '../features/settings/domain/shop_settings.dart';
import '../features/synchronization/domain/sync_service.dart';
import '../features/synchronization/domain/sync_status.dart';
import '../shared/widgets/async_error_view.dart';
import '../widgets/customer_avatar.dart';
import 'add_edit_customer_screen.dart';
import 'customer_detail_screen.dart';
import 'settings_screen.dart';

/// Main screen showing the live searchable list of customers and total shop dues.
class CustomerListScreen extends StatefulWidget {
  final String shopId;
  final bool isAdministrator;
  final SyncService? syncService;
  final Future<void> Function()? onJoinShop;

  const CustomerListScreen({
    super.key,
    required this.shopId,
    required this.isAdministrator,
    this.syncService,
    this.onJoinShop,
  });

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customers = context.read<CustomerRepository>();
    final settingsRepository = context.read<SettingsRepository>();
    final auth = context.read<AuthRepository>();

    return StreamBuilder<ShopSettings>(
      stream: settingsRepository.watchSettings(widget.shopId),
      builder: (context, settingsSnap) {
        if (settingsSnap.hasError) {
          return Scaffold(
            body: AsyncErrorView(
              error: settingsSnap.error,
              onRetry: () => setState(() {}),
            ),
          );
        }
        final settings = settingsSnap.data ?? const ShopSettings();

        return Scaffold(
          appBar: AppBar(
            title: Text(settings.shopName),
            actions: [
              if (widget.syncService != null)
                StreamBuilder<SyncStatus>(
                  stream: widget.syncService!.status,
                  initialData: widget.syncService!.currentStatus,
                  builder: (context, snapshot) {
                    final status = snapshot.data ?? SyncStatus.offline;
                    return IconButton(
                      tooltip: status.message ?? _syncLabel(status.phase),
                      onPressed: status.isActive
                          ? null
                          : () => unawaited(
                              _syncNowWithFeedback(
                                context,
                                widget.syncService!,
                              ),
                            ),
                      icon: status.isActive
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(_syncIcon(status.phase)),
                    );
                  },
                ),
              if (widget.onJoinShop != null)
                IconButton(
                  tooltip: 'Join a shop',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () => unawaited(widget.onJoinShop!.call()),
                ),
              IconButton(
                tooltip: 'Shop Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        shopId: widget.shopId,
                        initialSettings: settings,
                        isAdministrator: widget.isAdministrator,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Sign Out',
                icon: const Icon(Icons.logout),
                onPressed: () => auth.signOut(),
              ),
            ],
          ),
          body: StreamBuilder<List<Customer>>(
            stream: customers.watchCustomers(widget.shopId),
            builder: (context, customersSnap) {
              if (customersSnap.hasError) {
                return AsyncErrorView(
                  error: customersSnap.error,
                  onRetry: () => setState(() {}),
                );
              }
              if (customersSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allCustomers = customersSnap.data ?? [];
              final filtered = filterCustomers(allCustomers, _searchQuery);
              final totalDue = BalanceCalculator.totalReceivable(allCustomers);

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Receivable Dues',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatCurrency(totalDue, settings.currencySymbol),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Text(
                          '${allCustomers.length} Customers',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by customer name or phone...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              allCustomers.isEmpty
                                  ? 'No customers yet.\nTap + Add Customer to start.'
                                  : 'No customers match "$_searchQuery".',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 88),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final customer = filtered[index];
                              final hasDue = BalanceCalculator.hasReceivable(
                                customer.balance,
                              );
                              final balanceColor = hasDue
                                  ? Colors.red.shade700
                                  : Colors.green.shade700;

                              return ListTile(
                                leading: CustomerAvatar(
                                  name: customer.name,
                                  photoUrl: customer.photoUrl,
                                  photoPath: customer.photoPath,
                                ),
                                title: Text(
                                  customer.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(customer.phone),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatCurrency(
                                        customer.balance,
                                        settings.currencySymbol,
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: balanceColor,
                                      ),
                                    ),
                                    Text(
                                      hasDue ? 'Due' : 'Settled',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: balanceColor,
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CustomerDetailScreen(
                                        shopId: widget.shopId,
                                        customerId: customer.id,
                                        settings: settings,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditCustomerScreen(shopId: widget.shopId),
                ),
              );
            },
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Customer'),
          ),
        );
      },
    );
  }

  Future<void> _syncNowWithFeedback(
    BuildContext context,
    SyncService syncService,
  ) async {
    await syncService.syncNow();
    if (!context.mounted) return;
    final status = syncService.currentStatus;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(status.message ?? _syncLabel(status.phase))),
      );
  }

  static String _syncLabel(SyncStatusPhase phase) => switch (phase) {
    SyncStatusPhase.offline => 'Sync is offline',
    SyncStatusPhase.discovering => 'Finding another device',
    SyncStatusPhase.connecting => 'Connecting to another device',
    SyncStatusPhase.authenticating => 'Securing the connection',
    SyncStatusPhase.synchronizing => 'Syncing shop records',
    SyncStatusPhase.upToDate => 'Shop records are up to date',
    SyncStatusPhase.waitingForPeer => 'Waiting for an approved device',
    SyncStatusPhase.error => 'Sync failed; tap to retry',
  };

  static IconData _syncIcon(SyncStatusPhase phase) => switch (phase) {
    SyncStatusPhase.offline => Icons.cloud_off_outlined,
    SyncStatusPhase.error => Icons.sync_problem,
    SyncStatusPhase.waitingForPeer => Icons.devices_other,
    _ => Icons.sync,
  };
}
