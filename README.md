# Inventory Manager - Phase 1

This repository bootstraps the Inventory Manager Flutter application with a Supabase backend. Phase 1 focuses on project scaffolding, secure configuration, and schema verification utilities.

## Tech stack

- **Flutter** (Material 3, Riverpod for state management)
- **Supabase** (Database, Auth, Storage)
- Utility packages already included: `supabase_flutter`, `flutter_riverpod`, `qr_code_scanner`, `qr_flutter`, `http`, `image_picker`, and `image`.

## Project structure

```
lib/
 ├─ config/        # Compile-time environment values
 ├─ models/        # Data classes (health checks, schema results, etc.)
 ├─ providers/     # Riverpod providers
 ├─ screens/       # Feature screens (currently Home dashboard)
 ├─ services/      # Supabase integration + validation logic
 └─ widgets/       # Reusable UI components (status cards, indicators)
```

Additional assets:

- `env/.env.example` – template for local secrets
- `supabase/schema.sql` – canonical schema for Supabase

## Configuring Supabase credentials

Flutter supports loading compile-time environment variables from a file. Copy the example file and update it with your Supabase project values:

```bash
cp env/.env.example env/.env
# Edit env/.env to include your SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY
```

When running or building the app, pass the env file through `--dart-define-from-file`:

```bash
flutter run --dart-define-from-file=env/.env
# or
flutter build apk --dart-define-from-file=env/.env
```

The optional `SUPABASE_SERVICE_ROLE_KEY` is surfaced through `SupabaseService.serviceRoleKey` for background/admin tooling but is never transmitted by the client by default.

The app will display a helpful error state if Supabase credentials are missing or invalid. Credentials remain outside of version control because `env/.env` is git-ignored.

## Database schema

The required tables (users, departments, categories, items, audit_logs) are declared in `supabase/schema.sql`. Apply them with the Supabase CLI or SQL editor:

```bash
supabase db push --file supabase/schema.sql
# or paste the contents into the SQL editor in the Supabase dashboard
```

The schema includes UUID primary keys, foreign-key relationships, sensible defaults, and timestamp columns to satisfy the inventory requirements outlined in the ticket.

## Health checks & validation

`SupabaseService` encapsulates:

- client initialization with credential safety checks
- connectivity probing against the `users` table
- schema validation for every required table

The Home dashboard (`lib/screens/home_screen.dart`) surfaces this information in dedicated status cards so you can visually confirm both connectivity and schema alignment immediately after configuring Supabase.

### Automated tests

Run the test suite to exercise the connection + schema validation logic with fakes:

```bash
flutter test
```

`test/services/supabase_service_test.dart` ensures that Supabase health reporting behaves as expected for success, missing tables, and connectivity failures.

## Next steps

With the foundation in place you can now:

- Implement authentication/storage flows by consuming the initialized Supabase client
- Build QR code generation & scanning experiences using the included dependencies
- Expand Riverpod providers for domain-specific state

Happy building!
