# CampusCore

**Learn. Connect. Achieve.**

CampusCore is an academic platform built for Nigerian university students. Phase 1 pilot targets the Fisheries & Aquaculture Department at LAUTECH. The platform is designed to scale to all LAUTECH departments and then to every Nigerian university.

---

## Live URLs

| Service | URL |
|---------|-----|
| Student Web App | https://campuscore-5658f.web.app |
| Admin Dashboard | https://campuscore-admin.web.app |
| Backend API | https://campuscore-bfrq.onrender.com/api/v1 |
| API Docs (Swagger) | https://campuscore-bfrq.onrender.com/api/docs |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Mobile App | Flutter (Android-first) |
| Web App | Flutter Web |
| Admin Dashboard | Flutter Web |
| Backend API | NestJS (Node.js + TypeScript) |
| Database | PostgreSQL 15, hosted on Supabase |
| Auth | Firebase Authentication |
| File Storage | Supabase Storage |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| Email | Brevo HTTP API (300 emails/day free) |
| AI Assistant | Groq (OpenAI-compatible API) |
| Blockchain | Stellar / Soroban smart contracts (reputation + badges) |
| State Management | Riverpod (Flutter) |
| Navigation | GoRouter (Flutter) |
| HTTP Client | Dio (Flutter) |
| Local Storage | Hive + SharedPreferences (Flutter) |
| Backend Hosting | Render |
| Web/Admin Hosting | Firebase Hosting |
| Monitoring | UptimeRobot |
| Security Alerts | Telegram Bot |

---

## Prerequisites

- **Flutter SDK 3.x** — verify with `flutter --version`
- **Node.js 18+** — verify with `node --version`
- **Git**
- **Firebase CLI** — `npm install -g firebase-tools`
- **A PostgreSQL client** (optional, for direct DB inspection — e.g. psql, TablePlus, DBeaver)

---

## Local Development Setup

### Backend

```bash
cd backend
npm install
cp .env.example .env
# Edit .env and fill in all required values (see Environment Variables section below)
npm run start:dev
# API available at http://localhost:3000/api/v1
# Swagger docs at http://localhost:3000/api/docs
```

### Web App

```bash
cd web_app
flutter pub get
flutter run -d chrome
```

### Mobile App

```bash
cd mobile_app
flutter pub get
# Connect an Android device or start an emulator first
flutter run
```

### Admin Dashboard

```bash
cd admin_dashboard
flutter pub get
flutter run -d chrome
```

---

## Environment Variables

All variables are templated in `backend/.env.example`. Copy it to `backend/.env` and fill in every value before running locally. For production, set these in Render Dashboard → your service → **Environment**.

