import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class AdminDashboardData {
  final Map<String, dynamic> overview;
  final List<Map<String, dynamic>> roleDistribution;
  final List<Map<String, dynamic>> applicationStages;
  final List<Map<String, dynamic>> documentCategories;
  final List<Map<String, dynamic>> monthlySignups;
  final List<Map<String, dynamic>> monthlyApplications;
  final List<Map<String, dynamic>> recentAuditLogs;
  final bool isLoading;
  final String? error;

  const AdminDashboardData({
    this.overview = const {},
    this.roleDistribution = const [],
    this.applicationStages = const [],
    this.documentCategories = const [],
    this.monthlySignups = const [],
    this.monthlyApplications = const [],
    this.recentAuditLogs = const [],
    this.isLoading = false,
    this.error,
  });

  AdminDashboardData copyWith({
    Map<String, dynamic>? overview,
    List<Map<String, dynamic>>? roleDistribution,
    List<Map<String, dynamic>>? applicationStages,
    List<Map<String, dynamic>>? documentCategories,
    List<Map<String, dynamic>>? monthlySignups,
    List<Map<String, dynamic>>? monthlyApplications,
    List<Map<String, dynamic>>? recentAuditLogs,
    bool? isLoading,
    String? error,
  }) {
    return AdminDashboardData(
      overview: overview ?? this.overview,
      roleDistribution: roleDistribution ?? this.roleDistribution,
      applicationStages: applicationStages ?? this.applicationStages,
      documentCategories: documentCategories ?? this.documentCategories,
      monthlySignups: monthlySignups ?? this.monthlySignups,
      monthlyApplications: monthlyApplications ?? this.monthlyApplications,
      recentAuditLogs: recentAuditLogs ?? this.recentAuditLogs,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AdminDashboardNotifier extends StateNotifier<AdminDashboardData> {
  final ApiService _api;

  AdminDashboardNotifier(this._api) : super(const AdminDashboardData());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.getAdminDashboard();
      state = state.copyWith(
        overview: (data['overview'] as Map<String, dynamic>?) ?? {},
        roleDistribution: ((data['roleDistribution'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        applicationStages: ((data['applicationStages'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        documentCategories: ((data['documentCategories'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        monthlySignups: ((data['monthlySignups'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        monthlyApplications: ((data['monthlyApplications'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        recentAuditLogs: ((data['recentAuditLogs'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final adminDashboardProvider = StateNotifierProvider<AdminDashboardNotifier, AdminDashboardData>((ref) {
  final api = ref.watch(apiServiceProvider);
  return AdminDashboardNotifier(api);
});
