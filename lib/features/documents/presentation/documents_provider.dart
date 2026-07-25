import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

class DocumentsData {
  final List<Map<String, dynamic>> documents;
  final int uploaded;
  final int total;
  final bool isLoading;
  final String? error;

  const DocumentsData({
    this.documents = const [],
    this.uploaded = 0,
    this.total = 7,
    this.isLoading = false,
    this.error,
  });

  DocumentsData copyWith({
    List<Map<String, dynamic>>? documents,
    int? uploaded,
    int? total,
    bool? isLoading,
    String? error,
  }) {
    return DocumentsData(
      documents: documents ?? this.documents,
      uploaded: uploaded ?? this.uploaded,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DocumentsNotifier extends StateNotifier<DocumentsData> {
  final ApiService _api;

  DocumentsNotifier(this._api) : super(const DocumentsData());

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.getDocuments();
      final docs = (data['documents'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
      state = state.copyWith(
        documents: docs,
        uploaded: (data['uploaded'] as int?) ?? docs.length,
        total: (data['total'] as int?) ?? docs.length,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> delete(String id) async {
    try {
      await _api.deleteDocument(id);
      await load();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final documentsProvider = StateNotifierProvider<DocumentsNotifier, DocumentsData>((ref) {
  final api = ref.watch(apiServiceProvider);
  return DocumentsNotifier(api);
});
