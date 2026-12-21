DO $$
BEGIN
  IF to_regclass('public.bank_items') IS NULL THEN
    RAISE EXCEPTION 'Expected public.bank_items to exist';
  END IF;

  IF to_regclass('public.plaid_items') IS NULL THEN
    EXECUTE
      'CREATE TABLE public.plaid_items (LIKE public.bank_items INCLUDING ALL)';
  END IF;
END
$$;

ALTER TABLE public.plaid_items DROP COLUMN IF EXISTS access_token;

CREATE UNIQUE INDEX IF NOT EXISTS plaid_items_item_id_uidx
  ON public.plaid_items (item_id);

DO $$
DECLARE
  item_id_type text;
  user_id_type text;
BEGIN
  SELECT format_type(attribute.atttypid, attribute.atttypmod)
    INTO item_id_type
    FROM pg_attribute AS attribute
   WHERE attribute.attrelid = 'public.plaid_items'::regclass
     AND attribute.attname = 'item_id'
     AND NOT attribute.attisdropped;

  SELECT format_type(attribute.atttypid, attribute.atttypmod)
    INTO user_id_type
    FROM pg_attribute AS attribute
   WHERE attribute.attrelid = 'public.plaid_items'::regclass
     AND attribute.attname = 'user_id'
     AND NOT attribute.attisdropped;

  IF item_id_type IS NULL OR user_id_type IS NULL THEN
    RAISE EXCEPTION 'public.plaid_items must contain item_id and user_id columns';
  END IF;

  EXECUTE format(
    'CREATE TABLE IF NOT EXISTS public.plaid_item_secrets (
       item_id %s PRIMARY KEY REFERENCES public.plaid_items(item_id) ON DELETE CASCADE,
       user_id %s NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
       access_token text NOT NULL,
       created_at timestamptz NOT NULL DEFAULT now()
     )',
    item_id_type,
    user_id_type
  );
END
$$;

INSERT INTO public.plaid_items (item_id, user_id, institution_name, cursor)
SELECT item_id, user_id, institution_name, cursor
  FROM public.bank_items
ON CONFLICT (item_id) DO UPDATE
  SET user_id = EXCLUDED.user_id,
      institution_name = EXCLUDED.institution_name,
      cursor = EXCLUDED.cursor;

INSERT INTO public.plaid_item_secrets (item_id, user_id, access_token)
SELECT item_id, user_id, access_token
  FROM public.bank_items
 WHERE access_token IS NOT NULL
ON CONFLICT (item_id) DO UPDATE
  SET user_id = EXCLUDED.user_id,
      access_token = EXCLUDED.access_token;

ALTER TABLE public.plaid_item_secrets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.plaid_item_secrets FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON TABLE public.plaid_item_secrets TO service_role;

ALTER TABLE public.bank_items ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.bank_items FROM PUBLIC, anon, authenticated;

DO $$
DECLARE
  target_table text;
  existing_policy record;
  policy_table text;
BEGIN
  FOR existing_policy IN
    SELECT policyname
      FROM pg_policies
     WHERE schemaname = 'public'
       AND tablename = 'bank_items'
  LOOP
    EXECUTE format(
      'DROP POLICY %I ON public.bank_items',
      existing_policy.policyname
    );
  END LOOP;

  FOREACH target_table IN ARRAY ARRAY[
    'plaid_items',
    'accounts',
    'transactions',
    'budgets'
  ]
  LOOP
    IF to_regclass(format('public.%I', target_table)) IS NULL THEN
      IF target_table = 'budgets' THEN
        RAISE NOTICE 'Skipping missing public.budgets; add owner policies when it is created';
        CONTINUE;
      END IF;
      RAISE EXCEPTION 'Expected public.% to exist', target_table;
    END IF;

    IF NOT EXISTS (
      SELECT 1
        FROM information_schema.columns AS column_info
       WHERE column_info.table_schema = 'public'
         AND column_info.table_name = target_table
         AND column_info.column_name = 'user_id'
    ) THEN
      RAISE EXCEPTION 'public.% must contain a user_id column', target_table;
    END IF;

    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', target_table);
    EXECUTE format(
      'REVOKE ALL ON TABLE public.%I FROM PUBLIC, anon',
      target_table
    );
    EXECUTE format(
      'GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.%I TO authenticated',
      target_table
    );

    FOR existing_policy IN
      SELECT policyname
        FROM pg_policies
       WHERE schemaname = 'public'
         AND tablename = target_table
    LOOP
      EXECUTE format(
        'DROP POLICY %I ON public.%I',
        existing_policy.policyname,
        target_table
      );
    END LOOP;

    policy_table := target_table;
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR SELECT TO authenticated USING ((select auth.uid()) = user_id)',
      policy_table || '_owner_select',
      target_table
    );
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR INSERT TO authenticated WITH CHECK ((select auth.uid()) = user_id)',
      policy_table || '_owner_insert',
      target_table
    );
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR UPDATE TO authenticated USING ((select auth.uid()) = user_id) WITH CHECK ((select auth.uid()) = user_id)',
      policy_table || '_owner_update',
      target_table
    );
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR DELETE TO authenticated USING ((select auth.uid()) = user_id)',
      policy_table || '_owner_delete',
      target_table
    );
  END LOOP;
END
$$;

GRANT SELECT, UPDATE ON TABLE public.plaid_items TO service_role;
