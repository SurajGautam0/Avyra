import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class ProfileData {
  final int applicationsCount;
  final int universitiesCount;
  final int scholarshipsCount;
  final int documentsCount;
  final bool isLoading;
  final String? error;

  const ProfileData({
    this.applicationsCount = 6,
    this.universitiesCount = 4,
    this.scholarshipsCount = 3,
    this.documentsCount = 7,
    this.isLoading = false,
    this.error,
  });

  ProfileData copyWith({
    int? applicationsCount,
    int? universitiesCount,
    int? scholarshipsCount,
    int? documentsCount,
    bool? isLoading,
    String? error,
  }) {
    return ProfileData(
      applicationsCount: applicationsCount ?? this.applicationsCount,
      universitiesCount: universitiesCount ?? this.universitiesCount,
      scholarshipsCount: scholarshipsCount ?? this.scholarshipsCount,
      documentsCount: documentsCount ?? this.documentsCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileData> {
  final ApiService _api;

  ProfileNotifier(this._api) : super(const ProfileData());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final applications = await _api.getApplications();
      final universities = await _api.getUniversities();
      final scholarships = await _api.getScholarships();
      final documents = await _api.getDocuments();

      state = state.copyWith(
        applicationsCount: (applications['applications'] as List<dynamic>?)?.length ?? 0,
        universitiesCount: universities.length,
        scholarshipsCount: scholarships.length,
        documentsCount: (documents['uploaded'] as int?) ?? 0,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileData>((ref) {
  final api = ref.watch(apiServiceProvider);
  return ProfileNotifier(api);
});
