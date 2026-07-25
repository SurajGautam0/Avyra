import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class UniversityDashboardData {
  final Map<String, dynamic> overview;
  final List<Map<String, dynamic>> applicationsByUniversity;
  final List<Map<String, dynamic>> applicationStages;
  final List<Map<String, dynamic>> documentsByUniversity;
  final List<Map<String, dynamic>> matchingScholarships;
  final List<Map<String, dynamic>> universities;
  final bool isLoading;
  final String? error;

  const UniversityDashboardData({
    this.overview = const {},
    this.applicationsByUniversity = const [],
    this.applicationStages = const [],
    this.documentsByUniversity = const [],
    this.matchingScholarships = const [],
    this.universities = const [],
    this.isLoading = false,
    this.error,
  });

  UniversityDashboardData copyWith({
    Map<String, dynamic>? overview,
    List<Map<String, dynamic>>? applicationsByUniversity,
    List<Map<String, dynamic>>? applicationStages,
    List<Map<String, dynamic>>? documentsByUniversity,
    List<Map<String, dynamic>>? matchingScholarships,
    List<Map<String, dynamic>>? universities,
    bool? isLoading,
    String? error,
  }) {
    return UniversityDashboardData(
      overview: overview ?? this.overview,
      applicationsByUniversity: applicationsByUniversity ?? this.applicationsByUniversity,
      applicationStages: applicationStages ?? this.applicationStages,
      documentsByUniversity: documentsByUniversity ?? this.documentsByUniversity,
      matchingScholarships: matchingScholarships ?? this.matchingScholarships,
      universities: universities ?? this.universities,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class UniversityDashboardNotifier extends StateNotifier<UniversityDashboardData> {
  final ApiService _api;

  UniversityDashboardNotifier(this._api) : super(const UniversityDashboardData());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.getUniversityDashboard();
      state = state.copyWith(
        overview: (data['overview'] as Map<String, dynamic>?) ?? {},
        applicationsByUniversity: ((data['applicationsByUniversity'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        applicationStages: ((data['applicationStages'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        documentsByUniversity: ((data['documentsByUniversity'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        matchingScholarships: ((data['matchingScholarships'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        universities: ((data['universities'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final universityDashboardProvider = StateNotifierProvider<UniversityDashboardNotifier, UniversityDashboardData>((ref) {
  final api = ref.watch(apiServiceProvider);
  return UniversityDashboardNotifier(api);
});
