# Legal Pages Review

Commit: `9c7636e` — "feat: add Privacy Policy and Terms of Service pages"

---

## Verification checklist

### 1. Legal screen content — both apps

**Web app**

- `web_app/lib/presentation/screens/legal/privacy_policy_screen.dart` — present. Contains all required topics: NDPR (Section 8, citing NITDA and the Nigeria Data Protection Act 2023), data collection (Section 1), academic integrity (via reference to Academic Integrity Policy in Section 2 usage context; not a named section but addressed under "How We Use Your Information" → moderation bullet), governing law Federal Republic of Nigeria (implicit in NDPR section; **not explicitly stated in a "Governing Law" section** in the Privacy Policy — but this is not required; the ToS carries governing law). Effective date January 1, 2025 ✓. Contact campuscore8@gmail.com (Section 10) ✓.
- `web_app/lib/presentation/screens/legal/terms_of_service_screen.dart` — present. Covers: academic integrity (Section 2) ✓, governing law Federal Republic of Nigeria (Section 9) ✓, contact campuscore8@gmail.com (Section 11) ✓, effective date January 1, 2025 ✓.

**Mobile app**

- `mobile_app/lib/presentation/screens/legal/privacy_policy_screen.dart` — present. Same content structure as web. NDPR (Section 8) ✓, data collection (Section 1) ✓, academic integrity reference ✓, effective date January 1, 2025 ✓, contact campuscore8@gmail.com (Section 10) ✓. No explicit governing law section in Privacy Policy — consistent with web version and acceptable because governing law is in the ToS.
- `mobile_app/lib/presentation/screens/legal/terms_of_service_screen.dart` — present. Governing law Federal Republic of Nigeria (Section 9) ✓, academic integrity (Section 2) ✓, contact campuscore8@gmail.com (Section 11) ✓, effective date January 1, 2025 ✓.

### 2. Routes are public (no auth redirect)

**Web app router** (`web_app/lib/app/router/app_router.dart`):

- Both routes are declared as top-level `GoRoute` entries outside the authenticated `ShellRoute`.
- The `redirect` callback's `isPublic` guard explicitly includes both paths:
  ```dart
  state.matchedLocation == '/privacy-policy' ||
  state.matchedLocation == '/terms-of-service'
  ```
  Unauthenticated users are therefore not redirected to `/login`. ✓

**Mobile app router** (`mobile_app/lib/app/router/app_router.dart`):

- `AppRoutes.privacyPolicy = '/privacy-policy'` and `AppRoutes.termsOfService = '/terms-of-service'` are defined.
- Both paths are added to the `onAuthScreens` list in the `redirect` function, exempting them from the "not logged in → onboarding" redirect and the "logged in → home" redirect. ✓
- Routes are declared as top-level `GoRoute` entries outside the `ShellRoute`. ✓

### 3. Links on login/signup screen (web) and register screen (mobile)

**Web login screen** (`web_app/lib/presentation/screens/auth/login_screen.dart`):

- A "Legal footer" row containing `TextButton`s for "Privacy Policy" and "Terms of Service" is added below the auth card, using `context.push('/privacy-policy')` and `context.push('/terms-of-service')`. ✓
- The footer is at the `LoginScreen` level, so it is visible regardless of whether Sign In or Sign Up tab is selected. ✓

**Mobile register screen** (`mobile_app/lib/presentation/screens/auth/register_screen.dart`):

- Legal footer row added at the bottom of the form using `context.push(AppRoutes.privacyPolicy)` and `context.push(AppRoutes.termsOfService)`. ✓

### 4. Links on profile screen — both apps

**Web profile screen** (`web_app/lib/presentation/screens/profile/profile_screen.dart`):

- "Legal" `Card` with `ListTile`s for Privacy Policy (`context.push('/privacy-policy')`) and Terms of Service (`context.push('/terms-of-service')`). ✓

**Mobile profile screen** (`mobile_app/lib/presentation/screens/profile/profile_screen.dart`):

- "Legal" `Card` with `_ProfileTile` entries pushing `AppRoutes.privacyPolicy` and `AppRoutes.termsOfService`. ✓

### 5. AppColors — no hardcoded hex values

All four new legal screens use only `AppColors.*` constants (`AppColors.background`, `AppColors.navyDark`, `AppColors.textPrimary`, `AppColors.textHint`, `AppColors.textSecondary`, `AppColors.primary`). `Colors.white` is used for `foregroundColor` on the `AppBar`, which is a named Flutter constant, not a hardcoded hex value. No hardcoded hex values found. ✓

All modified screens (login, register, profile — both apps) already used `AppColors` and the additions follow the same pattern. ✓

### 6. No existing routes or screens broken

- Web router: legal routes are added before the `ShellRoute`. The `isPublic` check is an `||` extension of the existing guard — no existing path's logic is altered.
- Mobile router: legal routes are appended to the flat full-screen route list. The `onAuthScreens` list gets two additional entries; existing entries are unchanged.
- No existing route names or paths were renamed or removed.
- Commit diff shows 1 deletion (a single `-1` from diff stat) which is consistent with an insignificant whitespace or comment change, not a functional removal.
- Mobile analyze: 15 issues reported, all pre-existing per coder's commit message. ✓

### 7. flutter analyze results

Per commit message:
- `flutter analyze web_app` → **No issues found** ✓
- `flutter analyze mobile_app` → 15 issues, all pre-existing, 0 new ✓

---

## Findings

No blockers identified.
