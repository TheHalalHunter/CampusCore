# Global Search — Review

## Commit Evidence

- **HEAD** `b487788` — `feat: implement global search across courses, resources and questions`
  - Fixes prior B1 finding: added `@UseGuards(JwtAuthGuard)` to `SearchController`
  - Backend `npm run build`: PASSED
  - Web app `flutter analyze`: no issues
  - Mobile app `flutter analyze`: 15 pre-existing info warnings in unrelated files; no issues in search files

---

## Checklist Findings

### Backend

**Authentication (`@UseGuards(JwtAuthGuard)`, no `@Public()`)** — PASS  
`search.controller.ts` applies `@UseGuards(JwtAuthGuard)` at class level (line 7). No `@Public()` decorator anywhere in the file. `JwtAuthGuard.canActivate` calls `super.canActivate` for any handler not decorated with `@Public()`, so the route is correctly protected.

**`@CurrentUser()` present** — PASS  
Controller `search()` method signature includes `@CurrentUser() user: any` (line 28). `CurrentUser` is imported from the correct path.

**`ILike` used in service** — PASS  
`search.service.ts` imports `ILike` from `typeorm` and applies it via `const pattern = ILike(\`%${q}%\`)` to all three entity searches.

**Approved-only resources, non-flagged questions** — PASS  
Resources filter on `status: ResourceStatus.APPROVED`; questions filter on `isFlagged: false`. Courses filter on `isActive: true` (consistent with the courses module convention).

**Max 5 per group** — PASS  
`const cap = Math.min(limit, 5)` in `search.service.ts` enforces the ceiling. The mobile provider sends `limit: 8`, which the backend silently clamps to 5 — consistent with the requirement. The web provider sends `limit: 5`, matching directly.

**Result shape `{ courses, resources, questions, total }`** — PASS  
Return value matches the specified shape.

**`SearchModule` registered in `AppModule`** — PASS  
`app.module.ts` imports and registers `SearchModule`.

**TypeORM repositories correctly injected** — PASS  
`SearchModule` calls `TypeOrmModule.forFeature([Course, Resource, Question])`, matching the three `@InjectRepository` usages in the service.

---

### Web App

**`SearchScreen` extends `ConsumerStatefulWidget`** — PASS

**Uses `AppColors` constants, no hardcoded hex** — PASS  
Every color reference in `search_screen.dart` is an `AppColors.*` constant. All referenced tokens (`AppColors.background`, `navyDark`, `navyMid`, `cyanBright`, `textOnDarkSub`, `primary`, `accent`, `info`, `success`, `textHint`, `grey400`, `textPrimary`, `textSecondary`) are defined in `app_theme.dart`.

**GoRouter navigation** — PASS  
Uses `context.go('/courses/$id')` and `context.go('/community/$id')`.

**300 ms debounce** — PASS  
`SearchNotifier.search()` in `web_app/lib/presentation/providers/search_provider.dart` cancels any pending timer and schedules `_doSearch` with `Duration(milliseconds: 300)`.

**`/search` route inside `ShellRoute`** — PASS  
`app_router.dart` places `GoRoute(path: '/search', ...)` inside the `ShellRoute` block, so the shell (sidebar/app bar with search icon) wraps the search screen correctly.

**Search icon in `app_shell.dart`** — PASS  
Both the mobile `AppBar` and the desktop sidebar header contain an `IconButton` with `Icons.search` that calls `context.go('/search')`.

**`ApiConstants.search`** — PASS  
`web_app/lib/core/constants/api_constants.dart` defines `static const String search = '/search'`, which the provider uses.

**No broken imports** — PASS  
All imports in `search_screen.dart` and `search_provider.dart` reference files that exist in the web app tree; `flutter analyze` confirmed no issues.

---

### Mobile App

**`flutter analyze` on search files** — PASS (per commit message, no issues in search files).

**300 ms debounce** — PASS  
`mobile_app/.../search_provider.dart` applies the same `Timer(Duration(milliseconds: 300), ...)` pattern.

---

## Verdict

No blockers found. All required behaviors are present and correctly implemented.
