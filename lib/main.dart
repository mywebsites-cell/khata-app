import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_dependencies.dart';
import 'screens/customer_list_screen.dart';
import 'screens/login_screen.dart';
import 'features/account/domain/shop_bootstrap_service.dart';
import 'features/authentication/domain/auth_identity.dart';
import 'features/authentication/domain/auth_repository.dart';
import 'features/authentication/domain/membership_repository.dart';
import 'features/authentication/domain/shop_membership.dart';
import 'features/synchronization/domain/device_identity_repository.dart';
import 'features/synchronization/domain/trusted_device_repository.dart';
import 'shared/widgets/async_error_view.dart';
import 'infrastructure/local_database/khata_database.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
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
        home: const _AuthGate(),
      ),
    );
  }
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
        return _MembershipGate(userId: user.id);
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _memberships = context.read<MembershipRepository>().listMyShops();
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

  @override
  Widget build(BuildContext context) {
    if (_selectedShopId != null) {
      return _ShopBootstrapGate(accountId: _selectedShopId!);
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
              setState(() => _selectedShopId = memberships.single.shopId);
            }
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (memberships.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Shop Khata')),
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
                  setState(() => _selectedShopId = membership.shopId);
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
  const _ShopBootstrapGate({required this.accountId});

  final String accountId;

  @override
  State<_ShopBootstrapGate> createState() => _ShopBootstrapGateState();
}

class _ShopBootstrapGateState extends State<_ShopBootstrapGate> {
  late Future<ShopBootstrapResult> _bootstrap;
  bool _continueWithLocalData = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _startBootstrap();
    }
  }

  @override
  void didUpdateWidget(covariant _ShopBootstrapGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountId != widget.accountId) {
      _continueWithLocalData = false;
      _startBootstrap();
    }
  }

  void _startBootstrap() {
    _bootstrap = _registerAndBootstrap();
  }

  Future<ShopBootstrapResult> _registerAndBootstrap() async {
    final deviceIdentity = context.read<DeviceIdentityRepository>();
    final trustedDevices = context.read<TrustedDeviceRepository>();
    final bootstrapService = context.read<ShopBootstrapService>();
    final identity = await deviceIdentity.loadOrCreateIdentity();
    await trustedDevices.register(
      shopId: widget.accountId,
      deviceId: identity.id,
      displayName: identity.displayName,
      platform: defaultTargetPlatform.name,
    );
    return bootstrapService.bootstrap(widget.accountId);
  }

  void _retry() {
    setState(_startBootstrap);
  }

  @override
  Widget build(BuildContext context) {
    if (_continueWithLocalData) {
      return CustomerListScreen(shopId: widget.accountId);
    }

    return FutureBuilder<ShopBootstrapResult>(
      future: _bootstrap,
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!.isComplete) {
          return CustomerListScreen(shopId: widget.accountId);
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
                snapshot.data!.message ?? 'Shop data import is not complete.',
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
