import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';

// ─── Result model ─────────────────────────────────────────────────────────────

class SearchResults {
  final List<Map<String, dynamic>> courses;
  final List<Map<String, dynamic>> resources;
  final List<Map<String, dynamic>> questions;
  final int total;

  const SearchResults({
    required this.courses,
    required this.resources,
    required this.questions,
    required this.total,
  });

  bool get isEmpty => total == 0;

  factory SearchResults.empty() => const SearchResults(
        courses: [],
        resources: [],
        questions: [],
        total: 0,
      );

  factory SearchResults.fromJson(Map<String, dynamic> json) {
    final courses = (json['courses'] as List? ?? [])
        .map((c) => Map<String, dynamic>.from(c as Map))
        .toList();
    final resources = (json['resources'] as List? ?? [])
        .map((r) => Map<String, dynamic>.from(r as Map))
        .toList();
    final questions = (json['questions'] as List? ?? [])
        .map((q) => Map<String, dynamic>.from(q as Map))
        .toList();
    return SearchResults(
      courses: courses,
      resources: resources,
      questions: questions,
      total: (json['total'] as num?)?.toInt() ??
          courses.length + resources.length + questions.length,
    );
  }
}

// ─── Search state ─────────────────────────────────────────────────────────────

class SearchState {
  final String query;
  final SearchResults? results;
  final bool isLoading;
  final String? error;

  const SearchState({
    this.query = '',
    this.results,
    this.isLoading = false,
    this.error,
  });

  SearchState copyWith({
    String? query,
    SearchResults? results,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool clearResults = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: clearResults ? null : (results ?? this.results),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  bool get hasResults => results != null && !results!.isEmpty;
  bool get hasQuery => query.trim().isNotEmpty;
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);

class SearchNotifier extends Notifier<SearchState> {
  Timer? _debounce;

  @override
  SearchState build() => const SearchState();

  void search(String query) {
    final q = query.trim();
    if (q.isEmpty) {
      _debounce?.cancel();
      state = state.copyWith(query: '', clearResults: true, clearError: true);
      return;
    }

    state = state.copyWith(query: q, clearError: true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _doSearch(q));
  }

  Future<void> _doSearch(String q) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final api = ref.read(apiClientProvider);
      final response = await api.get(
        ApiConstants.search,
        params: {'q': q, 'type': 'all', 'limit': 5},
      );
      final data = response.data['data'] ?? response.data;
      final results = SearchResults.fromJson(data as Map<String, dynamic>);
      state = state.copyWith(isLoading: false, results: results);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Search failed. Please try again.',
      );
    }
  }

  void clear() {
    _debounce?.cancel();
    state = const SearchState();
  }
}
