# Review: Brute-Force Detection & Telegram Alert Fix

## Evidence Summary

### Build / Analyze (from commit message)
- `npm run build` — exit 0 ✓
- `flutter analyze mobile_app` — 15 info issues, all pre-existing ✓
- `flutter analyze web_app` — 9 issues (4 pre-existing warnings + 5 infos), no new issues ✓

---

## Checklist Verification

### 1. `@Public()` and `@Throttle` decorators on new endpoint
**File:** `backend/src/modules/auth/auth.controller.ts` lines 108–119

Both decorators are present in the correct order:
```ts
@Public()
@Throttle({ default: { limit: 10, ttl: 60000 } })
@Post('report-failed-login')
```
`ThrottlerGuard` is registered as a global `APP_GUARD` in `app.module.ts`, so the per-route `@Throttle` override applies. ✓

### 2. DTO has `@IsOptional()` on both fields
**File:** `backend/src/modules/auth/dto/report-failed-login.dto.ts`

Both `email` and `reason` carry `@IsOptional()` before `@IsString()`. ✓

### 3. Flutter calls fail silently and don't affect user-facing error
**Mobile** (`mobile_app/lib/presentation/providers/auth_provider.dart`):
```dart
() async {
  try {
    final apiClient = ref.read(apiClientProvider);
    await apiClient.post(ApiConstants.reportFailedLogin, data: { ... });
  } catch (_) {}
}();
```
The immediately-invoked async closure is not awaited; `catch (_) {}` swallows all errors. The `switch`/error-state path runs unconditionally after this fire-and-forget call. ✓

**Web** (`web_app/lib/core/providers/auth_provider.dart`):
Same pattern — unawaited IIFE with `catch (_) {}`. ✓

### 4. Existing login flow is not broken
`authenticateWithFirebase` in `auth.service.ts` is unchanged. The visibility of `checkAccountLockout` and `recordFailedAttempt` changed from `private` to `public` — this has no effect on the existing call sites inside the service. No logic was altered. ✓

The `signIn` / `signInWithEmail` methods in both Flutter apps still follow their original control flow; the new IIFE is inserted before the existing `switch` / error state update, runs detached, and cannot block or change those paths. ✓

### 5. `ApiConstants.reportFailedLogin` used (no hardcoded strings)
- Mobile: `ApiConstants.reportFailedLogin` ✓  
- Web: `ApiConstants.reportFailedLogin` ✓

### 6. `reportFailedLogin` service method is internally safe
- Empty-body requests (no `email`) return early with `{ locked: false, message: 'No email provided' }`. ✓
- Already-locked accounts return `{ locked: true, message: 'Account is locked' }` without re-recording. ✓
- Any unexpected exception is caught by the outer `catch` and returns `{ locked: false, message: 'Recorded' }` — the method never throws, matching its documented contract. ✓

### 7. No new unrequested behavior
- The `locked: true` response value is returned to the client but neither Flutter app reads or acts on it (the call result is discarded by the IIFE pattern). No change to user-facing UX beyond the intended tracking. ✓
- Telegram alert fires when `newCount >= MAX_FAILED_ATTEMPTS` (5) inside `recordFailedAttempt`, which was already the existing mechanism — the new endpoint simply feeds real data into it. ✓

---

## Findings

No blockers found.
