import assert from 'node:assert/strict';
import test from 'node:test';

process.env.SUPABASE_URL = 'https://auth-tests.supabase.co';
process.env.SUPABASE_ANON_KEY = 'test-anon-key';
process.env.SUPABASE_SERVICE_ROLE_KEY = 'test-service-role-key';

const { authenticateRequest, extractBearerToken } = await import('./auth.js');

test('extracts a bearer token from a case-insensitive authorization header', () => {
  assert.equal(
    extractBearerToken({ aUtHoRiZaTiOn: 'Bearer signed.jwt.token' }),
    'signed.jwt.token',
  );
});

test('rejects missing or malformed authorization headers', () => {
  assert.equal(extractBearerToken({}), null);
  assert.equal(extractBearerToken({ authorization: 'Basic credentials' }), null);
});

test('uses only the identity returned by token verification', async () => {
  let verifiedToken: string | null = null;
  const authenticated = await authenticateRequest(
    { authorization: 'Bearer valid.jwt.token' },
    async (token) => {
      verifiedToken = token;
      return 'verified-user-id';
    },
  );

  assert.equal(verifiedToken, 'valid.jwt.token');
  assert.equal(authenticated?.userId, 'verified-user-id');
});

test('does not authenticate a token rejected by the verifier', async () => {
  const authenticated = await authenticateRequest(
    { authorization: 'Bearer invalid.jwt.token' },
    async () => null,
  );

  assert.equal(authenticated, null);
});
