# LabLink – Supabase Integration & Schema

This repository contains the initial Supabase configuration, database schema, and Flutter-side bootstrap code required to power LabLink. The goal is to provide a repeatable setup that provisions the database, enables Row Level Security (RLS), configures real-time streaming, and exposes a typed Supabase client inside the Flutter application.

## Contents

| Path | Purpose |
| --- | --- |
| `supabase/migrations/202311251205_lablink_schema.sql` | Full database schema, foreign keys, enum definitions, storage bucket policies, and RLS configuration. |
| `lib/` | Minimal Flutter application with Supabase client bootstrap, notification streaming demo, and storage helper utilities. |
| `.env.example` | Template for Supabase environment variables required by the Flutter runtime. |
| `README.md` | This file – explains how to wire everything together. |

## Prerequisites

1. [Supabase CLI](https://supabase.com/docs/guides/cli) `>=1.100.0`
2. Flutter SDK `>=3.13.0`
3. Access to a Supabase project (or the ability to create one)

## 1. Create / Link the Supabase project

```bash
# 1. Authenticate the CLI
supabase login

# 2. Initialize the local config (creates ./supabase/config.toml)
supabase init

# 3. Create or link to an existing project
supabase projects create lablink --db-password <secure-password>
# OR
supabase link --project-ref <your-project-ref>

# 4. Push the LabLink schema
supabase db push
```

> The `supabase db push` command will execute the migration located at `supabase/migrations/202311251205_lablink_schema.sql`, provisioning all tables, foreign keys, triggers, RLS policies, storage buckets, and real-time publications.

## 2. Configure environment variables

Copy the template and insert your project credentials (find them in the Supabase dashboard under **Project Settings → API**):

```bash
cp .env.example .env
```

Required variables:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY` (used for server-side scripts or CI)
- `ITEM_IMAGE_BUCKET` / `DOCUMENT_BUCKET` (defaults match the migration script)
- `SUPABASE_REDIRECT_HOSTNAME` (optional) – hostname portion of your deep link, e.g. `auth-callback` for `lablink://auth-callback`

## 3. Run the Flutter bootstrap app

```bash
flutter pub get
flutter run
```

The sample `LabLinkApp` does the following:

1. Loads Supabase credentials from `.env` (or `--dart-define`) via `AppEnvironment`.
2. Initializes the Supabase singleton (`SupabaseClientProvider`).
3. Demonstrates real-time notifications through `NotificationStreamService` – enter a user UUID to watch inserts/updates on `public.notifications` in real time.
4. Provides `StorageRepository` helpers for uploading item images and related documents to the configured Supabase Storage buckets.

Use this bootstrap as the foundation for the full LabLink Flutter client. Replace the demo UI with your production features while keeping the Supabase initialization layer intact.

## 4. Schema highlights

- **Tables**: users, departments, categories, items, stock_history, borrow_requests, issued_items, return_logs, damage_reports, maintenance_records, qr_codes, notifications.
- **Enums**: user roles, item status, borrow request status, issue status, stock event type, item condition, damage status, maintenance status, notification type.
- **Relationships**: All foreign keys are enforced with cascading behaviors where appropriate.
- **Triggers**: Automatic `updated_at` maintenance for mutable entities.
- **RLS Policies**: Role-aware access for Admin, Staff, Technician, and Student personas. Each table has granular policies that align with LabLink's access rules. Storage buckets also have RLS policies scoped per bucket.
- **Real-time**: `borrow_requests`, `issued_items`, `items`, `return_logs`, `stock_history`, and `notifications` are included in the `supabase_realtime` publication for streaming updates.
- **Storage**: Buckets `lablink-item-images` and `lablink-documents` are created with policies that allow Staff/Admin/Technician uploads, while reads are allowed for authenticated clients.

## 5. Storage uploads

Use the provided `StorageRepository` helper:

```dart
final storage = StorageRepository(SupabaseClientProvider.client);
await storage.uploadItemImage(
  itemId: itemId,
  fileName: 'multimeter.jpg',
  bytes: imageBytes,
  contentType: 'image/jpeg',
);
```

## 6. Next steps

- Replace the demo notification page with LabLink's actual UI.
- Extend the Supabase client layer with repositories for requests, inventory, and maintenance workflows.
- Add CI automation (`supabase db diff`, `flutter analyze`, etc.) once the full application exists in this repository.

---

With these building blocks in place, the Supabase backend is reproducible via migrations, the Flutter app can connect securely using environment variables, and real-time/storage features are ready for LabLink's core workflows.
