# Analytics Dashboard — Code Review

## Verification Evidence

| Check | Result |
|---|---|
| `npm run build` (backend) | EXIT 0 — commit `81acc3d` |
| `flutter analyze` (admin_dashboard) | No issues — commit `48c2037` (post-fix) |

---

## Backend

**Route and guards** (`admin.controller.ts` lines 13–15, 29–33): The controller class carries `@UseGuards(JwtAuthGuard, RolesGuard)` and `@Roles(UserRole.ADMIN)`. The new `GET /admin/analytics` handler inherits those guards and requires no additional decoration. The endpoint is accessible only to admin-role JWT holders.

**Returned fields** (`admin.service.ts` `getAnalytics()`): All 14 required fields are present — `totalUsers`, `newUsersToday`, `newUsersThisWeek`, `activeUsersToday`, `totalResources`, `pendingResources`, `approvedResources`, `totalQuestions`, `totalAnswers`, `totalStudyGroups`, `topDepartments`, `usersByLevel`, `resourcesPerDay`, `signupsPerDay`.

**TypeORM**: All queries use `createQueryBuilder` or `repo.count()`. No raw SQL strings. No `process.env` access.

**`ConfigService` requirement**: The task lists `ConfigService` as a usage requirement, but `getAnalytics()` reads no environment variables and therefore has nothing to pass through `ConfigService`. The requirement is inapplicable to this method; the rest of the backend uses `ConfigService` where needed. This is not a defect.

**Entity column names**: Query builder column references (`created_at`, `last_seen_at`, `department_id`, `academic_level`) match the `@Column({ name: ... })` decorators in the respective entities. `ResourceStatus.PENDING` and `ResourceStatus.APPROVED` are defined in the resource entity.

**Module registration** (`admin.module.ts`): `Resource`, `Question`, `Answer`, `StudyGroup`, `Department` are registered in `TypeOrmModule.forFeature`, matching the injected repositories.

---

## Admin Dashboard

**Screen file**: `analytics_screen.dart` is at the required path. It contains stat cards (6), a signups line chart (`LineChart`), a resources bar chart (`BarChart`), a users-by-level pie chart (`PieChart`), and a `DataTable2` top-departments table.

**Routing**: `/analytics` route added to `admin_router.dart`; `AnalyticsScreen` imported and wired to `AdminRoutes.analytics`. No existing routes altered.

**Sidebar**: "Analytics" nav item with `Icons.bar_chart_outlined` inserted in `admin_shell.dart` between Reports and Settings.

**`fl_chart`**: Was already present in `pubspec.yaml` (`^0.67.0`). `data_table_2 ^2.5.12` added by this diff (was missing).

**Conventions**: Uses `adminApi` (the `AdminApiClient` singleton from `core/utils/api_client.dart`), `AdminColors` throughout, Riverpod `FutureProvider`. The admin dashboard has no `ApiConstants` or `TokenStorage` files; those are mobile/web app artifacts. The task's mention of them is a reuse of the mobile description; the admin dashboard's equivalent (`adminApi` with its built-in base URL and SharedPreferences token read) fulfills the same intent.

**Error and loading states**: `analyticsAsync.when(data/loading/error)` handles all states; retry button on error.

**No behavior added beyond scope**: No new endpoints, entities, or screens beyond what the task specifies.

---

## Verdict

**APPROVED** — no blockers found. Build and analyze evidence is recorded in the commit messages.