| Variable | Description | Where to get it |
|----------|-------------|----------------|
| `NODE_ENV` | `development` or `production` | Set manually |
| `PORT` | Port the API listens on (default 3000) | Set manually |
| `APP_URL` | Full URL of the backend | Set manually |
| `CORS_ORIGINS` | Comma-separated allowed origins | Set to your deployed URLs |
| `JWT_SECRET` | Secret for signing access tokens | Generate a random 64-char string |
| `JWT_EXPIRES_IN` | Access token TTL (e.g. `7d`) | Set manually |
| `JWT_REFRESH_SECRET` | Secret for refresh tokens | Generate a random 64-char string |
| `JWT_REFRESH_EXPIRES_IN` | Refresh token TTL (e.g. `30d`) | Set manually |
| `REFRESH_TOKEN_SECRET` | Alias for refresh secret | Same as `JWT_REFRESH_SECRET` |
| `REFRESH_TOKEN_EXPIRY` | Refresh expiry | Same as `JWT_REFRESH_EXPIRES_IN` |
| `EMAIL_VERIFICATION_SECRET` | Secret for email verification tokens | Generate a random 64-char string |
| `SMTP_HOST` | SMTP server hostname | Your email provider |
| `SMTP_PORT` | SMTP port (587 for TLS) | Your email provider |
| `SMTP_USER` | SMTP username/email | Your email provider |
| `SMTP_PASS` | SMTP password or app password | Your email provider |
| `SMTP_FROM` | From address shown in emails | Set manually |
| `BREVO_API_KEY` | Brevo HTTP email API key | console.brevo.com → API Keys |
| `DB_HOST` | PostgreSQL host | Supabase project → Settings → Database |
| `DB_PORT` | PostgreSQL port (5432) | Supabase project → Settings → Database |
| `DB_USERNAME` | PostgreSQL username | Supabase project → Settings → Database |
| `DB_PASSWORD` | PostgreSQL password | Supabase project → Settings → Database |
| `DB_NAME` | PostgreSQL database name | Supabase project → Settings → Database |
| `FIREBASE_PROJECT_ID` | Firebase project ID | Firebase Console → Project Settings |
| `FIREBASE_PRIVATE_KEY` | Firebase service account private key | Firebase Console → Service Accounts → Generate key |
| `FIREBASE_CLIENT_EMAIL` | Firebase service account email | Firebase Console → Service Accounts |
| `FIREBASE_STORAGE_BUCKET` | Firebase Storage bucket name | Firebase Console → Storage |
| `OPENAI_API_KEY` | AI provider API key (Groq) | console.groq.com → API Keys |
| `OPENAI_MODEL` | Model name (e.g. `openai/gpt-oss-20b`) | Your AI provider |
| `OPENAI_BASE_URL` | AI provider base URL — Groq: `https://api.groq.com/openai/v1` | Your AI provider |
| `STELLAR_NETWORK` | `testnet` or `mainnet` | Set manually |
| `STELLAR_SECRET_KEY` | Funded Testnet keypair secret (anchor account) | `npx ts-node backend/scripts/generate-stellar-keypair.ts`, then fund via https://friendbot.stellar.org?addr=&lt;publicKey&gt; |
| `STELLAR_PUBLIC_KEY` | Public key matching `STELLAR_SECRET_KEY` | From the same keypair |
| `STELLAR_HORIZON_URL` | Horizon instance used for anchoring/verification | `https://horizon-testnet.stellar.org` |
| `THROTTLE_TTL` | Rate-limit window in seconds (default 60) | Set manually |
| `THROTTLE_LIMIT` | Max requests per window (default 100) | Set manually |
| `TELEGRAM_BOT_TOKEN` | Telegram bot token for security alerts | @BotFather on Telegram |
| `TELEGRAM_CHAT_ID` | Telegram chat/user ID to receive alerts | Use @userinfobot on Telegram |

---

## Deployment

### Backend (Render — auto-deploys on push to main)

```bash
git push origin main
# Render detects the push and redeploys automatically
# Check https://dashboard.render.com for build logs
```

### Web App & Admin Dashboard (Firebase Hosting)

```bash
# Web app
cd web_app
flutter build web --release
firebase deploy --only hosting:campuscore-web

# Admin dashboard
cd admin_dashboard
flutter build web --release
firebase deploy --only hosting:campuscore-admin
```

### Mobile App (Android APK)

```bash
cd mobile_app
flutter build apk --release
# Output: mobile_app/build/app/outputs/flutter-apk/app-release.apk
```

---

## Third-Party Services

| Service | Purpose | Free Tier | Dashboard |
|---------|---------|-----------|----------|
| **Firebase** | Auth, Hosting, FCM push notifications | Generous free tier (Spark plan) | https://console.firebase.google.com |
| **Supabase** | PostgreSQL database + file storage | 500 MB DB, 1 GB storage free | https://supabase.com/dashboard |
| **Render** | Backend (NestJS) hosting | 750 hrs/month free (spins down after inactivity) | https://dashboard.render.com |
| **Brevo** | Transactional email (verification, welcome) | 300 emails/day free | https://app.brevo.com |
| **Groq** | AI assistant (OpenAI-compatible API) | Free tier with rate limits | https://console.groq.com |
| **Stellar / Soroban** | Blockchain reputation + badge contracts | Free on testnet | https://stellar.expert |
| **UptimeRobot** | Uptime monitoring + keep-alive pings | 50 monitors free | https://uptimerobot.com |
| **Telegram Bot** | Security attack alerts sent to admin | Free | https://t.me/BotFather |
| **GitHub** | Source code hosting | Free for public/private repos | https://github.com/TheHalalHunter/CampusCore |

> **Note:** Keep the Telegram bot token and chat ID private — do not commit them to source code. Store them only in environment variables or a password manager.

---

## Database Backup & Restore

### Backup (Supabase)

1. Go to https://supabase.com/dashboard → your project → **Database** → **Backups**
2. Supabase takes automatic daily backups on the free tier (last 7 days on Pro plan).
3. For a manual dump:

```bash
pg_dump "postgresql://postgres:<password>@<host>:5432/postgres" > backup_$(date +%Y%m%d).sql
```

Connection details: Supabase Dashboard → Project Settings → Database → Connection string.

### Restore

```bash
psql "postgresql://postgres:<password>@<host>:5432/postgres" < backup_20250101.sql
```

### Re-run schema from scratch

