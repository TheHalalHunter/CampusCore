import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';
import '../../core/storage/offline_cache.dart';
import '../../core/storage/token_storage.dart';
import '../../core/services/cache_service.dart';

/// Fetches the current logged-in user's profile from the backend.
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  // Guard: no token means no session — skip cache and network entirely.
  final token = await ref.read(tokenStorageProvider).getAccessToken();
  if (token == null) return null;

  const cacheKey = 'profile';

  // Return fresh cache immediately without hitting the network.
  if (OfflineCache.isFresh(cacheKey, maxAge: CacheService.kProfileTtl)) {
    final cached = OfflineCache.get<Map<String, dynamic>>(cacheKey);
    if (cached != null) {
      return UserModel.fromJson(cached);
    }
  }

  try {
    final api = ref.read(apiClientProvider);
    final response = await api.get(ApiConstants.me);
    final data = response.data['data'] ?? response.data;
    await OfflineCache.put(cacheKey, data);
    return UserModel.fromJson(data as Map<String, dynamic>);
  } catch (e) {
    // Fall back to stale cache as UserModel if available.
    final cached = OfflineCache.get<Map<String, dynamic>>(cacheKey);
    if (cached != null) {
      return UserModel.fromJson(cached);
    }
    // Router handles null — do not throw.
    return null;
  }
});
