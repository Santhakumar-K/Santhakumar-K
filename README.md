# Phase 1 – Authentication Module

This project delivers the first phase of the authentication experience for the platform. It includes Supabase-backed authentication services, secure session handling, role-based routing, and UI screens for login, registration, and password recovery.

## Features

- **Supabase Auth integration** with signup, login, logout, password reset, and session restoration
- **Password policy enforcement** (minimum length, letter case, numeric and special characters)
- **Login throttling** to protect against brute-force attempts
- **Role-aware routing** that sends users to Admin, Staff, Student, or Technician dashboards
- **Secure local storage** utility for persisting sessions, remembered credentials, and role metadata
- **Dedicated UI screens** for login, registration, and password reset flows
- **User profile service** that keeps role/permission data in sync

## Getting started

1. Install dependencies

```bash
npm install
```

2. Configure Supabase credentials by copying `.env.example`

```bash
cp .env.example .env
```

Fill in the values for:

```
VITE_SUPABASE_URL=
VITE_SUPABASE_ANON_KEY=
VITE_SUPABASE_RESET_REDIRECT_URL=http://localhost:5173/password-reset
VITE_SECURE_STORAGE_SECRET=choose-a-secret
```

3. Run the development server

```bash
npm run dev
```

The application will be available at http://localhost:5173.

## Project structure

```
src/
├── App.tsx                # Router composition
├── context/AuthContext.tsx
├── services/              # Auth, profile, and session helpers
├── pages/                 # Login, Register, Reset, Dashboard, 404
├── utils/                 # Secure storage, password policy, rate limiter
├── constants/roles.ts     # Role definitions and routes
└── supabaseClient.ts      # Supabase client configuration
```

## Testing the flows

1. **Register** with a strong password to create a new account. The UI enforces policy rules and confirms password matching.
2. **Login** using email/password. The flow provides a remember-me option, error messaging, and per-email attempt throttling.
3. **Forgot password** triggers Supabase's reset email flow and enforces verification via email links.
4. **Role-based routing** redirects to the correct dashboard once Supabase returns the user's profile metadata.
5. **Logout** clears sessions, cached role data, and secure storage artifacts.

## Notes

- The Supabase client intentionally disables built-in persistence so that the custom secure storage handler controls token lifecycle.
- The token refresh scheduler runs every 60 seconds to keep sessions alive while the browser tab remains active.
- All sensitive values (session tokens, roles, remembered e-mail values) are funneled through the secure storage helper which wraps `localStorage` with lightweight obfuscation.
