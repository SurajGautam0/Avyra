import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class ExploreData {
  final List<Map<String, dynamic>> universities;
  final List<Map<String, dynamic>> countries;
  final bool isLoading;
  final String? error;

  const ExploreData({
    this.universities = const [],
    this.countries = const [],
    this.isLoading = false,
    this.error,
  });

  ExploreData copyWith({
    List<Map<String, dynamic>>? universities,
    List<Map<String, dynamic>>? countries,
    bool? isLoading,
    String? error,
  }) {
    return ExploreData(
      universities: universities ?? this.universities,
      countries: countries ?? this.countries,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ExploreNotifier extends StateNotifier<ExploreData> {
  final ApiService _api;

  ExploreNotifier(this._api) : super(const ExploreData());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final universities = await _api.getUniversities();
      final countries = await _api.getCountries();
      state = state.copyWith(
        universities: universities.cast<Map<String, dynamic>>(),
        countries: countries.cast<Map<String, dynamic>>(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true);
    try {
      final universities = await _api.getUniversities(search: query.isEmpty ? null : query);
      final countries = await _api.getCountries();
      state = state.copyWith(
        universities: universities.cast<Map<String, dynamic>>(),
        countries: countries.cast<Map<String, dynamic>>(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> filterByCountry(String country) async {
    state = state.copyWith(isLoading: true);
    try {
      final universities = await _api.getUniversities(country: country);
      state = state.copyWith(
        universities: universities.cast<Map<String, dynamic>>(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final exploreProvider = StateNotifierProvider<ExploreNotifier, ExploreData>((ref) {
  final api = ref.watch(apiServiceProvider);
  return ExploreNotifier(api);
});
