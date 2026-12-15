# Supabase Dependencies

Phases 2 and 3 keep Supabase Auth and use the authenticated client for compatibility bootstrap. Operational reads/writes after bootstrap are local in this intermediate release. No Supabase migration, RLS policy, bucket, credential, or production record was changed.

| Supabase capability | Current use | Phase status |
|---|---|---|
| Supabase Auth | Email/password sign-up/sign-in, persisted session observation, sign-out. | Active authentication. |
| PostgreSQL / PostgREST | `shops`, `customers`, `entries` reads through `SupabaseShopBootstrapRemoteDataSource`. | Temporary compatibility import source; no normal CRUD calls are made from active local repositories. Imported data is represented locally by a baseline marker, not fabricated events. |
| PostgreSQL functions | Existing `record_entry` and `delete_entry` functions remain in the schema and legacy Supabase adapters. | Not used by active Phase 2 transaction repository; retained for compatibility. |
| RLS and grants | Existing remote access rules are relied on during authenticated bootstrap. Requests also filter by account ID. | Server policy definitions/deployed state were not changed or live-tested. |
| Supabase Realtime | No active operational repository subscribes to Realtime in Phase 2. | Disabled for current data flow; not a durable offline/P2P sync solution. |
| Supabase Storage | Bootstrap downloads existing attachments from the `photos` bucket. | Temporary compatibility source; new images are saved as private local files. |
| Client configuration | `lib/supabase_config.dart` and `main.dart` initialize the Supabase client. | Required for authentication and remote bootstrap. |

## Code boundaries

- `lib/main.dart`: initializes Supabase Auth/client and the local database.
- `lib/app/app_dependencies.dart`: binds Auth to Supabase, feature repositories to local implementations, and bootstrap to the remote data-source adapter.
- `lib/infrastructure/supabase/supabase_shop_bootstrap_remote_data_source.dart`: authenticated remote shop/customer/entry reads and attachment download.
- `lib/infrastructure/supabase/repositories/`: prior Supabase CRUD repositories remain in source but are not the active operational bindings.
- `lib/infrastructure/local_database/`: active SQLite repositories and private local attachment files.

## Local configuration findings (unchanged)

- `supabase/config.jsonc` sets `api.enabled` to `false` although this application relies on the Supabase API.
- It enables seeding using `./seed.sql`; that file was not present in the inspected project.
- It configures local API TLS as disabled.
- `lib/supabase_config.dart` defaults to loopback HTTP. A real device needs a reachable endpoint or forwarding documented in `README.md`.

These configuration findings were not changed. No live Supabase credentials were inspected or printed, and no production connection/migration was attempted.

## Phase 3 boundary

Supabase PostgreSQL remains the remote bootstrap source, while the app keeps local operational records and a local event ledger. The outbox is not connected to Supabase Realtime, a relay or peer transport. No operational event is uploaded or reconciled by Phase 3. Do not remove server data or release this as a multi-device replacement until identity, encryption, anti-entropy/transport, conflict reconciliation, integrity verification and a separately authorized Phase 7 cutover are implemented and tested.
