import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class ConsultantStudent {
  final String id;
  final String displayName;
  final String email;
  final String? country;
  final String? status;
  final int applicationCount;
  final int documentCount;
  final String? lastLoginAt;
  final String? createdAt;

  const ConsultantStudent({
    required this.id,
    this.displayName = '',
    this.email = '',
    this.country,
    this.status,
    this.applicationCount = 0,
    this.documentCount = 0,
    this.lastLoginAt,
    this.createdAt,
  });

  factory ConsultantStudent.fromMap(Map<String, dynamic> m) => ConsultantStudent(
    id: m['id'] as String? ?? '',
    displayName: m['displayName'] as String? ?? '',
    email: m['email'] as String? ?? '',
    country: m['country'] as String? ?? m['selectedCountry'] as String?,
    status: m['status'] as String?,
    applicationCount: m['applicationCount'] as int? ?? 0,
    documentCount: m['documentCount'] as int? ?? 0,
    lastLoginAt: m['lastLoginAt'] as String?,
    createdAt: m['createdAt'] as String?,
  );
}

class ConsultantInsights {
  final int totalStudents;
  final int totalApplications;
  final int verifiedStudents;
  final Map<String, int> eligibilityDistribution;
  final List<Map<String, dynamic>> topDestinations;

  const ConsultantInsights({
    this.totalStudents = 0,
    this.totalApplications = 0,
    this.verifiedStudents = 0,
    this.eligibilityDistribution = const {},
    this.topDestinations = const [],
  });

  factory ConsultantInsights.fromMap(Map<String, dynamic> m) => ConsultantInsights(
    totalStudents: (m['overview']?['totalStudents'] as int?) ?? 0,
    totalApplications: (m['overview']?['totalApplications'] as int?) ?? 0,
    verifiedStudents: (m['overview']?['verifiedStudents'] as int?) ?? 0,
    eligibilityDistribution: (m['eligibilityDistribution'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, (v as num).toInt())) ?? {},
    topDestinations: ((m['topDestinations'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>(),
  );
}

class PendingDocument {
  final String id;
  final String? documentType;
  final String? createdAt;
  final int? aiConfidence;
  final Map<String, dynamic>? user;

  const PendingDocument({
    required this.id,
    this.documentType,
    this.createdAt,
    this.aiConfidence,
    this.user,
  });

  factory PendingDocument.fromMap(Map<String, dynamic> m) => PendingDocument(
    id: m['id'] as String? ?? '',
    documentType: m['documentType'] as String? ?? m['type'] as String?,
    createdAt: m['createdAt'] as String?,
    aiConfidence: m['aiConfidence'] as int?,
    user: m['user'] as Map<String, dynamic>?,
  );
}

class ConsultantState {
  final List<ConsultantStudent> students;
  final List<PendingDocument> pendingDocuments;
  final ConsultantInsights insights;
  final bool isLoading;
  final String? error;

  const ConsultantState({
    this.students = const [],
    this.pendingDocuments = const [],
    this.insights = const ConsultantInsights(),
    this.isLoading = false,
    this.error,
  });

  ConsultantState copyWith({
    List<ConsultantStudent>? students,
    List<PendingDocument>? pendingDocuments,
    ConsultantInsights? insights,
    bool? isLoading,
    String? error,
  }) {
    return ConsultantState(
      students: students ?? this.students,
      pendingDocuments: pendingDocuments ?? this.pendingDocuments,
      insights: insights ?? this.insights,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ConsultantNotifier extends StateNotifier<ConsultantState> {
  final ApiService _api;

  ConsultantNotifier(this._api) : super(const ConsultantState());

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final studentsData = await _api.getStudents();
      final insightsData = await _api.getConsultantInsights();
      final pendingDocsData = await _api.getPendingDocuments();

      state = state.copyWith(
        students: ((studentsData['students'] as List<dynamic>?) ?? [])
            .map((s) => ConsultantStudent.fromMap(s as Map<String, dynamic>)).toList(),
        insights: ConsultantInsights.fromMap(insightsData),
        pendingDocuments: ((pendingDocsData as List<dynamic>))
            .map((d) => PendingDocument.fromMap(d as Map<String, dynamic>)).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> verifyDocument(String id, String status) async {
    try {
      await _api.verifyDocument(id, status);
      await loadAll();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final consultantProvider = StateNotifierProvider<ConsultantNotifier, ConsultantState>((ref) {
  final api = ref.watch(apiServiceProvider);
  return ConsultantNotifier(api);
});
