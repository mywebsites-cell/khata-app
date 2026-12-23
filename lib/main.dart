import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_dependencies.dart';
import 'core/errors/app_exception.dart';
import 'core/logging/app_logger.dart';
import 'core/security/app_lock_controller.dart';
import 'core/update_check/update_check_gate.dart';
import 'features/authentication/domain/shop_access_controller.dart';
import 'screens/customer_list_screen.dart';
import 'screens/join_shop_screen.dart';
import 'screens/login_screen.dart';
import 'features/account/domain/shop_bootstrap_service.dart';
import 'features/authentication/domain/auth_identity.dart';
import 'features/authentication/domain/auth_repository.dart';
import 'features/authentication/domain/join_intent.dart';
import 'features/authentication/domain/membership_repository.dart';
import 'features/authentication/domain/shop_membership.dart';
import 'features/synchronization/domain/device_identity_repository.dart';
import 'features/synchronization/domain/shop_device_setup_service.dart';
import 'features/synchronization/domain/key_exchange_repository.dart';
import 'features/synchronization/domain/shop_key_manager.dart';
import 'features/synchronization/domain/shop_sync_snapshot.dart';
import 'features/synchronization/domain/sync_service.dart';
import 'features/synchronization/domain/trusted_device_repository.dart';
import 'shared/widgets/async_error_view.dart';
import 'shared/widgets/app_lock_gate.dart';
import 'infrastructure/local_database/khata_database.dart';
import 'infrastructure/background/android_sync_background_worker.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  if (Platform.isAndroid) {
    try {
      await scheduleAndroidSyncRelay();
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: 'sync_relay.schedule_background',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
  final database = await KhataDatabase.openShared();
  runApp(
    KhataApp(
      dependencies: AppDependencies.fromSupabase(
        Supabase.instance.client,
        database: database,
      ),
    ),
  );
}

class KhataApp extends StatelessWidget {
  const KhataApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return dependencies.provideTo(
      MaterialApp(
        title: 'Shop Khata',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const UpdateCheckGate(child: _AuthGate()),
      ),
    );
  }
}

class _ShopStartupResult {
  const _ShopStartupResult({
    required this.deviceSetup,
    required this.bootstrap,
  });

  final ShopDeviceSetupResult deviceSetup;
  final ShopBootstrapResult bootstrap;
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthRepository>();
    return StreamBuilder<AuthIdentity?>(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: AsyncErrorView(error: snapshot.error));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }
        final membershipGate = _MembershipGate(userId: user.id);
        final appLock = context.read<AppLockController?>();
        return appLock == null
            ? membershipGate
            : AppLockGate(controller: appLock, child: membershipGate);
      },
    );
  }
}

class _MembershipGate extends StatefulWidget {
  const _MembershipGate({required this.userId});

  final String userId;

  @override
  State<_MembershipGate> createState() => _MembershipGateState();
}

