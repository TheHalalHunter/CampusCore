# PWA Implementation Review

## Evidence Summary

### manifest.json
All required PWA fields present and correct:
- `name`: "CampusCore" ✓
- `short_name`: "CampusCore" ✓
- `description`: "Learn. Connect. Achieve." ✓
- `start_url`: "/" ✓ (changed from ".")
- `display`: "standalone" ✓
- `theme_color`: "#1A2332" ✓
- `background_color`: "#1A2332" ✓
- `icons`: four entries covering 192/512 standard and maskable ✓

### index.html
- `<meta name="theme-color" content="#1A2332">` added ✓
- `apple-mobile-web-app-status-bar-style` changed to `black-translucent` ✓
- `<link rel="manifest" href="manifest.json">` already present ✓

### offline.html
- Present at `web/offline.html` ✓
- Branded with navy background `#1A2332`, "CampusCore" logo, tagline ✓
- `window.addEventListener('online', reload)` auto-refresh on reconnect ✓
- Manual "Try Again" button present ✓

### pubspec.yaml
- `web: ^1.1.0` added as a direct dependency ✓

### firebase-messaging-sw.js / firebase.json
- Neither file was touched by this commit ✓
- `firebase.json` hosting rewrites remain intact (SPA catch-all to `/index.html`) ✓

### flutter analyze
Commit message records: "No issues found (ran in 11.2s)" ✓

---

## Findings

### BLOCKER — InstallPromptBanner is never mounted in the widget tree

**File:** `web_app/lib/presentation/widgets/install_prompt_banner.dart` (new file)  
**Callers checked:** `lib/main.dart`, `lib/app/app.dart`, and a full recursive search for the string `install_prompt_banner` across all `.dart` files in `lib/` returned zero results outside the widget file itself.

**Consequence:** The `beforeinstallprompt` listener is never registered. The install banner will never appear for any user. The requirement "InstallPromptBanner widget … dismissible, session-once" is entirely unmet at runtime despite the widget being correctly implemented in isolation.

**Correction:** Import and wrap the app's root navigator widget with `InstallPromptBanner`. The natural place is `lib/app/app.dart`, wrapping the `MaterialApp.router` builder result:

```dart
// lib/app/app.dart
import 'package:campuscore_web/presentation/widgets/install_prompt_banner.dart';

@override
Widget build(BuildContext context, WidgetRef ref) {
  final router = ref.watch(appRouterProvider);
  return InstallPromptBanner(
    child: MaterialApp.router(
      title: 'CampusCore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    ),
  );
}
```

Alternatively it may be placed at the shell/scaffold level, but it must be in the live widget tree on web builds.
