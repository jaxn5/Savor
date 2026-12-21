import type { APIGatewayProxyHandler } from 'aws-lambda';
import { Products } from 'plaid';
import {
  authenticateRequest,
  parseJsonObject,
  unauthorizedResponse,
} from '../services/auth.js';
import { plaidClient } from '../services/plaid.js';
import {
  createUserSupabaseClient,
  supabaseAdmin,
} from '../services/supabase.js';

export const handler: APIGatewayProxyHandler = async (event) => {
  let userSupabase: ReturnType<typeof createUserSupabaseClient> | null = null;
  let createdItemId: string | null = null;

  try {
    const authenticated = await authenticateRequest(event.headers);
    if (!authenticated) {
      return unauthorizedResponse();
    }
    userSupabase = authenticated.supabase;

    if ((process.env.PLAID_ENV || 'sandbox') !== 'sandbox') {
      return {
        statusCode: 403,
        body: JSON.stringify({ error: 'Sandbox linking is disabled' }),
      };
    }

    const body = event.body ? parseJsonObject(event.body) : {};
    if (!body) {
      return {
        statusCode: 400,
        body: JSON.stringify({ error: 'Invalid JSON request body' }),
      };
    }

    const institutionId =
      body.institutionId === undefined ? 'ins_109508' : body.institutionId;
    if (typeof institutionId !== 'string' || !institutionId.trim()) {
      return {
        statusCode: 400,
        body: JSON.stringify({ error: 'institutionId must be a non-empty string' }),
      };
    }

    const sandboxRes = await plaidClient.sandboxPublicTokenCreate({
      institution_id: institutionId.trim(),
      initial_products: [Products.Transactions],
    });

    const exchangeRes = await plaidClient.itemPublicTokenExchange({
      public_token: sandboxRes.data.public_token,
    });

    const { access_token, item_id } = exchangeRes.data;
    const { error: metadataError } = await authenticated.supabase
      .from('plaid_items')
      .insert({
        user_id: authenticated.userId,
        item_id,
        institution_name: 'Sandbox Test Bank',
      });
    if (metadataError) {
      throw metadataError;
    }
    createdItemId = item_id;

    const { error: secretError } = await supabaseAdmin
      .from('plaid_item_secrets')
      .insert({
        item_id,
        user_id: authenticated.userId,
        access_token,
      });
    if (secretError) {
      throw secretError;
    }

    return {
      statusCode: 200,
      body: JSON.stringify({ success: true, item_id }),
    };
  } catch (error) {
    if (userSupabase && createdItemId) {
      const { error: cleanupError } = await userSupabase
        .from('plaid_items')
        .delete()
        .eq('item_id', createdItemId);
      if (cleanupError) {
        console.error(
          'Failed to clean up sandbox Plaid item metadata',
          cleanupError.name,
        );
      }
    }

    console.error(
      'Sandbox Link failed',
      error instanceof Error ? error.name : 'Unknown error',
    );
    return {
      statusCode: 500,
      body: JSON.stringify({ error: 'Internal server error' }),
    };
  }
};
