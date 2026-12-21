# Backend security rollout

The Lambda handlers require a valid Supabase access token in `Authorization: Bearer <token>`.
User-triggered database operations use that token and RLS; Plaid access tokens are stored in
`plaid_item_secrets`, which is restricted to `service_role`.

Before deploying:

1. Rotate any Supabase service-role, Plaid, or API Gateway credentials exposed outside their
   intended secret store. Update local environment files without committing them.
2. Add the Supabase anon key as `SUPABASE_ANON_KEY` to each deployment environment.
3. Keep dev and production on separate Supabase projects. Review and apply the SQL migration in
   `supabase/migrations` to the dev project first. It copies metadata and Plaid tokens into the new
   tables, blocks client access to the legacy `bank_items` table, and replaces RLS policies on the
   listed user tables. It leaves `bank_items` in place so already-deployed handlers continue to
   work during rollout.
4. Deploy and test the `dev` stage before considering production. Do not use production accounts
   for cross-user isolation tests.
5. Remove the legacy `bank_items` table only in a later cleanup migration, after every deployed
   handler has been updated and verified.