# CampusCore — Handover Document

This document gives the next developer or maintainer everything they need to take over the CampusCore platform. Read it fully before touching any service.

---

## 1. Accounts & Access

These are every service account the platform depends on. **Passwords are not stored here** — use the reset links or contact the outgoing developer.

| Service | Account Email | Dashboard | Reset Password |
|---------|--------------|-----------|----------------|
| **Firebase** | campuscore8@gmail.com (project: `campuscore-5658f`) | https://console.firebase.google.com | Sign in with Google account campuscore8@gmail.com |
| **Supabase** | (check with the outgoing developer) | https://supabase.com/dashboard | supabase.com → Forgot password |
| **Render** | (check with the outgoing developer) | https://dashboard.render.com | render.com → Forgot password |
| **Brevo** | campuscore8@gmail.com | https://app.brevo.com | brevo.com → Forgot password |
| **Groq** | (check with the outgoing developer) | https://console.groq.com | console.groq.com → Forgot password |
| **GitHub** | https://github.com/TheHalalHunter/CampusCore | https://github.com | github.com → Forgot password |
| **Telegram Bot** | Token and Chat ID stored in Render environment variables (`TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`) | https://t.me/BotFather | Re-create token via `/token` command in BotFather — update `TELEGRAM_BOT_TOKEN` on Render |
| **UptimeRobot** | (check with the outgoing developer) | https://uptimerobot.com | uptimerobot.com → Forgot password |

> **Security note:** Keep the Telegram bot token and chat ID private. Do not commit them to source code — they belong only in environment variables or a password manager.

---

## 2. Critical Environment Variables (Render)

These must be set in **Render Dashboard → your backend service → Environment** for the backend to work in production. If any of these are missing or wrong, the backend will fail to start or behave incorrectly.

| Variable | Where to Find the Value |
|----------|------------------------|
| `NODE_ENV` | Set to `production` |
| `PORT` | Render sets this automatically — leave unset or set to `3000` |
| `APP_URL` | `https://campuscore-bfrq.onrender.com` |
| `CORS_ORIGINS` | `https://campuscore-5658f.web.app,https://campuscore-admin.web.app` |
| `JWT_SECRET` | Stored in Render env — copy from existing service or generate a new 64-char random string |
| `JWT_REFRESH_SECRET` | Same |
| `EMAIL_VERIFICATION_SECRET` | Same |
| `BREVO_API_KEY` | Brevo Dashboard → API Keys |
| `DB_HOST` | Supabase → Project Settings → Database → Host |
| `DB_PORT` | `5432` |
| `DB_USERNAME` | Supabase → Project Settings → Database → User |
| `DB_PASSWORD` | Supabase → Project Settings → Database → Password |
| `DB_NAME` | `postgres` (Supabase default) |
| `FIREBASE_PROJECT_ID` | `campuscore-5658f` |
| `FIREBASE_PRIVATE_KEY` | Firebase Console → Project Settings → Service Accounts → Generate new private key → `private_key` field |
| `FIREBASE_CLIENT_EMAIL` | Same JSON file → `client_email` field |
| `FIREBASE_STORAGE_BUCKET` | `campuscore-5658f.firebasestorage.app` |
| `OPENAI_API_KEY` | console.groq.com → API Keys |
| `OPENAI_MODEL` | `openai/gpt-oss-20b` (or the current model in use) |
| `OPENAI_BASE_URL` | `https://api.groq.com/openai/v1` |
| `STELLAR_NETWORK` | `testnet` (change to `mainnet` when migrating) |
| `STELLAR_BACKEND_SECRET` | The backend Stellar keypair secret — stored in Render env |
| `STELLAR_REPUTATION_CONTRACT_ID` | From the deployed Soroban contract |
| `STELLAR_BADGE_CONTRACT_ID` | From the deployed Soroban contract |
| `STELLAR_CONTRIBUTION_CONTRACT_ID` | From the deployed Soroban contract |
| `TELEGRAM_BOT_TOKEN` | Stored in Render env — get from BotFather or copy from existing Render service |
| `TELEGRAM_CHAT_ID` | Stored in Render env — your Telegram user/chat ID |
| `THROTTLE_TTL` | `60` |
| `THROTTLE_LIMIT` | `100` |

