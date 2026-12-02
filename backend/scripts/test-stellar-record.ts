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
  const txHash: string = result.hash;
  console.log('TX HASH:', txHash);

  // Direct verification by transaction hash (exact, no pagination)
  const direct = await server.transactions().transaction(txHash).call();
  console.log('VERIFY BY TX HASH:', !!direct && (direct as any).successful !== false);

  // Memo-scan verification with pagination
  const memo = resourceHash.substring(0, 28);
  let page = await server.transactions().forAccount(keypair.publicKey()).call();
  let found = false;
  let pages = 0;
  while (page && pages < 25) {
    if (page.records.some((t: any) => t.memo === memo)) { found = true; break; }
    const next = await page.next();
    if (!next || !next.records?.length) break;
    page = next; pages += 1;
  }
  console.log('VERIFY BY MEMO SCAN (paginated):', found);
}
main().catch((e) => {
  console.error('FAIL:', e?.response?.data?.extras?.result_codes ?? e?.message ?? e);
  process.exit(1);
});
