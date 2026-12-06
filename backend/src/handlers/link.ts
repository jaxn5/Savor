import type { APIGatewayProxyHandler } from 'aws-lambda';
import { CountryCode, Products } from 'plaid';
import { plaidClient } from '../services/plaid.js';
import { supabase } from '../services/supabase.js';

// 1. Called by iPhone before opening Plaid Link UI
export const createLinkToken: APIGatewayProxyHandler = async (event) => {
  try {
    const { userId } = JSON.parse(event.body || '{}');

    const response = await plaidClient.linkTokenCreate({
      user: { client_user_id: userId },
      client_name: 'Personal Finance Dashboard',
      products: [Products.Transactions],
      country_codes: [CountryCode.Us],
      language: 'en',
    });

    return {
      statusCode: 200,
      body: JSON.stringify({ link_token: response.data.link_token }),
    };
  } catch (err: any) {
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) };
  }
};

// 2. Called by iPhone after user finishes logging into their bank
export const exchangePublicToken: APIGatewayProxyHandler = async (event) => {
  try {
    const { userId, publicToken, institutionName } = JSON.parse(event.body || '{}');

    const exchangeRes = await plaidClient.itemPublicTokenExchange({
      public_token: publicToken,
    });

    const { access_token, item_id } = exchangeRes.data;

    const { error } = await supabase.from('bank_items').insert({
      user_id: userId,
      item_id,
      access_token,
      institution_name: institutionName || 'Connected Bank',
    });

    if (error) throw error;

    return {
      statusCode: 200,
      body: JSON.stringify({ success: true, item_id }),
    };
  } catch (err: any) {
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) };
  }
};