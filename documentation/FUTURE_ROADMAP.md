# CampusCore — Future Roadmap
*Saved from session: December 2026*

---

## What Was Done This Session

### Database
- Added `duration_years` column to `departments` table
- Added all **56 LAUTECH departments** across 10 faculties/colleges
- Migration file: `database/migrations/006_add_department_duration_and_all_departments.sql`
- Applied to both local PostgreSQL and Supabase

### Department List (56 total)
| Faculty | Departments | Years |
|---|---|---|
| Agricultural Sciences (Iseyin) | Agricultural Economics, Agricultural Extension and Rural Development, Animal Nutrition and Biotechnology, Animal Production and Health, Crop and Environmental Protection, Crop Production & Soil Science | 5 |
| Renewable Natural Resources (Iseyin) | Fisheries & Aquaculture *(existing)*, Wildlife and Ecotourism Management *(existing)*, Forest Resource Management | 5 |
| Engineering and Technology | Agricultural Engineering, Chemical Engineering, Civil Engineering, Computer Engineering, Electronic and Electrical Engineering, Food Engineering, Mechanical Engineering | 5 |
| Pure and Applied Sciences | Biochemistry, Earth Sciences, Pure and Applied Biology, Pure and Applied Chemistry, Pure and Applied Mathematics, Pure and Applied Physics, Statistics, Science Laboratory Technology | 5 (SLT: 4) |
| Computing and Informatics | Computer Science, Cyber Security Science, Information Systems | 4 |
| Environmental Sciences | Architecture, Building, Estate Management, Fine and Applied Arts, Surveying and Geoinformatics, Urban and Regional Planning | 5 (Arch), 4 (rest) |
| Food and Consumer Sciences | Food Science, Nutrition and Dietetics, Consumer and Home Economics, Hospitality and Tourism | 4 |
| Management Sciences | Accounting, Business Management, Marketing, Transport Management | 4 |
| Arts and Social Sciences | Economics, English and Literary Studies, History and International Studies, Philosophy, Political Science, Psychology, Sociology, Library and Information Science, Mass Communication, Linguistics and Nigerian Languages | 4 |
| College of Health Sciences | Medicine and Surgery, Nursing Science, Medical Laboratory Science, Anatomy, Physiology | 6 (MBBS), 5 (Nursing, MLS), 4 (Anatomy, Physiology) |

### Backend Fixes
- Removed broken `universityId` column reference from `Department` entity
- Fixed `departments.service.ts` to filter by `universityName` instead of `universityId`
- Added `durationYears` to entity and DTO

### Admin Dashboard Fixes
- Fixed **logout loop** — Sign Out button was just navigating to `/` without clearing the token; now properly calls `signOut()` which clears Firebase session and SharedPreferences token
- Fixed **router rebuild loop** — replaced `Provider<GoRouter>` that recreated the router on every auth change with a `refreshListenable` bridge (`_AuthNotifierBridge`) that reuses the same router instance
- Fixed **departments not showing** — `DepartmentModel` was reading `json['university']` but API returns `universityName`

### Web App Fixes
- Fixed signup department dropdown — was filtering by `universityId` (which doesn't exist), now filters by `universityName=LAUTECH`
- Departments now load and display correctly on the signup page

---

## Stellar Integration — Current State

Stellar is used as a **blockchain proof layer** for academic contributions:

1. When a resource is approved, its SHA-256 fingerprint is anchored on **Stellar Testnet**
2. The transaction hash (`stellarTxHash`) and timestamp are saved on the resource record
3. Students can connect their own Stellar wallet address (`stellar_address` on users table)
4. If no wallet connected, the platform backend wallet is used as the anchor address
5. Reputation points are mirrored on-chain via `recordContribution`

**Currently runs on Testnet** — no real money involved.

---

## Monetisation Plan (Build When We Have More Users)

### Decision Made
- **Phase 1 (now):** Everything free — focus on users and content
- **Phase 2 (later):** Micropayments with Naira → XLM conversion

### How It Will Work
- Students pay in **Naira** via Paystack or Flutterwave
- Backend converts Naira payment to XLM and sends to uploader's Stellar wallet
- Uploaders withdraw via **Lobstr** or **Solar** wallet app (students never need to know what XLM is)
- Platform takes a percentage cut before conversion

### Payment Split (per download)
- 70% → uploader's Stellar wallet
- 20% → platform wallet (CampusCore revenue)
- 10% → moderator who approved the resource

### Why Bring-Your-Own-Wallet (Not Auto-Create)
- Auto-creating wallets means storing private keys → server compromise = all funds stolen
- CampusCore becomes a custodian of real money → regulatory/legal risk
- Students' own wallets are their responsibility — same as any banking app
- CampusCore only holds **one platform wallet** (its own)

### Checking Balance
- Student's Stellar address is public — balance fetched via Stellar Horizon API
- `GET https://horizon.stellar.org/accounts/{stellar_address}`
- No private key needed, no extra storage needed

### Premium Tier (Future)
| Tier | Access |
|---|---|
| Free | Browse, limited downloads/month, upload, Q&A, AI (limited) |
| Premium | Unlimited downloads, priority AI, upload analytics, early access to past questions |

Premium paid in Naira via Paystack. Revenue funds uploader payouts.

### What To Build When Ready
1. Paystack/Flutterwave integration for Naira payments
2. Stellar DEX or Coinqvest API for Naira → XLM conversion
3. Payout tracking — earnings dashboard per uploader, withdrawal requests
4. Wallet connection UI — simple screen to paste Stellar address (Lobstr QR code support)
5. Download counter per resource linked to payout calculation

---

## Courses (Not Added Yet)
- Departments are in — courses were intentionally deferred
- When ready: add courses for all 56 departments (100L–500L, 2 semesters each)
- Generator script exists at `database/generate_departments.py` as a starting point
- Seed file for Fisheries & Aquaculture already complete: `database/seed.sql`

---

## Next Steps When Returning
1. Add courses for all departments
2. Build Paystack integration when user base is established
3. Build wallet connection UI in mobile and web app
4. Switch Stellar from Testnet to Mainnet when going live with payments
5. Build premium tier subscription

---

*Source: lautech.edu.ng/undergraduate-programmes*
