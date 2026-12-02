import { Keypair, Networks } from '@stellar/stellar-sdk';

async function main() {
  const keypair = Keypair.random();
  const publicKey = keypair.publicKey();
  const secretKey = keypair.secret();

  console.log('=== Stellar Testnet Keypair ===');
  console.log('Public Key:', publicKey);
  console.log('Secret Key:', secretKey);
  console.log('');
  console.log('Funding via Friendbot...');

  const response = await fetch(`https://friendbot.stellar.org?addr=${publicKey}`);
  const result = await response.json() as any;

  if (result.id) {
    console.log('Funded successfully! Tx ID:', result.id);
  } else {
    console.error('Funding failed:', JSON.stringify(result));
  }

  console.log('');
  console.log('Add these to backend/.env:');
  console.log(`STELLAR_PUBLIC_KEY=${publicKey}`);
  console.log(`STELLAR_SECRET_KEY=${secretKey}`);
}

main().catch(console.error);