class _MembershipGateState extends State<_MembershipGate> {
  late Future<List<ShopMembership>> _memberships;
  String? _selectedShopId;
  bool _selectedShopIsAdministrator = false;
  bool _pendingJoinScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _memberships = context.read<MembershipRepository>().listMyShops();
    _schedulePendingJoin();
  }

  /// Applies an invitation captured on the sign-in screen once the user has
  /// authenticated, then refreshes the membership list.
  void _schedulePendingJoin() {
    if (_pendingJoinScheduled) return;
    final intent = context.read<JoinIntent>();
    if (!intent.hasPending) return;
    _pendingJoinScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final token = intent.token;
      final code = intent.code;
      intent.clear();
      Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              JoinShopScreen(initialToken: token, initialCode: code),
        ),
      ).then((joined) {
        if (!mounted) return;
        setState(() {
          _selectedShopId = null;
          _memberships = context.read<MembershipRepository>().listMyShops();
        });
      });
    });
  }

  Future<void> _createShop() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Create a shop'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Shop name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
    if (!mounted || name == null || name.trim().isEmpty) return;
    await context.read<MembershipRepository>().createMyShop(shopName: name);
    setState(() {
      _selectedShopId = null;
      _memberships = context.read<MembershipRepository>().listMyShops();
    });
  }

  Future<void> _joinShop() async {
    final joined = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const JoinShopScreen()),
    );
    if (!mounted || joined != true) return;
    setState(() {
      _selectedShopId = null;
      _memberships = context.read<MembershipRepository>().listMyShops();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedShopId != null) {
      return _ShopBootstrapGate(
        accountId: _selectedShopId!,
        isAdministrator: _selectedShopIsAdministrator,
        onJoinShop: _joinShop,
        onAccessRevoked: () {
          setState(() {
            _selectedShopId = null;
            _memberships = context.read<MembershipRepository>().listMyShops();
          });
        },
      );
    }
    return FutureBuilder<List<ShopMembership>>(
      future: _memberships,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: AsyncErrorView(
              error: snapshot.error,
              onRetry: () => setState(() {
                _memberships = context
                    .read<MembershipRepository>()
                    .listMyShops();
              }),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final memberships = snapshot.data!;
        if (memberships.length == 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedShopId = memberships.single.shopId;
                _selectedShopIsAdministrator =
                    memberships.single.isAdministrator;
              });
            }
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (memberships.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Shop Khata'),
              actions: [
                IconButton(
                  tooltip: 'Sign Out',
                  onPressed: () => context.read<AuthRepository>().signOut(),
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'No active shop membership was found.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _createShop,
                      child: const Text('Create My Shop'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _joinShop,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Join a Shop'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Choose a shop'),
            actions: [
              IconButton(
                tooltip: 'Join a shop',
                onPressed: _joinShop,
                icon: const Icon(Icons.qr_code_scanner),
              ),
              IconButton(
                tooltip: 'Sign Out',
                onPressed: () => context.read<AuthRepository>().signOut(),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: ListView.builder(
            itemCount: memberships.length,
            itemBuilder: (context, index) {
              final membership = memberships[index];
              return ListTile(
                leading: const Icon(Icons.store_outlined),
                title: Text(membership.shopName),
                subtitle: Text(
                  membership.isAdministrator ? 'Administrator' : 'Member',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  setState(() {
                    _selectedShopId = membership.shopId;
                    _selectedShopIsAdministrator = membership.isAdministrator;
                  });
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _ShopBootstrapGate extends StatefulWidget {
  const _ShopBootstrapGate({
    required this.accountId,
    required this.isAdministrator,
    required this.onJoinShop,
    required this.onAccessRevoked,
  });

  final String accountId;
  final bool isAdministrator;
  final Future<void> Function() onJoinShop;
  final VoidCallback onAccessRevoked;

  @override
  State<_ShopBootstrapGate> createState() => _ShopBootstrapGateState();
}

class _ShopBootstrapGateState extends State<_ShopBootstrapGate>
    with WidgetsBindingObserver {
  late Future<_ShopStartupResult> _bootstrap;
  bool _continueWithLocalData = false;
  bool _started = false;
  Timer? _readinessTimer;
  Timer? _accessPollTimer;
  Timer? _offlineSetupRetryTimer;
  SyncService? _syncService;
  ShopDeviceSetupService? _deviceSetupService;
  ShopDeviceSetupResult? _deviceSetup;
  bool _offlineSetupPending = false;
  bool _accessPollRunning = false;
  bool _revocationCleanupRunning = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      context.read<ShopAccessController>().updateState(
        ShopMemberAccessState.active,
      );
      _startBootstrap();
    }
  }

  @override
  void didUpdateWidget(covariant _ShopBootstrapGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountId != widget.accountId) {
      _continueWithLocalData = false;
      _readinessTimer?.cancel();
      _readinessTimer = null;
      _accessPollTimer?.cancel();
      _accessPollTimer = null;
      _offlineSetupRetryTimer?.cancel();
      _offlineSetupRetryTimer = null;
      _offlineSetupPending = false;
      _deviceSetupService = null;
      _deviceSetup = null;
      final oldSyncService = _syncService;
      _syncService = null;
      if (oldSyncService != null) unawaited(oldSyncService.stop());
      context.read<ShopAccessController>().updateState(
        ShopMemberAccessState.active,
      );
      _startBootstrap();
    }
  }

  void _startBootstrap() {
    _bootstrap = _registerAndBootstrap();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_offlineSetupPending) unawaited(_retryOfflineSetup());
      final syncService = _syncService;
      if (syncService != null) unawaited(syncService.syncNow());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _readinessTimer?.cancel();
    _accessPollTimer?.cancel();
    _offlineSetupRetryTimer?.cancel();
    final syncService = _syncService;
    if (syncService != null) unawaited(syncService.stop());
    super.dispose();
  }

  Future<_ShopStartupResult> _registerAndBootstrap() async {
    final bootstrapService = context.read<ShopBootstrapService>();
    final setupService = ShopDeviceSetupService(
      deviceIdentityRepository: context.read<DeviceIdentityRepository>(),
      trustedDeviceRepository: context.read<TrustedDeviceRepository>(),
      keyExchangeRepository: context.read<KeyExchangeRepository>(),
      shopKeyManager: context.read<ShopKeyManager>(),
    );
    _deviceSetupService = setupService;
    late final ShopDeviceSetupResult deviceSetup;
    try {
      deviceSetup = await setupService.prepare(
        shopId: widget.accountId,
        isAdministrator: widget.isAdministrator,
      );
    } on AppException catch (error, stackTrace) {
      if (error.category != AppErrorCategory.network) rethrow;
      final localAccess = await setupService.prepareFromLocalAccess(
        shopId: widget.accountId,
      );
      if (localAccess == null) {
        Error.throwWithStackTrace(error, stackTrace);
      }
      deviceSetup = localAccess;
      _offlineSetupPending = true;
      _offlineSetupRetryTimer ??= Timer.periodic(
        const Duration(seconds: 30),
        (_) => unawaited(_retryOfflineSetup()),
      );
    }
    if (mounted) setState(() => _deviceSetup = deviceSetup);
    final bootstrap = await bootstrapService.bootstrap(widget.accountId);
    return _ShopStartupResult(deviceSetup: deviceSetup, bootstrap: bootstrap);
  }

  Future<void> _retryOfflineSetup() async {
    if (!mounted || !_offlineSetupPending) return;
    final setupService = _deviceSetupService;
    if (setupService == null) return;
    try {
      final deviceSetup = await setupService.prepare(
        shopId: widget.accountId,
        isAdministrator: widget.isAdministrator,
      );
      if (!mounted) return;
      _offlineSetupPending = false;
      _offlineSetupRetryTimer?.cancel();
      _offlineSetupRetryTimer = null;
      setState(() => _deviceSetup = deviceSetup);
      if (deviceSetup.readiness == ShopDeviceReadiness.ready) {
        unawaited(_syncService?.syncNow());
      }
    } on AppException catch (error, stackTrace) {
      if (error.category == AppErrorCategory.network) return;
      _offlineSetupPending = false;
      _offlineSetupRetryTimer?.cancel();
      _offlineSetupRetryTimer = null;
      AppLogger.error(
        operation: 'shop_device_setup.retry_after_offline',
        error: error,
        stackTrace: stackTrace,
      );
    } catch (error, stackTrace) {
      _offlineSetupPending = false;
      _offlineSetupRetryTimer?.cancel();
      _offlineSetupRetryTimer = null;
      AppLogger.error(
        operation: 'shop_device_setup.retry_after_offline',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _retry() {
    setState(_startBootstrap);
  }

  Future<void> _confirmRecoverShopKey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recover shop data?'),
        content: const Text(
          'This device lost its local encryption key, usually after the app '
          'was reinstalled. Recovering creates a new key and re-imports your '
          'shop data from the server.\n\n'
          'If another phone still has unsaved (offline) changes, turn it on '
          'and press "Check again" first so those changes can sync.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Recover'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _recoverShopKey();
  }

  Future<void> _recoverShopKey() async {
    final setupService = ShopDeviceSetupService(
      deviceIdentityRepository: context.read<DeviceIdentityRepository>(),
      trustedDeviceRepository: context.read<TrustedDeviceRepository>(),
      keyExchangeRepository: context.read<KeyExchangeRepository>(),
      shopKeyManager: context.read<ShopKeyManager>(),
    );
    await setupService.recoverShopKey(shopId: widget.accountId);
    if (mounted) setState(_startBootstrap);
  }

  @override
  Widget build(BuildContext context) {
    final deviceSetup = _deviceSetup;
    if (_continueWithLocalData &&
        deviceSetup?.readiness == ShopDeviceReadiness.ready) {
      _startSyncService(deviceSetup!.device.id);
      return _buildCustomerList();
    }

    return FutureBuilder<_ShopStartupResult>(
      future: _bootstrap,
      builder: (context, snapshot) {
        final startup = snapshot.data;
        if (startup != null) {
          final readiness = startup.deviceSetup.readiness;
          if (readiness == ShopDeviceReadiness.ready) {
            _readinessTimer?.cancel();
            _startSyncService(startup.deviceSetup.device.id);
            if (startup.bootstrap.isComplete || _continueWithLocalData) {
              return _buildCustomerList();
            }
          } else {
            _scheduleReadinessRefresh();
            return _buildDeviceWaiting(readiness);
          }
        }
        if (snapshot.hasData && snapshot.data!.bootstrap.isComplete) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return _buildIncomplete(
            error: snapshot.error,
            message: 'Shop data could not be imported.',
          );
        }
        if (snapshot.hasData) {
          return _buildIncomplete(
            message:
                snapshot.data!.bootstrap.message ??
                'Shop data import is not complete.',
          );
        }
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Preparing shop data on this device...'),
              ],
            ),
          ),
        );
      },
    );
  }

  void _startSyncService(String deviceId) {
    if (_syncService != null) return;
    _syncService = context.read<SyncServiceFactory>()(
      shopId: widget.accountId,
      deviceId: deviceId,
      isAdministrator: widget.isAdministrator,
    );
    unawaited(_syncService!.start());
    _accessPollTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => unawaited(_refreshShopAccess()),
    );
    unawaited(_refreshShopAccess());
  }

  Future<void> _refreshShopAccess() async {
    if (!mounted || _accessPollRunning) return;
    _accessPollRunning = true;
    try {
      final membershipRepository = context.read<MembershipRepository>();
      final snapshotStore = context.read<ShopSnapshotStore?>();
      final shopKeyManager = context.read<ShopKeyManager>();
      final shopAccessController = context.read<ShopAccessController>();
      final accessState = await membershipRepository.getMemberAccessState(
        widget.accountId,
      );
      if (!mounted) return;
      shopAccessController.updateState(accessState);
      if (accessState == ShopMemberAccessState.removalPending) {
        final syncService = _syncService;
        if (syncService != null && !syncService.currentStatus.isActive) {
          unawaited(syncService.syncNow());
        }
      } else if (accessState == ShopMemberAccessState.revoked &&
          !_revocationCleanupRunning) {
        _revocationCleanupRunning = true;
        try {
          await snapshotStore?.eraseShop(widget.accountId);
          await shopKeyManager.deleteShopDataKey(widget.accountId);
          if (mounted) widget.onAccessRevoked();
        } catch (error, stackTrace) {
          shopAccessController.reportCleanupError(error);
          AppLogger.error(
            operation: 'shop_access.erase_removed_shop',
            error: error,
            stackTrace: stackTrace,
          );
        } finally {
          _revocationCleanupRunning = false;
        }
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: 'shop_access.refresh',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _accessPollRunning = false;
    }
  }

  void _scheduleReadinessRefresh() {
    _readinessTimer ??= Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(_startBootstrap);
    });
  }

  Widget _buildDeviceWaiting(ShopDeviceReadiness readiness) {
    final message = switch (readiness) {
      ShopDeviceReadiness.ready => 'This device is ready to sync.',
      ShopDeviceReadiness.awaitingApproval =>
        'Waiting for the shop administrator to approve this device.',
      ShopDeviceReadiness.awaitingEncryptionKey =>
        'This device is approved. It will receive the shop encryption key automatically when an administrator device is online.',
      ShopDeviceReadiness.revoked =>
        'Access from this device was revoked. Ask the administrator for help.',
    };
    final canRecover =
        readiness == ShopDeviceReadiness.awaitingEncryptionKey &&
        widget.isAdministrator;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparing this device'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => context.read<AuthRepository>().signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sync_lock, size: 44),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => setState(_startBootstrap),
                icon: const Icon(Icons.refresh),
                label: const Text('Check again'),
              ),
              if (canRecover) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _confirmRecoverShopKey,
                  child: const Text('Recover my shop data'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerList() => CustomerListScreen(
    shopId: widget.accountId,
    isAdministrator: widget.isAdministrator,
    syncService: _syncService,
    onJoinShop: widget.onJoinShop,
    isOfflineStartup: _deviceSetup?.isOfflineReady ?? false,
  );

  Widget _buildIncomplete({Object? error, required String message}) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 40),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              if (error != null) ...[
                const SizedBox(height: 12),
                AsyncErrorView(error: error),
              ],
              const SizedBox(height: 12),
              const Text(
                'Continuing may show incomplete imported records. Choose this '
                'only if you need to access data already saved on this device.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _retry,
                child: const Text('Retry import'),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _continueWithLocalData = true);
                },
                child: const Text('Continue with local data'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
