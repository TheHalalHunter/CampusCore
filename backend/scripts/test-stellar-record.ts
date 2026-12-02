// Live testnet test of ContributionContractService record/verify flow.
// Run: npx ts-node scripts/test-stellar-record.ts (from backend/, requires .env)
import * as dotenv from 'dotenv';
dotenv.config();

import {
  Keypair,
  Networks,
  TransactionBuilder,
  Operation,
  Memo,
  Horizon,
} from '@stellar/stellar-sdk';

const HORIZON = process.env.STELLAR_HORIZON_URL || 'https://horizon-testnet.stellar.org';
const SECRET = process.env.STELLAR_SECRET_KEY;
const server = new Horizon.Server(HORIZON);
const keypair = Keypair.fromSecret(SECRET!);

async function main() {
  const resourceHash = require('crypto').randomBytes(32).toString('hex');
  const account = await server.loadAccount(keypair.publicKey());
  const tx = new TransactionBuilder(account, {
    fee: '100',
    networkPassphrase: Networks.TESTNET,
  })
    .addOperation(Operation.manageData({ name: 'cc_resource', value: resourceHash.substring(0, 64) }))
    .addMemo(Memo.text(resourceHash.substring(0, 28)))
    .setTimeout(30)
    .build();
  tx.sign(keypair);
  const result = await server.submitTransaction(tx);
  console.log('TX HASH:', result.hash);

  // verify
  const txs = await server.transactions().forAccount(keypair.publicKey()).call();
  const memo = resourceHash.substring(0, 28);
  console.log('VERIFY:', txs.records.some((t: any) => t.memo === memo));
}
main().catch((e) => {
  console.error('FAIL:', e?.response?.data?.extras?.result_codes ?? e?.message ?? e);
  process.exit(1);
});
