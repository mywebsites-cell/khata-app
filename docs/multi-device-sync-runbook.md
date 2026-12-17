# Multi-device sync: implementation and test runbook

## Architecture

- Each brother signs in with an individual Supabase Auth account.
- The administrator creates a single-use, 24-hour invitation. The other
  account scans or pastes it to join the same shop.
- Each app installation has a distinct device identity and signing/agreement
  keys. The administrator approves new devices and wraps the shop data key to
  the approved device's public key.
- Customer, due/payment, shop-setting, and image changes are stored in the
  local SQLite event ledger. The peer protocol authenticates devices, encrypts
  event batches and attachment chunks end-to-end, retries unacknowledged
  changes, and exchanges missing events in both directions.
- Supabase coordinates membership, device status, public/wrapped keys, and
  WebRTC offer/answer/ICE signals. It does not durably store peer-synced
  business events.

## Staging setup

1. Apply `supabase/migrations/0006_device_onboarding.sql` to the staging
   project after migrations `0001`–`0005`.
2. Build the staging app with the staging Supabase URL and publishable key.
   Never place a service-role key in the app.
3. Use two Android devices (or an Android device and a supported second
   client) with distinct installations and working internet access.
4. Create an administrator account and shop on device A. The first
   administrator device is initialized as the shop's trusted key holder.
5. On device A, open **Shop Settings → Manage shop team and devices** and
   create an invitation. Keep the screen open or copy the invitation.
6. On device B, create/sign in to a separate account, choose **Join a Shop**,
   then scan the QR code or paste the invitation.
7. On device A, approve device B. The app sends the encrypted shop-key wrap.
   Device B waits for approval/key provisioning and retries setup automatically.
8. Keep both apps open. Use the sync icon to request a sync and check that it
   reports **Up to date** after each peer exchange.

## Required acceptance checks

- A customer created on either device appears on the other after sync.
- Customer edits and shop settings converge in both directions.
- Due and payment entries preserve their amounts, timestamps, order, and
  resulting customer balance.
- Customer photos and receipt images arrive intact and open on the other
  device.
- Repeating sync does not duplicate records or balance changes.
- A device with an unapproved or revoked identity cannot establish a new sync.
- If a device is offline, its changes remain in the local outbox and are
  delivered after both devices are online and the apps resume.
- Failed or rejected events remain unacknowledged and visible as a sync error;
  investigate the error rather than assuming records synced.

## Operating limits and recovery

- Peer sync requires both devices to be online at the same time and the app
  running in the foreground. Mobile operating systems may suspend the app in
  the background; there is no background delivery guarantee.
- The current WebRTC configuration uses public STUN servers but has no TURN
  relay. Some carrier, office, or symmetric-NAT networks will prevent a direct
  connection. A managed TURN provider and secure short-lived credentials are
  required before claiming connectivity across arbitrary networks.
- Supabase is not a durable event backup. If every device holding a shop's
  local event history or shop key is lost, the records cannot be recovered from
  Supabase. Preserve an approved device and test recovery before production.
- Revoking membership/device access blocks future authorized signaling and
  sync. It cannot remotely erase records or keys already copied to that
  device.
- Do not use real customer data until the migration is applied and the complete
  two-device acceptance checklist has passed on the target networks.
