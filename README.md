# Shop Khata

A Flutter dues ledger using Supabase (PostgreSQL, Auth, Storage, and Realtime).
The local Supabase stack runs in Docker and can later be deployed to a hosted
Supabase project without changing the app's data model.

## Run locally

1. Install and start Docker Desktop. VS Code's **Containers** view can monitor
   the Supabase containers.
2. From the project root, start the local backend:

   ```powershell
   npx --yes supabase@latest start
   ```

   The first start downloads the Supabase service images. The migration in
   `supabase/migrations/` is applied automatically. Open Supabase Studio at
   `http://127.0.0.1:54323`.
3. For the connected Android phone, forward the local API port over USB:

   ```powershell
   & "C:\Android\Sdk\platform-tools\adb.exe" reverse tcp:54321 tcp:54321
   ```

4. Run `npx --yes supabase@latest status` to view the local API URL and key.
   The app defaults in `lib/supabase_config.dart` target the local stack and
   use its public publishable key. Override with `SUPABASE_URL` and
   `SUPABASE_PUBLISHABLE_KEY` dart-defines when using another endpoint.
5. Run `flutter run -d RZ8T40J1HNP` for the connected SM A135F
   (use `flutter devices` if the device ID changes). Each brother uses an
   individual account; the shop administrator creates an invitation for the
   other account to join the same shop.

For an Android emulator, override the URL with
`--dart-define=SUPABASE_URL=http://10.0.2.2:54321`. For a physical phone on
the same Wi-Fi, use the computer's LAN IP and port `54321` instead of USB
port forwarding.

Stop the local services with `npx --yes supabase@latest stop`. This keeps local
database data; `supabase db reset` reapplies migrations but resets local data.

## Database and security

- [`supabase/migrations/0001_init.sql`](supabase/migrations/0001_init.sql)
  creates the tables, row-level security, atomic balance RPCs, Realtime setup,
  and the `photos` Storage bucket.
- Row-level security scopes membership, device approval, key exchange, and
  signaling to active shop members and approved devices.
- Entry creation/deletion and balance updates run in database functions so
  each record and its balance change happen atomically.
- Shop changes and attachment bytes are held in each device's local database
  and exchanged directly between approved devices using end-to-end encryption.
  Supabase coordinates invitations, membership, device trust, key wrapping,
  and WebRTC signaling; it is not the durable store for peer-synced changes.
- The legacy `photos` bucket is public so previously uploaded images can be
  imported by URL. Anyone with an image URL can view it; avoid uploading
  sensitive documents.
- WhatsApp reminders open a prefilled `wa.me` message for the user to send;
  WhatsApp does not send automatically.

## Architecture

The app uses a local SQLite ledger and an encrypted, peer-to-peer event
protocol. Devices retain offline changes and exchange them when approved peers
are both online with the app open. Android/iOS background delivery and a TURN
relay are not configured, so peers may need to be on a network that permits
direct WebRTC connections. See the [multi-device test and operations
guide](docs/multi-device-sync-runbook.md) before using staging.

- [Architecture overview](docs/architecture.md)
- [Current system map](docs/current-system-map.md)
- [Repository contracts](docs/repository-contracts.md)
- [Supabase dependencies](docs/supabase-dependencies.md)

## Staging and downloads

The staging coordination backend is the hosted Supabase project
`spqrzernyxnqjodfvcsw`. Migrations `0001` through `0005` have been applied;
apply `0006_device_onboarding.sql` before testing shop invitations and device
sync. Supabase provides authentication, membership, key exchange, and
Realtime signaling; the app does not need a separate Render service.

Migrations are applied automatically by the
[`deploy-supabase`](.github/workflows/deploy-supabase.yml) GitHub Actions
workflow whenever a file under `supabase/migrations/` is pushed to `main`.
Configure these repository secrets first (Settings → Secrets and variables →
Actions):

- `SUPABASE_ACCESS_TOKEN` — from Supabase Dashboard → Account → Access Tokens.
- `SUPABASE_DB_PASSWORD` — from Supabase Dashboard → Project Settings →
  Database → Database password.
- `SUPABASE_PROJECT_ID` — `spqrzernyxnqjodfvcsw`.

To apply migrations manually through the CLI, authenticate and link the
project, then push the migration folder:

```powershell
npx --yes supabase@latest login
npx --yes supabase@latest link --project-ref spqrzernyxnqjodfvcsw
npx --yes supabase@latest db push
```

For staging builds, provide the hosted project URL and its publishable key as
dart-defines. Never put a `service_role` or secret key in the Flutter app:

```powershell
flutter build apk --debug `
  --dart-define=SUPABASE_URL=https://spqrzernyxnqjodfvcsw.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=REPLACE_WITH_PUBLISHABLE_KEY
```

The public download page is in `download-site/public/`. Deploy it on Vercel
with `download-site` as the project root, framework preset `Other`, and output
directory `public`. The signed release APK is served from that page as
`khata.apk`. The APK includes both `arm64-v8a` and `armeabi-v7a`, so it works
on modern 64-bit phones and older 32-bit devices.

Release APKs are signed with `android/app/upload-keystore.jks` (alias
`upload`), wired through `android/key.properties`. Both files are gitignored.
**Back both up in a safe place** — losing the keystore means losing the ability
to publish updates to the same installed app. Build the universal release APK
with:

```powershell
flutter build apk --release `
  --dart-define=SUPABASE_URL=https://spqrzernyxnqjodfvcsw.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_SjkCjMbXY6Ht-tdZDL8Fgg_TNkslGSc
```
