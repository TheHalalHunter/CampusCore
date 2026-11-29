# FCM Push Notifications — Code Review

Reviewed commits: `d1f4167` (feat: implement FCM push notifications), `9608c14` (migration 004), `7f6977c` (fix: resolve FCM review findings B1 and B2).

Verification evidence in commit messages: `npm run build` (backend) PASS, `flutter analyze` (web_app) no issues, `flutter analyze` (mobile_app) no errors (15 pre-existing info warnings in unrelated files).

## Requirements check

| Requirement | Status |
|---|---|
| `fcm.service.ts` with `sendToUser`/`sendToMultiple`, fail-silently | Met |
| POST `/notifications/fcm-token`, authenticated, `@CurrentUser('id')` | Met |
| DTO with class-validator (`@IsString`, `@IsNotEmpty`), global `ValidationPipe` with whitelist | Met |
| Responses go through the global `ResponseInterceptor` (`app.useGlobalInterceptors`) | Met |
| FCM wired into question-answered / resource-approved | Met (pre-existing `NotificationsService.create` → `sendPush` path; both events call it) |
| FCM wired into connection-accepted | Met (`connections.service.ts` `acceptRequest` → `notifications.create`) |
| FCM wired into exam-lock | Met (`exam-lock.service.ts` `create` → `_broadcastExamLock` → `fcmService.sendToMultiple`) |
| `web_app/lib/core/services/fcm_service.dart` | Met |
| `mobile_app/lib/core/services/fcm_service.dart` | Met |
| `firebase-messaging-sw.js` in `web_app/web/` | Met (real Firebase config after fix commit `7f6977c`) |
| AndroidManifest FCM permissions + service + channel meta-data | Met |
| `firebase_messaging` in both pubspecs | Met (`^15.2.0` each) |
| No new Firebase packages in backend | Met (`firebase-admin ^12.0.0` was already present; `package.json` unchanged in these commits) |
| Consistent payload types | Met — `question_answered` / `upload_approved` / `connection_accepted` / `exam_lock` (NotificationType enum strings) flow through `sendPush` data and match the mobile `_navigate` switch |
| DB migration for new enum values | Met (migration 004 `ALTER TYPE ... ADD VALUE IF NOT EXISTS`; schema.sql updated; `fcm_token` column already existed via migration 002 and entity line 66) |

## Verified non-issues

- **Nest DI**: `FcmService` is provided and exported by the `@Global` `NotificationsModule`, so `ExamLockModule` injecting it without an explicit import resolves. `ConnectionsModule` now imports `UsersModule`; no circular dependency (UsersService injects only its repository).
- **Routing**: `PATCH :id/read` (two segments) and `PATCH read-all` (one segment) cannot shadow each other.
- **Fail-silently on backend**: `FcmService` wraps every `admin.messaging()` call in try/catch with `logger.warn`; exam-lock broadcast is fire-and-forget with `.catch()`; connection-accepted notification is wrapped in try/catch; `NotificationsService.sendPush` and `getUserFcmToken` also swallow errors. None of these can fail the originating request.
- **Web VAPID placeholder**: deliberately skips token registration when `REPLACE_WITH_VAPID_KEY` is unset; documented, no crash.
- **Service worker assets**: `/icons/Icon-192.png` and `/favicon.png` exist in `web_app/web/`.
- **Prior fixes (B1/B2)**: verified present in `7f6977c` — service worker now carries real Firebase config; `vapidKey` constant exists in `firebase_options.dart`.

## Blockers

### B1 — FCM is never initialized for returning users (session restore) in both apps; the task explicitly required `FcmService.initialize()` at startup

**Triggering path (web):** a user with a saved session opens the app. `AuthNotifier` constructor runs `_init()` → `_doInit()` (`web_app/lib/core/providers/auth_provider.dart:126-140`). A valid token + cached user is found, so `_refreshUser()` is called (line 135) and `_doInit` returns. `_refreshUser()` (lines 142-152) only re-fetches the profile. **No code path in the session-restore flow calls `FcmService.initialize(_ref)`** — it is only called in `signIn` (line 195) and `signInWithGoogle` (line 262). `web_app/lib/main.dart` has no FCM call at all.

**Triggering path (mobile):** `mobile_app/lib/main.dart` registers only the background handler (`FirebaseMessaging.onBackgroundMessage`, line 30). `FcmService.init(ref)` is called solely from `signInWithEmail` and the Google flow (`presentation/providers/auth_provider.dart:155` and `:179`). There is no listener on `authStateProvider` (line 12, `FirebaseAuth.instance.authStateChanges()`) that initializes FCM when Firebase re-emits the persisted user at cold start.

**User-visible consequence:** every user who does not explicitly sign in again after this update — which is the entire existing user base — never uploads an FCM token on app start, never sets up foreground/`onMessageOpenedApp`/initial-message handlers, and never registers the `onTokenRefresh` listener. Backend `sendToUser` finds `user.fcmToken` null or stale (tokens rotate on reinstall/app data clear), so these users receive no pushes at all, and the push-notification feature is silently dead for all returning sessions.

**Correction:** call `FcmService.initialize(_ref).ignore()` (web) / `FcmService.init(ref)` (mobile, unawaited) in the session-restore path — e.g. in `_doInit()` after the authenticated state is set on web, and on the first authenticated emission of `authStateProvider` (or an equivalent startup hook) in mobile — matching the task requirement that initialization happens at startup, not only at explicit login.

### B2 — mobile `FcmService.init` has no top-level fail-silently guard and is awaited inline in the login flow, violating the fail-silently constraint

**Triggering path:** `mobile_app/lib/core/services/fcm_service.dart:12-17` — `init()` directly awaits `_messaging.requestPermission(...)` and `_messaging.getToken()` with no surrounding try/catch (the web counterpart wraps its entire body in try/catch). It is invoked as `await FcmService.init(ref)` inside the login try blocks at `presentation/providers/auth_provider.dart:155` and `:179`, **before** `state = AsyncValue.data(...)` is set.

On Android devices where Google Play Services is unavailable or messaging initialization throws (a documented `firebase_messaging` failure mode for `requestPermission`/`getToken`), the exception escapes `init()`, is caught by the login `catch (e, st)`, and the sign-in is reported as failed — even though authentication itself succeeded and tokens were saved. The user appears logged out or sees a login error.

**Correction:** wrap the body of mobile `FcmService.init` in a try/catch that swallows and logs (mirroring the web implementation), or invoke it fire-and-forget (`FcmService.init(ref).ignore()`) so a push-setup failure can never fail the login that already succeeded.

## Notes (no action required)

- The task description's payload names `new_answer`/`resource_approved` correspond to the implemented enum values `question_answered`/`upload_approved`; backend data payloads and the mobile navigation switch both use the enum strings consistently, so payload consistency holds.
- `FcmService.sendToUser` is currently unused (per-user pushes go through `NotificationsService.sendPush`); it is part of the required API surface, so this is not a defect.
- `RegisterFcmTokenDto` is declared inline in the controller rather than in a `dto/` folder; it is functionally validated by the global `ValidationPipe` and not a correctness issue.
