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
   (use `flutter devices` if the device ID changes).
   Sign up once in the app, then use that same shop account on the brothers'
   devices. Local email confirmation is disabled for development.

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
- Row-level security scopes data to the signed-in Supabase user. Brothers
  share records by signing in with the same account.
- Entry creation/deletion and balance updates run in database functions so
  each record and its balance change happen atomically.
- The `photos` bucket is public so customer and receipt images can be displayed
  by URL. Anyone with an image URL can view it; avoid uploading sensitive
  documents.
- WhatsApp reminders open a prefilled `wa.me` message for the user to send;
  WhatsApp does not send automatically.

## Architecture

Phase 1 keeps Supabase as the active data source while routing application
operations through feature repository contracts. SQLite, offline writes, and
peer-to-peer synchronization are not implemented yet.

- [Architecture overview](docs/architecture.md)
- [Current system map](docs/current-system-map.md)
- [Repository contracts](docs/repository-contracts.md)
- [Supabase dependencies](docs/supabase-dependencies.md)
- [Phase 1 completion report](docs/phase-1-completion-report.md)

## Deploy later

When ready, create a hosted Supabase project, link it with
`npx --yes supabase@latest link`, and push the migrations with
`npx --yes supabase@latest db push`. Use that project's URL and publishable
key for the deployed app. Never put a `service_role` or secret key in the
Flutter app.
