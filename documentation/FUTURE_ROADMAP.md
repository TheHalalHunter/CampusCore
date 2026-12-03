# CampusCore — Future Roadmap
*Saved: December 2026*

---

## Monetisation Plan

### Phase 1 (Now) — Free
Everything is free. Focus on getting users and building the content library.
Stellar anchoring runs silently in the background — no student interaction needed.

### Phase 2 (Later) — Micropayments
- Students pay in **Naira** via Paystack or Flutterwave
- Backend converts Naira to XLM and sends directly to the uploader's Stellar wallet
- Uploaders withdraw via **Lobstr** or **Solar** wallet app on their phone
- Students never need to know what XLM is — they just pay with their card or bank transfer

### Payment Split (per download)
| Recipient | Cut |
|---|---|
| Uploader | 70% |
| CampusCore platform | 20% |
| Moderator who approved the resource | 10% |

### Wallet Approach — Bring Your Own
- Students connect their own Stellar wallet (paste address in app)
- CampusCore never stores private keys — no custodial risk
- If a student's device is compromised, that's between them and their wallet app
- CampusCore only holds **one platform wallet** (its own)
- Balance is checked via public Stellar Horizon API — no private key needed

---

## Premium Tier

| Tier | What You Get |
|---|---|
| **Free** | Browse, limited downloads per month, upload, Q&A, AI (limited) |
| **Premium** | Unlimited downloads, priority AI, upload earnings analytics, early access to past questions |

- Premium paid in Naira via Paystack
- Revenue from premium also funds uploader payouts

---

## What To Build When Ready

1. **Paystack or Flutterwave** — Naira payment integration
2. **Naira → XLM conversion** — via Coinqvest or Stellar SDEX
3. **Payout tracking** — earnings dashboard per uploader, withdrawal requests
4. **Wallet connection UI** — simple screen in app to paste Stellar address (Lobstr QR support)
5. **Download paywall** — free up to X downloads/month, paid after
6. **Premium subscription screen** — plan selection, Paystack checkout
7. **Switch Stellar Testnet → Mainnet** when payments go live
