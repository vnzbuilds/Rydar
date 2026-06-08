# Connect Supabase to RYDAR

RYDAR today stores **saved places locally** (`SharedPreferences`) and uses a **mock Sign In** when Supabase is not configured. Follow these steps to turn on **real cloud login + database**.

---

## 1. Create a Supabase project

1. Go to [supabase.com](https://supabase.com) and sign in.
2. **New project** → pick a name (e.g. `rydar`), password, region (Singapore is closest to PH).
3. Wait until the project finishes provisioning.

---

## 2. Enable Email auth

1. Dashboard → **Authentication** → **Providers** → **Email** → enable.
2. Choose one of these paths:

### Option A — Instant sign-up (easiest for testing)

1. **Authentication** → **Sign In / Providers** → **Email**.
2. Turn **off** “Confirm email”.
3. Sign-up works immediately in the app — no email link needed.

### Option B — Email confirmation that opens the app (no web server)

Supabase defaults to `http://localhost:3000` for confirmation links. RYDAR is a mobile app, so you must point redirects at the app:

1. **Authentication** → **URL Configuration**
2. Set **Site URL** to:

   ```
   com.rydar.rydar://login-callback
   ```

3. Under **Redirect URLs**, add the same URL (and optionally with a trailing slash):

   ```
   com.rydar.rydar://login-callback
   com.rydar.rydar://login-callback/
   ```

4. Save.

When the user taps **Confirm** in the email on their phone, Android opens RYDAR and completes sign-in automatically. The app already registers this deep link in `AndroidManifest.xml`.

5. (Optional later) Enable **Google** / **Apple** under Providers.

---

## 3. Create database tables

1. Dashboard → **SQL Editor** → **New query**.
2. Paste the contents of [`supabase/schema.sql`](../supabase/schema.sql).
3. Click **Run**.

This creates:

| Table | Purpose |
|-------|---------|
| `profiles` | User display name (linked to `auth.users`) |
| `saved_places` | Home, Work, custom places |
| `ride_activity` | Rides opened from Available Rides |

Row Level Security (RLS) ensures each user only reads/writes their own rows.

---

## 4. Get your API keys

1. Dashboard → **Project Settings** → **API**.
2. Copy:
   - **Project URL** → `SUPABASE_URL`
   - **anon public** key → `SUPABASE_ANON_KEY`

Never put the **service_role** key in the mobile app.

---

## 5. Pass keys into the Flutter app

### Option A — local JSON (recommended for phone builds)

1. Copy the example file:

   ```powershell
   copy env\supabase.example.json env\supabase.local.json
   ```

2. Edit `env/supabase.local.json` with your URL and anon key.

3. Build with the deploy script (it reads that file automatically):

   ```powershell
   powershell -File tools\run-android.ps1
   ```

### Option B — dart-define (CI / one-off)

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=eyJhbG...
```

---

## 6. Test login in the app

1. Open **Profile**.
2. Tap **Sign In** → bottom sheet opens.
3. **Create account** with email + password, or sign in.
4. You should see your name/email and **Sign Out**.

Check Supabase → **Authentication** → **Users** to confirm the account was created.

---

## 7. What’s wired vs. next steps

| Feature | Status |
|---------|--------|
| Supabase init at app start | Done |
| Email sign up / sign in / sign out | Done |
| Profile UI uses real auth when configured | Done |
| Saved places sync to `saved_places` table | Done (when signed in) |
| Ride history sync to `ride_activity` | **Next** — still in-memory |
| Google / Apple login | **Next** — enable in Supabase + add OAuth redirect URLs |
| Email confirm deep link | Done — `com.rydar.rydar://login-callback` |

---

## 8. Android deep links (email confirm + OAuth)

Redirect URL registered in the app and Supabase dashboard:

```
com.rydar.rydar://login-callback
```

Intent filter lives in `android/app/src/main/AndroidManifest.xml`. Email/password confirmation and future OAuth both use this URL.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Sign In does nothing / mock login | Keys missing — check `env/supabase.local.json` or dart-define |
| “Invalid API key” | Use **publishable** key, not service_role |
| Confirm email opens `localhost:3000` | Set **Site URL** + **Redirect URLs** to `com.rydar.rydar://login-callback` (see §2 Option B) |
| Confirm email does nothing | Open the link **on the same phone** where RYDAR is installed; rebuild after manifest changes |
| Prefer no email step | Disable **Confirm email** in Supabase (see §2 Option A) |
| App works offline without Supabase | Expected — cloud auth is optional until keys are set |

---

## Files in this repo

```
lib/core/config/supabase_config.dart      # reads SUPABASE_URL / SUPABASE_ANON_KEY
lib/data/services/supabase_bootstrap.dart # initializes client in main()
lib/data/services/auth_service.dart       # signUp / signIn / signOut
lib/state/auth_state.dart                 # Riverpod auth stream
lib/features/auth/supabase_login_sheet.dart
supabase/schema.sql                       # run once in SQL Editor
env/supabase.example.json                 # copy → supabase.local.json
```
