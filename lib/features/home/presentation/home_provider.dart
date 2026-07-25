import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class HomeData {
  final List<Map<String, dynamic>> universities;
  final List<Map<String, dynamic>> scholarships;
  final List<Map<String, dynamic>> activities;
  final int applicationCount;
  final int totalApplications;
  final int documentUploaded;
  final int documentTotal;
  final bool isLoading;
  final String? error;

  const HomeData({
    this.universities = const [],
    this.scholarships = const [],
    this.activities = const [],
    this.applicationCount = 0,
    this.totalApplications = 5,
    this.documentUploaded = 0,
    this.documentTotal = 7,
    this.isLoading = false,
    this.error,
  });

  HomeData copyWith({
    List<Map<String, dynamic>>? universities,
    List<Map<String, dynamic>>? scholarships,
    List<Map<String, dynamic>>? activities,
    int? applicationCount,
    int? totalApplications,
    int? documentUploaded,
    int? documentTotal,
    bool? isLoading,
    String? error,
  }) {
    return HomeData(
      universities: universities ?? this.universities,
      scholarships: scholarships ?? this.scholarships,
      activities: activities ?? this.activities,
      applicationCount: applicationCount ?? this.applicationCount,
      totalApplications: totalApplications ?? this.totalApplications,
      documentUploaded: documentUploaded ?? this.documentUploaded,
      documentTotal: documentTotal ?? this.documentTotal,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeData> {
  final ApiService _api;

  HomeNotifier(this._api) : super(const HomeData());

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final universities = await _api.getUniversities();
      final scholarships = await _api.getScholarships();
      final activities = await _api.getActivities();
      final applications = await _api.getApplications();
      final documents = await _api.getDocuments();

      state = state.copyWith(
        universities: universities.cast<Map<String, dynamic>>(),
        scholarships: scholarships.cast<Map<String, dynamic>>(),
        activities: activities.cast<Map<String, dynamic>>(),
        applicationCount: (applications['applications'] as List<dynamic>?)?.length ?? 0,
        totalApplications: applications['totalStages'] as int? ?? 5,
        documentUploaded: (documents['uploaded'] as int?) ?? 0,
        documentTotal: (documents['total'] as int?) ?? 7,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async => loadData();
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeData>((ref) {
  final api = ref.watch(apiServiceProvider);
  return HomeNotifier(api);
});
