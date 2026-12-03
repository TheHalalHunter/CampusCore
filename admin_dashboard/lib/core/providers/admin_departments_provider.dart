import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/api_client.dart';

class DepartmentModel {
  final String id;
  final String name;
  final String? universityName;
  final String? description;
  final int durationYears;
  final bool isActive;

  const DepartmentModel({
    required this.id,
    required this.name,
    this.universityName,
    this.description,
    required this.durationYears,
    required this.isActive,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id:            json['id']?.toString() ?? '',
      name:          json['name']?.toString() ?? '',
      universityName: json['universityName']?.toString() ??
                      json['university_name']?.toString(),
      description:   json['description']?.toString(),
      durationYears: (json['durationYears'] as num?)?.toInt() ??
                     (json['duration_years'] as num?)?.toInt() ?? 5,
      isActive:      json['isActive'] as bool? ??
                     json['is_active'] as bool? ?? true,
    );
  }
}

final adminDepartmentsSharedProvider =
    FutureProvider<List<DepartmentModel>>((ref) async {
  final response = await adminApi.get('/departments');
  final body = response.data;
  final list = (body is Map ? body['data'] ?? body : body) as List;
  return list
      .map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>))
      .toList();
});
