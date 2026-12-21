import { createUserSupabaseClient, supabaseAuth } from './supabase.js';

type RequestHeaders = Record<string, string | undefined>;
type AccessTokenVerifier = (accessToken: string) => Promise<string | null>;

export type AuthenticatedRequest = {
  userId: string;
  supabase: ReturnType<typeof createUserSupabaseClient>;
};

export function extractBearerToken(headers: RequestHeaders): string | null {
  const authorization = Object.entries(headers)
    .find(([name]) => name.toLowerCase() === 'authorization')?.[1];
  const match = authorization?.match(/^Bearer\s+(\S+)$/i);
  return match?.[1] ?? null;
}

async function verifySupabaseAccessToken(accessToken: string): Promise<string | null> {
  const { data, error } = await supabaseAuth.auth.getUser(accessToken);
  if (error) {
    if (error.status === 401 || error.status === 403) {
      return null;
    }
    throw error;
  }

  return data.user?.id ?? null;
}

export async function authenticateRequest(
  headers: RequestHeaders,
  verifyAccessToken: AccessTokenVerifier = verifySupabaseAccessToken,
): Promise<AuthenticatedRequest | null> {
  const accessToken = extractBearerToken(headers);
  if (!accessToken) {
    return null;
  }

  const userId = await verifyAccessToken(accessToken);
  if (!userId) {
    return null;
  }

  return {
    userId,
    supabase: createUserSupabaseClient(accessToken),
  };
}

export function unauthorizedResponse() {
  return {
    statusCode: 401,
    body: JSON.stringify({ error: 'Unauthorized' }),
  };
}

export function parseJsonObject(body: string | null): Record<string, unknown> | null {
  if (!body) {
    return null;
  }

  try {
    const parsed: unknown = JSON.parse(body);
    if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) {
      return null;
    }
    return parsed as Record<string, unknown>;
  } catch {
    return null;
  }
}
