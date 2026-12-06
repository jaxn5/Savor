import { Configuration, PlaidApi, PlaidEnvironments } from 'plaid';

const config = new Configuration({
  basePath: getPlaidBasePath(),
  baseOptions: {
    headers: {
      'PLAID-CLIENT-ID': process.env.PLAID_CLIENT_ID,
      'PLAID-SECRET': process.env.PLAID_SECRET,
    },
  },
});

export const plaidClient = new PlaidApi(config);

function getPlaidBasePath(): string {
  const environment = process.env.PLAID_ENV || 'sandbox';
  const basePath = PlaidEnvironments[environment];

  if (!basePath) {
    throw new Error(`Unsupported PLAID_ENV: ${environment}`);
  }

  return basePath;
}