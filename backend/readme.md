# Backend setup and security

The Lambda handlers require a valid Supabase access token in `Authorization: Bearer <token>`.
User-triggered database operations use that token and RLS; Plaid access tokens are stored in
`plaid_item_secrets`, which is restricted to `service_role`.

## Local development

Use the local Supabase stack for development and the hosted Supabase project for production. Do not
deploy an AWS `dev` stage against the production database.

1. Start the local stack with `npx supabase start`. Its local API is at
   `http://127.0.0.1:55421`, Studio at `http://127.0.0.1:55423`, and PostgreSQL at
   `127.0.0.1:55422`.
2. Run the backend locally with `npm run offline:local`. The ignored
   `supabase/.env.local` contains local Supabase credentials. Add Plaid Sandbox credentials there
   only if testing Plaid flows.
3. `supabase db reset --no-seed` recreates only the local database from the checked-in migrations.
   The schema baseline was dumped without production rows.

The local database is not reachable by AWS Lambda. Use a separate hosted Supabase project before
creating a deployed AWS `dev` stage.

## Production rollout

Before deploying:

1. Rotate any Supabase service-role, Plaid, or API Gateway credentials exposed outside their
   intended secret store. Update local environment files without committing them.
2. Add the Supabase anon key as `SUPABASE_ANON_KEY` to each deployment environment.
3. The security migration copies existing `bank_items` metadata and Plaid tokens into the new
   tables, blocks client access to `bank_items`, and replaces RLS policies on listed user tables. It
   leaves `bank_items` in place so already-deployed handlers continue to work during rollout.
4. Do not run `supabase db push` against production until its migration history is reconciled. The
   production schema was applied outside the CLI, so the CLI currently reports the checked-in
   migrations as unapplied.
5. Remove the legacy `bank_items` table only in a later cleanup migration, after every deployed
   handler has been updated and verified.