---

## 3. Architecture Overview

The full request flow from a user action to data storage:

```
User (Flutter App — web or mobile)
  │
  ├─ Sign in → Firebase Auth → receives Firebase ID token
  │
  ├─ All API calls → Authorization: Bearer <Firebase ID token or CampusCore JWT>
  │                 → https://campuscore-bfrq.onrender.com/api/v1
  │
  └─ Backend (NestJS on Render)
       ├─ Helmet applies security headers
       ├─ ThrottlerGuard enforces 100 req / 60 s per IP
       ├─ FirebaseModule verifies the Firebase ID token with Firebase Admin SDK
       ├─ AuthModule issues its own JWT (access token + refresh token)
       ├─ JwtAuthGuard validates JWT on protected routes
       ├─ RolesGuard checks the user's role for role-restricted routes
       ├─ AllExceptionsFilter catches all errors, formats responses, sends Telegram alert on attack patterns
       ├─ Feature modules handle business logic (see module list below)
       ├─ TypeORM → Supabase PostgreSQL (SSL, connection pool max 10)
       ├─ File uploads → Supabase Storage via supabase_flutter
       ├─ Transactional emails → Brevo HTTP API
       ├─ AI chat → Groq (OpenAI-compatible endpoint)
       ├─ Push notifications → Firebase Cloud Messaging (FCM)
       └─ Security events → Telegram Bot alerts

Admin Dashboard (Flutter Web — campuscore-admin.web.app)
  └─ Same flow, additional admin-only endpoints under /api/v1/admin/*
```

**Deployment topology:**
- Backend → Render (auto-deploys on push to `main`)
- Web App → Firebase Hosting (`campuscore-5658f.web.app`)
- Admin Dashboard → Firebase Hosting (`campuscore-admin.web.app`)
- Database → Supabase PostgreSQL (pg 15, SSL)
- File storage → Supabase Storage

---

## 4. Database Schema Summary

The full schema is in `database/schema.sql`. Every table is listed here with its purpose.

| Table | Purpose |
|-------|---------|
| `departments` | University departments — seeded with LAUTECH Fisheries & Aquaculture |
| `users` | All platform users: role, academic level, reputation, Stellar address, FCM token |
| `courses` | Courses per department with level, semester, and credit units |
| `resources` | Uploaded files (notes, slides, past questions) with approval status and download count |
| `personal_library` | User's saved / bookmarked resources (many-to-many, `users` × `resources`) |
| `questions` | Q&A questions with tags, upvote count, view count, resolved status |
| `answers` | Answers to questions with verified flag and upvote count |
| `connections` | Mutual connection requests between students (accepted / pending) |
| `progress` | Topic-level completion per user per course |
| `gpa_records` | Semester GPA records — course data stored as JSONB |
| `notifications` | In-app notifications per user with read status |
| `user_badges` | Badges earned by users (one row per badge per user, unique constraint) |
| `reputation_events` | Audit trail of every reputation point change |
| `reports` | User-submitted content reports (open / resolved / dismissed) |
| `study_groups` | Study groups per department with max member limit |
| `study_group_members` | Group membership records |

Additional tables may be created by the following modules (check their entity files for the exact columns):

| Module | Likely table |
|--------|-------------|
| `UniversitiesModule` | `universities` — multi-university registry |
| `AuditModule` | `audit_log` — admin action log |
| `DiscussionsModule` | `discussions` — department discussion threads |
| `ExamLockModule` | `exam_lock` — platform-wide exam lock state |

> Run `database/schema.sql` against a fresh PostgreSQL instance to recreate the entire database from scratch.

