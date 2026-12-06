import type { APIGatewayProxyHandler } from 'aws-lambda';
import { plaidClient } from '../services/plaid.js';
import { supabase } from '../services/supabase.js';

export const handler: APIGatewayProxyHandler = async (event) => {
  try {
    const { userId } = JSON.parse(event.body || '{}');

    // Fetch all linked banks for this user
    const { data: items, error } = await supabase
      .from('bank_items')
      .select('*')
      .eq('user_id', userId);

    if (error) throw error;
    if (!items) throw new Error('No bank items found');

    for (const item of items) {
      // 1. Sync Account Balances
      const accountsRes = await plaidClient.accountsGet({
        access_token: item.access_token,
      });

      const accountRows = accountsRes.data.accounts.map((acc) => ({
        id: acc.account_id,
        item_id: item.item_id,
        user_id: userId,
        name: acc.name,
        mask: acc.mask,
        type: acc.type,
        subtype: acc.subtype,
        current_balance: acc.balances.current ?? 0,
        updated_at: new Date().toISOString(),
      }));

      const { error: accountError } = await supabase
        .from('accounts')
        .upsert(accountRows);
      if (accountError) throw accountError;

      // 2. Sync Transactions Incrementally via Cursor
      let cursor = item.cursor || undefined;
      let hasMore = true;

      while (hasMore) {
        const txRes = await plaidClient.transactionsSync({
          access_token: item.access_token,
          cursor,
        });

        const { added, modified, removed, next_cursor, has_more } = txRes.data;

        const upserts = [...added, ...modified].map((tx) => ({
          id: tx.transaction_id,
          account_id: tx.account_id,
          user_id: userId,
          amount: tx.amount,
          date: tx.date,
          name: tx.merchant_name || tx.name,
          category: tx.personal_finance_category?.primary || 'UNCATEGORIZED',
          pending: tx.pending,
        }));

        if (upserts.length > 0) {
          const { error: upsertError } = await supabase
            .from('transactions')
            .upsert(upserts);
          if (upsertError) throw upsertError;
        }

        if (removed.length > 0) {
          const removedIds = removed.map((r) => r.transaction_id);
          const { error: deleteError } = await supabase
            .from('transactions')
            .delete()
            .in('id', removedIds);
          if (deleteError) throw deleteError;
        }

        cursor = next_cursor;
        hasMore = has_more;
      }

      // Save latest cursor for next run
      const { error: cursorError } = await supabase
        .from('bank_items')
        .update({ cursor })
        .eq('item_id', item.item_id);
      if (cursorError) throw cursorError;
    }

    return {
      statusCode: 200,
      body: JSON.stringify({ success: true, syncedItems: items.length }),
    };
  } catch (err: any) {
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) };
  }
};