```bash
psql "postgresql://postgres:<password>@<host>:5432/postgres" < database/schema.sql
```

---

## Features Built

### Authentication & Security
- Firebase Auth integration — tokens verified server-side by Firebase Admin SDK
- JWT access tokens + refresh token rotation
- Email verification flow (Brevo transactional email)
- Academic Integrity Policy acceptance gate on first login
- Role system: student, moderator, lecturer, admin
- Rate limiting via `@nestjs/throttler` (100 req / 60 s per IP)
- Helmet HTTP security headers
- CORS restricted to known origins
- Input validation on all DTOs with `class-validator`
- SQL injection prevention via TypeORM parameterized queries
- HTML sanitization with `sanitize-html`
- Brute-force protection with Telegram attack alerts

### User Management
- Registration and login (Firebase Auth + JWT)
- Profile editing (name, avatar, phone, bio)
- Avatar upload to Supabase Storage
- Academic level and matric number fields
- Stellar wallet address linking
- Role-based access control (`@Roles()` + `RolesGuard`)

### Departments & Universities
- Multi-university registry for future expansion
- Department management (create, list, activate/deactivate)
- Seed data: LAUTECH Fisheries & Aquaculture Department

### Courses
- Course catalog per department and academic level
- Filtering by level, semester, and department
- Credit units tracking
- CRUD operations (admin/lecturer only for create/edit)

### Resources
- File upload (PDF, slides, notes, past questions) to Supabase Storage
- Resource types: lecture note, past question, slide, practical manual, assignment, other
- Moderator approval workflow (pending → approved / rejected)
- Download count tracking
- Resource versioning
- Personal library (save/bookmark resources)

### Q&A Community
- Ask questions with tags, course link, and academic level
- Post answers to questions
- Upvoting questions and answers
- Moderator answer verification (marks the best answer as verified)
- Flagging inappropriate content
- View count tracking on questions
- Resolved / unresolved status

### Discussions
- General department-level discussion threads
- Separate from Q&A — for open-ended conversations

### AI Assistant
- OpenAI-compatible chat powered by Groq
- Exam-question pattern detection (AI refuses to answer suspected live exam questions)
- Exam lock enforcement — AI is fully disabled when admin activates exam lock
- Conversation history within a session

### Progress Tracking
- Topic-by-topic completion tracking per course per user
- Mark topics complete / incomplete
- Progress percentage per course

### GPA Calculator
- Nigerian 5-point grading scale (A=5, B=4, C=3, D=2, E=1, F=0)
- Semester GPA calculation with credit-unit weighting
- Cumulative GPA across all semesters
- Grade classification: First Class (4.5+), Second Upper (3.5+), Second Lower (2.4+), Third Class (1.5+)
- Stored semester records with full course data in JSONB

### Gamification
- Reputation points: upload approved (+10), helpful answer +5, answer posted (+2), question posted (+1)
- Badge system with 5 badges: Fresh Scholar, Bookworm, Top Contributor, Community Helper, AI Explorer
- Badges checked and awarded automatically after every reputation-changing event
- Reputation event audit trail in `reputation_events` table

### Connections
- Mutual connection requests (both users must accept)
- Accept / decline connection requests
- Connection feed

### Study Groups
- Create study groups per department
- Join and leave groups
- Member management with capacity limit

### Notifications
- In-app notification centre
- Firebase FCM push notifications for key events (resource approved, answer verified, badge earned, exam lock, etc.)
- Unread count badge

### Search
- Cross-entity search across users, resources, questions, and courses

### Admin Panel
- User management (view, edit roles, deactivate/ban)
- Resource approval queue (approve / reject with note)
- Platform statistics dashboard
- Announcements
- Audit log of every admin action
- Exam lock toggle

### Exam Lock
- Admin toggle that disables AI assistant and discussions platform-wide
- Students receive a notification when exam lock activates

### Stellar Blockchain
- **Resource verification on Stellar Testnet**: when a moderator approves a study material, the backend fetches the material from storage, computes a SHA-256 fingerprint of its bytes (bound to the resource id and course id — no PII, no file content on-chain), and anchors it in a Testnet transaction (`manageData` entry + memo)
- The transaction hash, resource hash, and verification timestamp are stored on the resource row; a public `GET /stellar/verify/:resourceId` endpoint re-checks the anchor on-chain and reports whether the material still matches the anchored hash
- Approval never depends on Stellar — any failure just skips the anchor
- Reputation and badge Soroban contracts are scaffolded for a future phase

### Audit Log
- Every admin action is recorded with actor, action type, target, and timestamp

