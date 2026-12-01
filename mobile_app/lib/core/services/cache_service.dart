import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/offline_cache.dart';

/// Riverpod-injectable wrapper around [OfflineCache].
///
/// TTL constants are exposed as static members so callers can reference
/// them from both the write site (set) and the read site (get).
class CacheService {
  static const Duration kCourseTtl = Duration(hours: 1);
  static const Duration kResourcesTtl = Duration(minutes: 30);
  static const Duration kQuestionsTtl = Duration(minutes: 15);
  static const Duration kProfileTtl = Duration(minutes: 5);
  static const Duration kDepartmentsTtl = Duration(hours: 24);

  /// Returns the cached value for [key] if it exists and is fresher than
  /// [maxAge].  Returns null if the entry is missing or stale.
  Future<dynamic> get(String key,
      {Duration maxAge = const Duration(hours: 24)}) async {
    if (!OfflineCache.isFresh(key, maxAge: maxAge)) return null;
    return OfflineCache.get<dynamic>(key);
  }

  /// Stores [value] under [key] with the current timestamp.
  /// TTL is enforced at read time via [get]'s [maxAge] parameter.
  Future<void> set(String key, dynamic value) async {
    await OfflineCache.put(key, value);
  }

  /// Removes the entry for [key].
  Future<void> clear(String key) async {
    await OfflineCache.remove(key);
  }

  /// Clears all cached entries.
  Future<void> clearAll() async {
    await OfflineCache.clear();
  }
}

final cacheServiceProvider = Provider<CacheService>((ref) => CacheService());
