import type {
  APIGatewayProxyEvent,
  APIGatewayProxyResult,
  Handler,
} from 'aws-lambda';
import { plaidClient } from '../services/plaid.js';
import {
  authenticateRequest,
  parseJsonObject,
  unauthorizedResponse,
} from '../services/auth.js';
import { createUserSupabaseClient, supabaseAdmin } from '../services/supabase.js';

type ScheduledSyncEvent = { scheduled: true };
type SyncEvent = APIGatewayProxyEvent | ScheduledSyncEvent;
type PlaidItem = {
  item_id: string;
  user_id: string;
  cursor: string | null;
};
type PlaidItemSecret = {
  item_id: string;
  user_id: string;
  access_token: string;
};
type DatabaseClient = ReturnType<typeof createUserSupabaseClient>;

function isScheduledSyncEvent(event: SyncEvent): event is ScheduledSyncEvent {
  return !('httpMethod' in event) && event.scheduled === true;
}

async function syncItems(
  items: PlaidItem[],
  secrets: Map<string, PlaidItemSecret>,
  database: DatabaseClient,
): Promise<void> {
  for (const item of items) {
    const secret = secrets.get(item.item_id);
    if (!secret || secret.user_id !== item.user_id) {
      throw new Error(`Missing Plaid credentials for item ${item.item_id}`);
    }

    const accountsRes = await plaidClient.accountsGet({
      access_token: secret.access_token,
    });

    const accountRows = accountsRes.data.accounts.map((account) => ({
      id: account.account_id,
      item_id: item.item_id,
      user_id: item.user_id,
      name: account.name,
      mask: account.mask,
      type: account.type,
      subtype: account.subtype,
      current_balance: account.balances.current ?? 0,
      updated_at: new Date().toISOString(),
    }));

    if (accountRows.length > 0) {
      const { error: accountError } = await database
        .from('accounts')
        .upsert(accountRows);
      if (accountError) throw accountError;
    }

    let cursor = item.cursor || undefined;
    let hasMore = true;

    while (hasMore) {
      const txRes = await plaidClient.transactionsSync({
        access_token: secret.access_token,
        ...(cursor ? { cursor } : {}),
      });

      const { added, modified, removed, next_cursor, has_more } = txRes.data;
      const upserts = [...added, ...modified].map((transaction) => ({
        id: transaction.transaction_id,
        account_id: transaction.account_id,
        user_id: item.user_id,
        amount: transaction.amount,
        date: transaction.date,
        name: transaction.merchant_name || transaction.name,
        category:
          transaction.personal_finance_category?.primary || 'UNCATEGORIZED',
        pending: transaction.pending,
      }));

      if (upserts.length > 0) {
        const { error: upsertError } = await database
          .from('transactions')
          .upsert(upserts);
        if (upsertError) throw upsertError;
      }

      if (removed.length > 0) {
        const removedIds = removed.map((transaction) => transaction.transaction_id);
        const { error: deleteError } = await database
          .from('transactions')
          .delete()
          .in('id', removedIds)
          .eq('user_id', item.user_id);
        if (deleteError) throw deleteError;
      }

      cursor = next_cursor;
      hasMore = has_more;
    }

    const { error: cursorError } = await database
      .from('plaid_items')
      .update({ cursor })
      .eq('item_id', item.item_id)
      .eq('user_id', item.user_id);
    if (cursorError) throw cursorError;
  }
}

export const handler: Handler<SyncEvent, APIGatewayProxyResult> = async (event) => {
  const scheduled = isScheduledSyncEvent(event);
  if (!scheduled && !('httpMethod' in event)) {
    return {
      statusCode: 400,
      body: JSON.stringify({ error: 'Invalid sync event' }),
    };
  }

  let database: DatabaseClient = supabaseAdmin;
  let userId: string | undefined;
  let requestedItemId: string | undefined;

  try {
    if (!scheduled) {
      const authenticated = await authenticateRequest(event.headers);
      if (!authenticated) {
        return unauthorizedResponse();
      }
      database = authenticated.supabase;
      userId = authenticated.userId;

      const body = event.body ? parseJsonObject(event.body) : {};
      if (!body) {
        return {
          statusCode: 400,
          body: JSON.stringify({ error: 'Invalid JSON request body' }),
        };
      }
      if (body.itemId !== undefined) {
        if (typeof body.itemId !== 'string' || !body.itemId.trim()) {
          return {
            statusCode: 400,
            body: JSON.stringify({ error: 'itemId must be a non-empty string' }),
          };
        }
        requestedItemId = body.itemId.trim();
      }
    }

    let itemsQuery = database
      .from('plaid_items')
      .select('item_id,user_id,cursor');
    if (userId) {
      itemsQuery = itemsQuery.eq('user_id', userId);
    }
    if (requestedItemId) {
      itemsQuery = itemsQuery.eq('item_id', requestedItemId);
    }

    const { data: itemData, error: itemsError } = await itemsQuery;
    if (itemsError) throw itemsError;

    const items = (itemData ?? []) as PlaidItem[];
    if (requestedItemId && items.length === 0) {
      return {
        statusCode: 404,
        body: JSON.stringify({ error: 'Plaid item not found' }),
      };
    }
    if (items.length === 0) {
      return {
        statusCode: 200,
        body: JSON.stringify({ success: true, syncedItems: 0 }),
      };
    }

    const itemIds = items.map((item) => item.item_id);
    let secretsQuery = supabaseAdmin
      .from('plaid_item_secrets')
      .select('item_id,user_id,access_token')
      .in('item_id', itemIds);
    if (userId) {
      secretsQuery = secretsQuery.eq('user_id', userId);
    }

    const { data: secretData, error: secretsError } = await secretsQuery;
    if (secretsError) throw secretsError;

    const secrets = new Map(
      ((secretData ?? []) as PlaidItemSecret[]).map((secret) => [
        secret.item_id,
        secret,
      ]),
    );

    await syncItems(items, secrets, database);

    return {
      statusCode: 200,
      body: JSON.stringify({ success: true, syncedItems: items.length }),
    };
  } catch (error) {
    console.error(
      'Sync error',
      error instanceof Error ? error.name : 'Unknown error',
    );
    return {
      statusCode: 500,
      body: JSON.stringify({ error: 'Internal server error' }),
    };
  }
};
