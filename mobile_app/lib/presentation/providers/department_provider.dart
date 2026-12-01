import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/department_model.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';
import '../../core/storage/offline_cache.dart';
import '../../core/services/cache_service.dart';

/// All active departments.
final departmentsProvider = FutureProvider<List<DepartmentModel>>((ref) async {
  const cacheKey = 'departments';

  // Return fresh cache immediately without hitting the network.
  if (OfflineCache.isFresh(cacheKey, maxAge: CacheService.kDepartmentsTtl)) {
    final cached = OfflineCache.get<List>(cacheKey);
    if (cached != null) {
      return cached.map((d) => DepartmentModel.fromJson(d)).toList();
    }
  }

  try {
    final api = ref.read(apiClientProvider);
    final response = await api.get(ApiConstants.departments);
    final data = response.data['data'] ?? response.data;
    final list = (data as List);
    await OfflineCache.put(cacheKey, list);
    return list.map((d) => DepartmentModel.fromJson(d)).toList();
  } catch (_) {
    // Fall back to stale cache if available.
    final cached = OfflineCache.get<List>(cacheKey);
    if (cached != null) {
      return cached.map((d) => DepartmentModel.fromJson(d)).toList();
    }
    return [];
  }
});

/// The first (and currently only) department — Fisheries & Aquaculture.
final primaryDepartmentProvider = FutureProvider<DepartmentModel?>((ref) async {
  final depts = await ref.watch(departmentsProvider.future);
  return depts.isNotEmpty ? depts.first : null;
});
