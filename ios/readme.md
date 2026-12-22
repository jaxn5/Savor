# iOS app

The app uses Supabase email/password authentication. The Supabase Swift SDK is added to the
`FinanceDashboard` Xcode target through Swift Package Manager.

## Local authentication setup

1. Start the local Supabase stack from `backend` with `npx supabase start`.
2. In `FinanceDashboard/Config/Supabase.xcconfig`, set:
   - `SUPABASE_URL` to the local Supabase API URL (`http://127.0.0.1:55421` by default).
   - `SUPABASE_PUBLISHABLE_KEY` to the local publishable/anon key.
3. Open `FinanceDashboard/FinanceDashboard.xcodeproj` and let Xcode resolve the Supabase package.
4. Build and run the `FinanceDashboard` scheme in an iPhone Simulator. Create an account with the
   sign-up control, then sign in. If email confirmation is enabled, confirm the email first and
   return to the app to sign in.

The publishable/anon key is intended for client apps and is restricted by RLS. Never put the
Supabase service-role key or Plaid credentials in this project. The auth UI currently supports
email/password sign-in, account creation, session restoration, and sign-out; password recovery and
email-link deep linking are not implemented yet.