---

## 5. Key Files

| File | Why It Matters |
|------|----------------|
| `backend/src/app.module.ts` | Root NestJS module — every feature module is registered here |
| `backend/src/main.ts` | Bootstrap: CORS, Helmet, Swagger, global pipes and interceptors |
| `backend/.env.example` | Template for all environment variables |
| `database/schema.sql` | Full PostgreSQL schema — run this to recreate the DB |
| `web_app/lib/firebase_options.dart` | Firebase project config for the web app (project: `campuscore-5658f`) |
| `web_app/lib/core/network/api_client.dart` | Dio HTTP client with JWT refresh interceptor |
| `web_app/lib/app/router/app_router.dart` | All GoRouter routes for the web app |
| `mobile_app/lib/app/router/app_router.dart` | All GoRouter routes for the mobile app |
| `admin_dashboard/lib/presentation/shell/admin_shell.dart` | Admin sidebar layout and navigation |
| `admin_dashboard/lib/app/router/admin_router.dart` | All admin dashboard routes |
| `api/API.md` | Full endpoint contracts with request/response examples |
| `documentation/PRD.md` | Full product requirements document |
| `documentation/ARCHITECTURE.md` | System architecture diagrams and decisions |

---

## 6. Common Tasks

### Add a new university
1. Admin Dashboard → **Universities** → **Add University**, fill in name and details.
2. Then go to **Departments** and add departments under the new university.
3. Alternatively via API: `POST /api/v1/universities` (admin role required).

### Approve a resource
1. Admin or Moderator Dashboard → **Resources** → **Pending**.
2. Click the resource, review it, click **Approve** or **Reject** (optionally add a review note).
3. The uploader receives an in-app notification and +10 reputation if approved.

### Lock / unlock exams (disable AI and discussions)
1. Admin Dashboard → **Settings** → **Exam Lock**.
2. Toggle the exam lock on or off.
3. All AI and discussion features are immediately disabled for every user platform-wide.

### Ban / deactivate a user
1. Admin Dashboard → **Users** → find the user.
2. Click on the user → **Edit** → set `is_active` to `false`.
3. Alternatively via API: `PATCH /api/v1/admin/users/:id` with body `{ "isActive": false }`.

### Check backend logs
1. Go to https://dashboard.render.com.
2. Select the **campuscore-backend** service.
3. Click **Logs** in the left sidebar — live logs stream in real time.

### Run database migrations
```bash
cd backend
npm run migration:run

# Generate a new migration from entity changes:
npm run migration:generate -- src/database/migrations/MigrationName

# Revert the last migration:
npm run migration:revert
```

### Redeploy the backend manually
Push to `main` — Render auto-deploys. To trigger manually:
1. Go to https://dashboard.render.com → campuscore-backend → **Manual Deploy** → **Deploy latest commit**.

### Redeploy the web apps
```bash
# Web app
cd web_app && flutter build web --release
firebase deploy --only hosting:campuscore-web

# Admin dashboard
cd admin_dashboard && flutter build web --release
firebase deploy --only hosting:campuscore-admin
```

---

## 7. Monitoring & Alerts

- **UptimeRobot** monitors `https://campuscore-bfrq.onrender.com/api/v1`, `https://campuscore-5658f.web.app`, and `https://campuscore-admin.web.app`. Downtime alerts go to the registered email address. Configure at https://uptimerobot.com.
- **UptimeRobot keep-alive**: A monitor pings the backend every 5 minutes to prevent Render free-tier sleep.
- **Telegram Bot** (token and chat ID stored in Render environment as `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID`): The backend fires alerts when it detects attack patterns — mass requests, brute-force attempts, or suspicious activity.
- **Render metrics**: CPU and memory graphs are available in the Render dashboard for the backend service under the **Metrics** tab.
- **Supabase metrics**: Database size and query performance are visible in Supabase Dashboard → your project → **Reports**.

---

