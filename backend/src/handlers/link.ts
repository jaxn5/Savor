import type { APIGatewayProxyHandler } from 'aws-lambda';
import { CountryCode, Products } from 'plaid';
import { authenticateRequest, parseJsonObject, unauthorizedResponse } from '../services/auth.js';
import { plaidClient } from '../services/plaid.js';
import {
  createUserSupabaseClient,
  supabaseAdmin,
} from '../services/supabase.js';

export const createLinkToken: APIGatewayProxyHandler = async (event) => {
  try {
    const authenticated = await authenticateRequest(event.headers);
    if (!authenticated) {
      return unauthorizedResponse();
    }

    const response = await plaidClient.linkTokenCreate({
      user: { client_user_id: authenticated.userId },
      client_name: 'Personal Finance Dashboard',
      products: [Products.Transactions],
      country_codes: [CountryCode.Us],
      language: 'en',
    });

    return {
      statusCode: 200,
      body: JSON.stringify({ link_token: response.data.link_token }),
    };
  } catch (error) {
    console.error(
      'Create link token failed',
      error instanceof Error ? error.name : 'Unknown error',
    );
    return {
      statusCode: 500,
      body: JSON.stringify({ error: 'Internal server error' }),
    };
  }
};

export const exchangePublicToken: APIGatewayProxyHandler = async (event) => {
  let userSupabase: ReturnType<typeof createUserSupabaseClient> | null = null;
  let createdItemId: string | null = null;

  try {
    const authenticated = await authenticateRequest(event.headers);
    if (!authenticated) {
      return unauthorizedResponse();
    }
    userSupabase = authenticated.supabase;

    const body = parseJsonObject(event.body);
    if (typeof body?.publicToken !== 'string' || !body.publicToken.trim()) {
      return {
        statusCode: 400,
        body: JSON.stringify({ error: 'publicToken is required' }),
      };
    }

    const institutionName =
      typeof body.institutionName === 'string' && body.institutionName.trim()
        ? body.institutionName.trim()
        : 'Connected Bank';

    const exchangeRes = await plaidClient.itemPublicTokenExchange({
      public_token: body.publicToken.trim(),
    });
    const { access_token, item_id } = exchangeRes.data;

    const { error: metadataError } = await authenticated.supabase
      .from('plaid_items')
      .insert({
        user_id: authenticated.userId,
        item_id,
        institution_name: institutionName,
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
          'Failed to clean up Plaid item metadata',
          cleanupError.name,
        );
      }
    }

    console.error(
      'Exchange public token failed',
      error instanceof Error ? error.name : 'Unknown error',
    );
    return {
      statusCode: 500,
      body: JSON.stringify({ error: 'Internal server error' }),
    };
  }
};
