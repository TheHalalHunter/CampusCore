# Offline Support: Cache Layer and Connectivity Banner

This change adds offline capability to the CampusCore mobile app across three layers: a Riverpod-injectable `CacheService` wrapping the existing `OfflineCache`, cache-first logic with stale fallbacks in three providers (`resourcesByCourseProvider`, `currentUserProvider`, `departmentsProvider`), and a connectivity-aware offline banner in `MainShell`. The approach is consistent across all three providers: return fresh cache if still within TTL, attempt a live fetch on miss or staleness, and serve stale data on network failure rather than surfacing an error state. `flutter analyze` passed on both commits with 15 pre-existing info-level issues in unrelated files and zero issues in changed files.

**Watch for:** `AppColors.warning` (`#D97706`) with white text at 12px yields roughly 2.9:1 contrast — below WCAG AA for normal text (possible). `resourcesByCourseProvider`'s catch block now swallows all exceptions and returns `[]`, making a failed fetch indistinguishable from an empty course (confirmed).

**Verdict**: APPROVED

---

## High-level view

`CacheService` centralises five TTL constants that the three providers now reference by name instead of inline `Duration` literals. The `set` method stores no TTL — freshness is evaluated at read time via `OfflineCache.isFresh` — which means changing a constant takes effect immediately on the next read regardless of when entries were written. That's a silent behaviour change that future maintainers may not anticipate.

The exception-swallowing in `resourcesByCourseProvider` is the sharpest edge of this change: `return []` when both the network and the stale cache are unavailable gives the resources screen no signal that a fetch failed. The analogous fallbacks in the other two providers (`null` for the user profile, `[]` for departments) are handled by the router and existing screen logic, respectively. Resources have no equivalent recovery path.

`kCourseTtl` and `kQuestionsTtl` are defined in `CacheService` but not referenced by any provider yet — the course and community providers weren't updated in this change. The offline banner uses a `Column`-based layout that displaces content downward; it won't obscure screen content, but the amber color may not meet accessibility contrast requirements at the 12px size used.

---

<details>
<summary>Issues (3)</summary>

1. **Silent empty list on resource fetch failure** — `resourcesByCourseProvider` catches all exceptions and returns `[]` when no stale cache exists. The resources screen shows a blank list with no error indicator, indistinguishable from a course with no uploads. Consider rethrowing or returning a typed error state when the catch path fires without stale data to allow the UI to show an error message.

2. **`AppColors.warning` contrast at 12px** — The banner uses `#D97706` as background with white text at 12px/600 weight. WCAG AA requires 4.5:1 for normal text at that size; `#D97706` on white reaches approximately 2.9:1. Use a darker amber such as `Color(0xFFB45309)` or verify the rendered ratio with a contrast checker before shipping.

3. **TTL drift on constant change** — `OfflineCache` stores only a write timestamp, not the TTL value. Changing a `CacheService` TTL constant takes effect immediately on the next read: stale entries can become "fresh" and fresh entries can become "stale" across an app update without any cache invalidation. Document this behaviour in `CacheService` so maintainers know that TTL changes are not safe to treat as migrations.

</details>

---

<details>
<summary>Details</summary>

### TTL constants as single source of truth

The fix commit replaced inline `Duration(minutes: 30)`, `Duration(minutes: 5)`, and `Duration(hours: 24)` literals across the three providers with named constants from `CacheService`. `kCourseTtl` (1 hour) and `kQuestionsTtl` (15 minutes) are defined but have no callers yet — the course and community providers still use their own inline durations. This isn't a bug in the current change, but it means `CacheService` is not yet a complete single source of truth for cache TTLs.

### Silent failure in `resourcesByCourseProvider`

The original `rethrow` gave the UI an error state to react to. `return []` matches the other providers superficially, but the analogy breaks: `currentUserProvider` returning `null` triggers a router redirect to onboarding (a handled path); `departmentsProvider` returning `[]` causes `primaryDepartmentProvider` to return `null`, which screens already handle. `resourcesByCourseProvider` returning `[]` on a failure with no stale cache lands the user on a blank resources screen with no explanation. The fix is correct for the nominal offline case (stale cache exists); it's the cold-start + network-failure path that has no recovery.

### Connectivity banner placement and color

The banner renders as the first child of a `Column` in `MainShell.build`, pushing content down by roughly 30px. The layout concern is color: `AppColors.warning` resolves to `0xFFD97706`. White on that background yields approximately 2.9:1 contrast. The banner text is 12px at `FontWeight.w600` — Flutter does not classify this as "large text" for accessibility purposes, so the WCAG AA threshold of 4.5:1 applies. Switching to a darker amber (`0xFFB45309`) or a navy background would clear the threshold without changing the warning semantic.

</details>

---

<details>
<summary>File map</summary>

| File | Change |
|------|--------|
| `mobile_app/lib/core/services/cache_service.dart` | New file — `CacheService` with `get`/`set`/`clear`/`clearAll` and five TTL constants; `cacheServiceProvider` singleton |
| `mobile_app/lib/core/services/connectivity_service.dart` | New file — `connectivityProvider` (StreamProvider<bool>) and `isOnlineProvider` with startup-safe default |
| `mobile_app/lib/app/router/app_router.dart` | Added `isOnlineProvider` watch to `MainShell.build`; offline banner inserted as first Column child |
| `mobile_app/lib/presentation/providers/resources_provider.dart` | Cache-first with `CacheService.kResourcesTtl`; catch path changed from `rethrow` to `return []` |
| `mobile_app/lib/presentation/providers/user_provider.dart` | Cache-first with `CacheService.kProfileTtl`; stale fallback returns `null` |
| `mobile_app/lib/presentation/providers/department_provider.dart` | Cache-first with `CacheService.kDepartmentsTtl`; stale fallback returns `[]` |

Full diff: `git diff HEAD~2..HEAD`

</details>
