import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/security/app_lock_controller.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.controller, required this.child});

  final AppLockController controller;
  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _busy = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_onControllerChanged);
    unawaited(_initialize());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _initialize() async {
    try {
      await widget.controller.load();
      if (!widget.controller.isEnabled) {
        if (mounted) {
          setState(() {
            _busy = false;
            _unlocked = true;
          });
        }
        return;
      }
      await _authenticate();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

  Future<void> _authenticate() async {
    if (_busy && widget.controller.isAuthenticating) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final authenticated = await widget.controller.authenticate();
      if (mounted) {
        setState(() {
          _unlocked = authenticated;
          _busy = false;
          if (!authenticated) _error = 'Authentication was cancelled.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _unlocked = false;
          _busy = false;
          _error = error;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.controller.isEnabled) return;
    if ((state == AppLifecycleState.inactive ||
            state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden) &&
        !widget.controller.isAuthenticating) {
      setState(() {
        _unlocked = false;
        _error = null;
      });
    } else if (state == AppLifecycleState.resumed && !_unlocked && !_busy) {
      unawaited(_authenticate());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.isLoaded || _busy) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!widget.controller.isEnabled || _unlocked) return widget.child;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 52),
                const SizedBox(height: 16),
                Text(
                  'Shop Khata is locked',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Unlock with your phone’s biometric or screen lock.',
                  textAlign: TextAlign.center,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _busy ? null : _authenticate,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Unlock'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
