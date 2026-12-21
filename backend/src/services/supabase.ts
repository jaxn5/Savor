import { createClient } from '@supabase/supabase-js';

function requiredEnvironmentVariable(name: string): string {
  const value = process.env[name];
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

const supabaseUrl = requiredEnvironmentVariable('SUPABASE_URL');
const supabaseAnonKey = requiredEnvironmentVariable('SUPABASE_ANON_KEY');
const supabaseServiceRoleKey = requiredEnvironmentVariable('SUPABASE_SERVICE_ROLE_KEY');
const authOptions = {
  auth: {
    autoRefreshToken: false,
    detectSessionInUrl: false,
    persistSession: false,
  },
};

export const supabaseAuth = createClient(supabaseUrl, supabaseAnonKey, authOptions);
export const supabaseAdmin = createClient(supabaseUrl, supabaseServiceRoleKey, authOptions);

export function createUserSupabaseClient(accessToken: string) {
  return createClient(supabaseUrl, supabaseAnonKey, {
    ...authOptions,
    global: {
      headers: {
        Authorization: `Bearer ${accessToken}`,
      },
    },
  });
}
