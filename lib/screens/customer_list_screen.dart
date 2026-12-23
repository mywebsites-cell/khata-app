import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utilities/formatters.dart';
import '../features/customers/domain/balance_calculator.dart';
import '../features/customers/domain/customer.dart';
import '../features/customers/domain/customer_repository.dart';
import '../features/customers/domain/customer_search.dart';
import '../features/authentication/domain/shop_access_controller.dart';
import '../features/authentication/domain/shop_membership.dart';
import '../features/settings/domain/settings_repository.dart';
import '../features/settings/domain/shop_settings.dart';
import '../features/synchronization/domain/sync_service.dart';
import '../features/synchronization/domain/sync_status.dart';
import '../shared/widgets/async_error_view.dart';
import '../widgets/customer_avatar.dart';
import 'add_edit_customer_screen.dart';
import 'customer_detail_screen.dart';
import 'settings_screen.dart';
import 'shop_team_screen.dart';

/// Main screen showing the live searchable list of customers and total shop dues.
class CustomerListScreen extends StatefulWidget {
  final String shopId;
  final bool isAdministrator;
  final SyncService? syncService;
  final Future<void> Function()? onJoinShop;
  final bool isOfflineStartup;

  const CustomerListScreen({
    super.key,
    required this.shopId,
    required this.isAdministrator,
    this.syncService,
    this.onJoinShop,
    this.isOfflineStartup = false,
  });

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _searchQuery = ValueNotifier<String>('');

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchQuery.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accessController = context.watch<ShopAccessController>();
    final accessState = accessController.state;
    if (accessState == ShopMemberAccessState.revoked) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person_off_outlined, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'You no longer have access to this shop.',
                    textAlign: TextAlign.center,
                  ),
                  if (accessController.cleanupError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Local cleanup is still pending: '
                      '${accessController.cleanupError}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }
    final customers = context.read<CustomerRepository>();
    final settingsRepository = context.read<SettingsRepository>();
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
                PopupMenuButton<String>(
                  tooltip: 'QR and invitations',
                  icon: const Icon(Icons.qr_code_scanner),
                  onSelected: (action) {
                    if (action == 'join') {
                      unawaited(widget.onJoinShop!.call());
                    } else if (action == 'invite') {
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
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'join',
                      child: ListTile(
                        leading: Icon(Icons.qr_code_scanner),
                        title: Text('Scan or enter invite'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    if (widget.isAdministrator)
                      const PopupMenuItem(
                        value: 'invite',
                        child: ListTile(
                          leading: Icon(Icons.qr_code_2),
                          title: Text('Create invite QR/code'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                  ],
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
                        syncService: widget.syncService,
                      ),
                    ),
                  );
                },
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
              final totalDue = BalanceCalculator.totalReceivable(allCustomers);

              return Column(
                children: [
                  if (widget.isOfflineStartup)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Offline mode: saved changes will sync when this phone '
                        'reconnects.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (accessState == ShopMemberAccessState.removalPending)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Shop removal requested. This phone is read-only while '
                        'its saved changes sync to the owner.',
                        textAlign: TextAlign.center,
                      ),
                    ),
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
                      focusNode: _searchFocusNode,
                      decoration: InputDecoration(
                        hintText: 'Search by customer name or phone...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: ValueListenableBuilder<String>(
                          valueListenable: _searchQuery,
                          builder: (context, query, child) => query.isEmpty
                              ? const SizedBox.shrink()
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    _searchQuery.value = '';
                                  },
                                ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        isDense: true,
                      ),
                      onChanged: (value) => _searchQuery.value = value,
                    ),
                  ),
                  Expanded(
                    child: ValueListenableBuilder<String>(
                      valueListenable: _searchQuery,
                      builder: (context, query, child) {
                        final filtered = filterCustomers(allCustomers, query);
                        return filtered.isEmpty
                            ? Center(
                                child: Text(
                                  allCustomers.isEmpty
                                      ? 'No customers yet.\nTap + Add Customer to start.'
                                      : 'No customers match "$query".',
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
                                  final hasDue =
                                      BalanceCalculator.hasReceivable(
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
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
                                            readOnly:
                                                accessState !=
                                                ShopMemberAccessState.active,
                                          ),
                                        ),
                                      );
                                    },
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
            onPressed: accessState == ShopMemberAccessState.active
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddEditCustomerScreen(shopId: widget.shopId),
                      ),
                    );
                  }
                : null,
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
