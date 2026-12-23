import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/errors/app_error_presenter.dart';
import '../features/authentication/domain/invitation_repository.dart';
import '../features/authentication/domain/membership_repository.dart';
import '../features/authentication/domain/shop_invitation.dart';
import '../features/authentication/domain/shop_membership.dart';
import '../features/synchronization/domain/device_identity_repository.dart';
import '../features/synchronization/domain/key_exchange_repository.dart';
import '../features/synchronization/domain/shop_key_manager.dart';
import '../features/synchronization/domain/trusted_device.dart';
import '../features/synchronization/domain/trusted_device_repository.dart';
import '../features/synchronization/domain/sync_service.dart';
import '../features/synchronization/domain/sync_status.dart';

class ShopTeamScreen extends StatefulWidget {
  const ShopTeamScreen({
    super.key,
    required this.shopId,
    required this.isAdministrator,
    this.syncService,
  });

  final String shopId;
  final bool isAdministrator;
  final SyncService? syncService;

  @override
  State<ShopTeamScreen> createState() => _ShopTeamScreenState();
}

class _ShopTeamScreenState extends State<ShopTeamScreen> {
  List<TrustedDevice> _devices = const [];
  List<ShopMember> _members = const [];
  List<ShopInvitation> _invitations = const [];
  CreatedInvitation? _createdInvitation;
  String? _createdInvitationId;
  String? _currentDeviceId;
  String? _errorMessage;
  bool _loading = true;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final deviceIdentityRepository = context.read<DeviceIdentityRepository>();
    final trustedDeviceRepository = context.read<TrustedDeviceRepository>();
    final membershipRepository = context.read<MembershipRepository>();
    final invitationRepository = context.read<InvitationRepository>();
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final identity = await deviceIdentityRepository.loadOrCreateIdentity();
      final devices = widget.isAdministrator
          ? await trustedDeviceRepository.listDevices(widget.shopId)
          : const <TrustedDevice>[];
      final members = widget.isAdministrator
          ? await membershipRepository.listMembers(widget.shopId)
          : const <ShopMember>[];
      final invitations = widget.isAdministrator
          ? await invitationRepository.listInvitations(widget.shopId)
          : const <ShopInvitation>[];
      if (!mounted) return;
      setState(() {
        _currentDeviceId = identity.id;
        _devices = devices;
        _members = members;
        _invitations = invitations;
        if (_createdInvitation != null) {
          for (final invitation in invitations) {
            if (invitation.expiresAt.isAtSameMomentAs(
              _createdInvitation!.expiresAt,
            )) {
              _createdInvitationId = invitation.id;
              if (!invitation.isUsable) {
                _createdInvitation = null;
                _createdInvitationId = null;
              }
              break;
            }
          }
        }
      });
    } catch (error, stackTrace) {
      if (mounted) {
        setState(() {
          _errorMessage = AppErrorPresenter.messageFor(
            error,
            operation: 'shop_team.load',
            fallbackMessage: 'Unable to load shop members and devices.',
            stackTrace: stackTrace,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createInvitation() async {
    await _run(
      'invitations.create',
      'Unable to create an invitation.',
      () async {
        final invitation = await context
            .read<InvitationRepository>()
            .createInvitation(shopId: widget.shopId);
        if (!mounted) return;
        setState(() => _createdInvitation = invitation);
        await _load();
      },
    );
  }

  Future<void> _revokeInvitation(ShopInvitation invitation) async {
    await _run(
      'invitations.revoke',
      'Unable to revoke this invitation.',
      () async {
        await context.read<InvitationRepository>().revokeInvitation(
          shopId: widget.shopId,
          invitationId: invitation.id,
        );
        if (_createdInvitationId == invitation.id) {
          setState(() {
            _createdInvitation = null;
            _createdInvitationId = null;
          });
        }
        await _load();
      },
    );
  }

  Future<void> _approveDevice(TrustedDevice device) async {
    await _run('device.approve', 'Unable to approve this device.', () async {
      await context.read<TrustedDeviceRepository>().approve(
        deviceRegistrationId: device.registrationId,
      );
      await _sendShopKey(device);
      await _load();
    });
  }

  Future<void> _sendShopKey(TrustedDevice device) async {
    final keyManager = context.read<ShopKeyManager>();
    final keyExchangeRepository = context.read<KeyExchangeRepository>();
    if (!await keyManager.hasShopDataKey(widget.shopId)) {
      throw StateError(
        'This device does not have the shop encryption key. Use a previously approved administrator device.',
      );
    }

    final keys = await keyExchangeRepository.fetchDevicePublicKeys(
      shopId: widget.shopId,
      deviceId: device.deviceId,
    );
    if (keys == null) {
      throw StateError(
        'The device has not published its public keys. Ask its user to reopen the app and refresh.',
      );
    }
    final wrappedKey = await keyManager.wrapShopDataKey(
      shopId: widget.shopId,
      recipientX25519PublicKey: Uint8List.fromList(
        base64Decode(keys.x25519PublicKey),
      ),
    );
    await keyExchangeRepository.publishKeyWrap(
      shopId: widget.shopId,
      toDeviceId: device.deviceId,
      material: wrappedKey,
    );
  }

  Future<void> _revokeDevice(TrustedDevice device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revoke device access?'),
        content: Text(
          '${device.displayName ?? 'This device'} will no longer be able to sync this shop.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run('device.revoke', 'Unable to revoke this device.', () async {
      await context.read<TrustedDeviceRepository>().revoke(
        deviceRegistrationId: device.registrationId,
      );
      await _load();
    });
  }

  Future<void> _removeMember(ShopMember member) async {
    if (member.removalPending) {
      await _completeMemberRemoval(member);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request member removal?'),
        content: const Text(
          'Removal stays pending until every approved phone syncs its saved '
          'changes and the owner phone confirms the latest shop data. Keep '
          'their phones online and open. Synced records remain with the owner; '
          'the removed phone clears its local shop data the next time it '
          'reconnects.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Request removal'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(
      'memberships.request_removal',
      'Unable to request member removal.',
      () async {
        await context.read<MembershipRepository>().requestMemberRemoval(
          shopId: widget.shopId,
          userId: member.userId,
        );
        await _load();
      },
    );
  }

  Future<void> _completeMemberRemoval(ShopMember member) async {
    await _run(
      'memberships.finalize_removal',
      'Removal is waiting for all devices and the owner phone to sync.',
      () async {
        final membershipRepository = context.read<MembershipRepository>();
        await widget.syncService?.syncNow();
        if (!mounted) return;
        if (widget.syncService?.currentStatus.phase == SyncStatusPhase.error) {
          throw StateError(
            'Owner sync failed. Check the connection and try again.',
          );
        }
        await membershipRepository.finalizeMemberRemoval(
          shopId: widget.shopId,
          userId: member.userId,
        );
        await _load();
      },
    );
  }

  Future<void> _run(
    String operation,
    String fallback,
    Future<void> Function() action,
  ) async {
    if (_working) return;
    setState(() {
      _working = true;
      _errorMessage = null;
    });
    try {
      await action();
    } catch (error, stackTrace) {
      if (mounted) {
        setState(() {
          _errorMessage = AppErrorPresenter.messageFor(
            error,
            operation: operation,
            fallbackMessage: fallback,
            stackTrace: stackTrace,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Code copied to clipboard')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop team and devices'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading || _working ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_errorMessage != null)
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_errorMessage!),
                      ),
                    ),
                  if (widget.isAdministrator) ...[
                    Text(
                      'Members',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    for (final member in _members) _buildMemberTile(member),
                    const SizedBox(height: 16),
                    _buildInvitations(context),
                    const SizedBox(height: 16),
                  ] else ...[
                    const Card(
                      child: ListTile(
                        title: Text(
                          'Only shop administrators can manage devices.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'Devices',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (_devices.isEmpty)
                    const Card(
                      child: ListTile(title: Text('No registered devices')),
                    ),
                  for (final device in _devices) _buildDeviceTile(device),
                  const SizedBox(height: 16),
                  const Text(
                    'Shop records sync directly between approved devices while both devices are online and the app is open.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMemberTile(ShopMember member) {
    final status = switch (member.status) {
      ShopMembershipStatus.active => 'Active',
      ShopMembershipStatus.invited => 'Invited',
      ShopMembershipStatus.suspended => 'Suspended',
      ShopMembershipStatus.revoked => 'Revoked',
    };
    return Card(
      child: ListTile(
        leading: Icon(
          member.role == ShopMembershipRole.administrator
              ? Icons.admin_panel_settings_outlined
              : Icons.person_outline,
        ),
        title: Text(
          '${member.displayName ?? member.userId.substring(0, 8)} · ${member.role == ShopMembershipRole.administrator ? 'Administrator' : 'Member'}',
        ),
        subtitle: Text(
          member.removalPending
              ? 'Removal waiting for sync · Joined ${member.createdAt.toLocal()}'
              : '$status · Joined ${member.createdAt.toLocal()}',
        ),
        trailing:
            widget.isAdministrator &&
                member.role != ShopMembershipRole.administrator &&
                (member.status == ShopMembershipStatus.active ||
                    member.removalPending)
            ? IconButton(
                tooltip: member.removalPending
                    ? 'Sync and finish removal'
                    : 'Remove member',
                onPressed: _working ? null : () => _removeMember(member),
                icon: Icon(
                  member.removalPending
                      ? Icons.sync
                      : Icons.person_remove_outlined,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildInvitations(BuildContext context) {
    final payload = _createdInvitation?.payload;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Invite a brother', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'The invitation is single-use and expires after 24 hours. Share it only with the person joining this shop.',
        ),
        const SizedBox(height: 12),
        if (payload != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Enter this code',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _createdInvitation!.code,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () => _copyCode(_createdInvitation!.code),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy code'),
                  ),
                  const Divider(height: 24),
                  const Text('or scan this QR'),
                  const SizedBox(height: 8),
                  QrImageView(
                    data: payload.encode(),
                    version: QrVersions.auto,
                    size: 200,
                  ),
                  Text(
                    'Expires ${_createdInvitation!.expiresAt.toLocal()}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        FilledButton.icon(
          onPressed: _working ? null : _createInvitation,
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Create invitation'),
        ),
        if (_invitations.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Recent invitations',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final invitation in _invitations)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_invitationStatus(invitation.status)),
              subtitle: Text(
                [
                  if (invitation.code != null) 'Code ${invitation.code}',
                  'Expires ${invitation.expiresAt.toLocal()}',
                  '${invitation.usedCount}/${invitation.maxUses} uses',
                ].join(' · '),
              ),
              trailing: invitation.isUsable
                  ? IconButton(
                      tooltip: 'Revoke invitation',
                      onPressed: _working
                          ? null
                          : () => _revokeInvitation(invitation),
                      icon: const Icon(Icons.delete_outline),
                    )
                  : null,
            ),
        ],
      ],
    );
  }

  Widget _buildDeviceTile(TrustedDevice device) {
    final isCurrent = device.deviceId == _currentDeviceId;
    final status = switch (device.status) {
      TrustedDeviceStatus.pending => 'Waiting for administrator approval',
      TrustedDeviceStatus.approved => 'Approved',
      TrustedDeviceStatus.revoked => 'Revoked',
    };
    return Card(
      child: ListTile(
        leading: Icon(isCurrent ? Icons.phone_android : Icons.devices),
        title: Text(
          '${device.displayName ?? device.platform ?? 'Shop device'}${isCurrent ? ' (this device)' : ''}',
        ),
        subtitle: Text('$status · Last seen ${_lastSeen(device.lastSeenAt)}'),
        isThreeLine: true,
        trailing: widget.isAdministrator && !isCurrent
            ? PopupMenuButton<String>(
                enabled: !_working,
                onSelected: (action) {
                  if (action == 'approve') _approveDevice(device);
                  if (action == 'send_key') {
                    _run(
                      'key_exchange.publish_wrap',
                      'Unable to share the shop encryption key.',
                      () => _sendShopKey(device),
                    );
                  }
                  if (action == 'revoke') _revokeDevice(device);
                },
                itemBuilder: (context) => [
                  if (device.status == TrustedDeviceStatus.pending)
                    const PopupMenuItem(
                      value: 'approve',
                      child: Text('Approve and share key'),
                    ),
                  if (device.status == TrustedDeviceStatus.approved)
                    const PopupMenuItem(
                      value: 'send_key',
                      child: Text('Re-send encryption key'),
                    ),
                  if (device.status != TrustedDeviceStatus.revoked)
                    const PopupMenuItem(
                      value: 'revoke',
                      child: Text('Revoke access'),
                    ),
                ],
              )
            : null,
      ),
    );
  }

  static String _invitationStatus(ShopInvitationStatus status) =>
      switch (status) {
        ShopInvitationStatus.pending => 'Pending',
        ShopInvitationStatus.revoked => 'Revoked',
        ShopInvitationStatus.used => 'Used',
        ShopInvitationStatus.expired => 'Expired',
      };

  static String _lastSeen(DateTime? value) =>
      value == null ? 'not yet' : value.toLocal().toString();
}
