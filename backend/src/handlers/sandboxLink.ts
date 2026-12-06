import type { APIGatewayProxyHandler } from 'aws-lambda';
import { Products } from 'plaid';
import { plaidClient } from '../services/plaid.js';
import { supabase } from '../services/supabase.js';

export const handler: APIGatewayProxyHandler = async (event) => {
  try {
    const { userId, institutionId = 'ins_109508' } = JSON.parse(event.body || '{}');

    // 1. Sandbox-only: Create a public_token without needing iOS Plaid Link UI
    const sandboxRes = await plaidClient.sandboxPublicTokenCreate({
      institution_id: institutionId,
      initial_products: [Products.Transactions],
    });

    // 2. Standard Flow: Exchange public_token for permanent access_token
    const exchangeRes = await plaidClient.itemPublicTokenExchange({
      public_token: sandboxRes.data.public_token,
    });

    const { access_token, item_id } = exchangeRes.data;

    // 3. Save connection to Supabase
    const { error } = await supabase.from('bank_items').insert({
      user_id: userId,
      item_id,
      access_token,
      institution_name: 'Sandbox Test Bank',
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