## 8. What Was Built — Sprint Breakdown

| Sprint | Module | What Was Built |
|--------|--------|----------------|
| 1 | Auth | Firebase Auth integration, JWT + refresh tokens, email verification via Brevo, Academic Integrity Policy acceptance gate, role system (student / moderator / lecturer / admin) |
| 2 | Users & Departments | User profiles, avatar upload to Supabase Storage, department management, academic level, matric number |
| 3 | Courses | Course catalog CRUD, filtering by level / semester / department, credit units |
| 4 | Resources | File upload to Supabase Storage, moderator approval workflow, download tracking, resource versioning, personal library |
| 5 | Community (Q&A) | Questions, answers, upvoting, moderator answer verification, flagging, tags, view count |
| 6 | AI Assistant | Groq-powered chat (OpenAI-compatible), exam-question pattern detection, exam lock enforcement |
| 7 | Progress | Topic-level progress tracking per course — mark topics complete / incomplete |
| 8 | GPA Calculator | Nigerian 5-point GPA scale, semester GPA, cumulative GPA, First Class / Second Upper / Second Lower / Third Class classification |
| 9 | Gamification | Reputation points system, 5-badge system (Fresh Scholar, Bookworm, Top Contributor, Community Helper, AI Explorer), reputation event audit log |
| 10 | Connections | Mutual connection requests, accept / decline, connection feed |
| 11 | Notifications | In-app notification centre + Firebase FCM push notifications |
| 12 | Search | Cross-entity search across users, resources, questions, and courses |
| 13 | Discussions | Department-level discussion threads |
| 14 | Study Groups | Create / join study groups, member management with capacity limits |
| 15 | Admin Panel | Full admin dashboard: user management, resource approval, platform stats, announcements, audit log |
| 16 | Exam Lock | Platform-wide admin toggle that disables AI and discussions |
| 17 | Stellar Blockchain | Soroban smart contracts for on-chain reputation, badge minting, and contribution tracking |
| 18 | Audit Log | Every admin action logged with actor, action, target, and timestamp |
| 19 | Universities | Multi-university registry for future expansion beyond LAUTECH |
| 20 | Security hardening | Helmet, CORS, `@nestjs/throttler` rate limiting, Telegram attack alerts, `sanitize-html`, brute-force protection |
| 21 | Deployment | Render (backend), Firebase Hosting (web + admin), Supabase (DB + storage), UptimeRobot monitoring |

---

## 9. Recommended Next Steps

1. **Custom domain**: Purchase a `.ng` or `.com` domain. Configure Firebase Hosting to serve it. Add a custom domain in Render for the backend. Update `CORS_ORIGINS` and `APP_URL` in environment variables.

2. **Redis for persistent lockout**: Replace the in-memory brute-force store with a Redis instance — Upstash has a free tier. This survives backend restarts so bans are not lost on redeploy.

3. **iOS app**: Build and submit to the App Store. Requires a Mac and an Apple Developer Program membership ($99/year).

4. **Render paid plan**: Eliminate cold starts by upgrading from the free tier (Starter plan at ~$7/month gives an always-on instance).

5. **Email custom sending domain**: Add a verified sending domain in Brevo (e.g. `mail.campuscore.ng`) for better deliverability and to avoid the spam folder.

6. **More universities**: Add UNILAG, OAU, UI via the admin panel as the next pilot universities.

7. **Stellar mainnet migration**: Move Soroban contracts from testnet to mainnet when reputation tracking is production-ready.

8. **Premium features**: Add a subscription tier for unlimited AI usage, priority support, and advanced analytics.

9. **Supabase upgrade**: Monitor DB size (500 MB free limit) and storage (1 GB free limit). Upgrade to the Pro plan when approaching limits.

10. **Automated testing**: Add unit and e2e tests (Jest for the backend, `flutter test` for the apps) before scaling to more universities. The backend already has the Jest config in `package.json` — it just needs test files.