---

## Security Measures

- Firebase Authentication — tokens verified server-side by Firebase Admin SDK
- JWT access + refresh token rotation
- Helmet HTTP security headers
- CORS restricted to known origins (`campuscore-5658f.web.app`, `campuscore-admin.web.app`)
- Rate limiting via `@nestjs/throttler` (100 req / 60 s per IP)
- Input validation on all DTOs with `class-validator`
- SQL injection prevention via TypeORM parameterized queries
- HTML sanitization with `sanitize-html`
- Role-based access control (`@Roles()` + `RolesGuard`)
- Academic Integrity Policy acceptance gate on first login
- Exam lock — admin can disable AI and discussions globally
- Telegram Bot alerts for detected attack traffic
- UptimeRobot monitoring with downtime email alerts
- Supabase Row Level Security (RLS) on storage buckets

---

## User Roles

| Role | Permissions |
|------|-------------|
| **student** | Browse courses/resources, upload resources (pending approval), ask/answer questions, use AI, track progress, calculate GPA, connect with peers |
| **moderator** | All student permissions + approve/reject resources, verify answers, resolve reports, pin content |
| **lecturer** | All student permissions + upload official notes/announcements, mark content as official |
| **admin** | Full platform control — manage users, roles, departments, exam lock, announcements, audit log, platform stats |

---

## Stellar Integration

CampusCore uses the Stellar blockchain to verify the authenticity and integrity of approved academic resources.

### How it works
1. When an admin or moderator approves a resource, the backend fetches the file bytes and computes a **SHA-256 hash** (digital fingerprint)
2. The hash is submitted to **Stellar Testnet** via a `manageData` transaction signed by the CampusCore backend keypair
3. The resulting **transaction hash** is stored against the resource in the database
4. Students see a **⚡ Stellar Verified** badge on approved resources
5. Tapping the badge opens [stellar.expert](https://stellar.expert/explorer/testnet) showing the real on-chain transaction

### What is stored on-chain
- SHA-256 hash of the resource file bytes (the digital fingerprint)
- Course ID (UUID — not a student identifier)
- Memo containing the truncated hash for quick lookup
- **NO** student names, emails, matric numbers, or any PII

### Verification endpoint
```
GET /stellar/verify/:resourceId
```
Returns:
```json
{
  "resourceHash": "abc123...",
  "txHash": "def456...",
  "onChain": true,
  "stellarVerifiedAt": "2024-01-15T10:30:00Z",
  "explorerUrl": "https://stellar.expert/explorer/testnet/tx/def456..."
}
```

### Required environment variables
| Variable | Description |
|---|---|
| `STELLAR_SECRET_KEY` | Backend Stellar keypair secret (funded Testnet account) |
| `STELLAR_PUBLIC_KEY` | Corresponding public key |
| `STELLAR_HORIZON_URL` | `https://horizon-testnet.stellar.org` |
| `STELLAR_NETWORK` | `testnet` |

### Generate a new keypair
```bash
npx ts-node backend/scripts/generate-stellar-keypair.ts
# Fund at: https://friendbot.stellar.org?addr=<PUBLIC_KEY>
```

### Failure handling
If the Stellar network is unreachable, **resource approval still succeeds**. The `stellar_tx_hash` column remains NULL and no badge is shown. The integration is fail-open by design.

---

## Known Issues & Future Work

- **Custom domain**: Currently on `campuscore-5658f.web.app`. Purchase a domain and configure Firebase Hosting + a Render custom domain.
- **Redis for persistent lockout**: Current brute-force protection is in-memory (resets on deploy). Replace with a Redis-backed store (e.g. Upstash free tier) for persistent lockout across restarts.
- **iOS app**: Only Android is built. iOS requires a Mac + Apple Developer account ($99/year).
- **Render cold starts**: Free tier spins down after inactivity. UptimeRobot pings keep it alive, but the first request after a sleep takes ~30 s. Upgrade to a paid Render instance to eliminate cold starts.
- **Supabase free tier limits**: 500 MB database, 1 GB storage. Monitor usage and upgrade when approaching limits.
- **Email deliverability**: Brevo free tier is 300 emails/day. Add a custom sending domain in Brevo for better deliverability (reduces spam folder delivery).
- **Stellar contracts on testnet**: Migrate to mainnet when ready for production reputation tracking.
- **More universities**: The platform supports multiple universities. Add new ones via the admin panel.
- **Swagger in production**: Swagger UI is currently disabled in production (`NODE_ENV=production`). It is available locally at `http://localhost:3000/api/docs`.
