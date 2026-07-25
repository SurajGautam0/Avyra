import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
  final Dio _dio;
  String? _token;

  ApiService({Dio? dio, String? token})
      : _token = token,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: ApiConstants.timeoutDuration,
                receiveTimeout: ApiConstants.timeoutDuration,
                headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        handler.next(options);
      },
      onError: (e, handler) => handler.next(e),
    ));
  }

  void setToken(String? token) => _token = token;

  Map<String, dynamic> _handleResponse(Response r) => r.data as Map<String, dynamic>;
  // Auth
  Future<Map<String, dynamic>> register(String email, String password, String displayName) async {
    final r = await _dio.post('/auth/register', data: {'email': email, 'password': password, 'displayName': displayName});
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await _dio.post('/auth/login', data: {'email': email, 'password': password});
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> getProfile() async {
    final r = await _dio.get('/auth/me');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final r = await _dio.put('/auth/profile', data: data);
    return _handleResponse(r);
  }

  // Countries
  Future<List<dynamic>> getCountries() async {
    final r = await _dio.get('/countries');
    final d = _handleResponse(r);
    return d['countries'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> selectCountries(List<String> countries) async {
    final r = await _dio.put('/countries/select', data: {'selectedCountries': countries});
    return _handleResponse(r);
  }

  // KYC
  Future<Map<String, dynamic>> getKycStatus() async {
    final r = await _dio.get('/kyc/status');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> uploadKycDocument(String filePath, String documentType) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'documentType': documentType,
    });
    final r = await _dio.post('/kyc/upload', data: form);
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> submitKyc() async {
    final r = await _dio.post('/kyc/submit');
    return _handleResponse(r);
  }

  // Universities
  Future<List<dynamic>> getUniversities({String? country, String? search}) async {
    final params = <String, dynamic>{};
    if (country != null) params['country'] = country;
    if (search != null) params['search'] = search;
    final r = await _dio.get('/universities', queryParameters: params);
    final d = _handleResponse(r);
    return d['universities'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> getUniversity(String id) async {
    final r = await _dio.get('/universities/$id');
    return _handleResponse(r);
  }

  // Applications
  Future<Map<String, dynamic>> getApplications() async {
    final r = await _dio.get('/applications');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> createApplication(String universityName, String courseName, {String? intake}) async {
    final r = await _dio.post('/applications', data: {'universityName': universityName, 'courseName': courseName, 'intake': intake});
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> updateApplicationStage(String id, int stageIndex, String status) async {
    final r = await _dio.put('/applications/$id/stage', data: {'stageIndex': stageIndex, 'status': status});
    return _handleResponse(r);
  }

  // Documents
  Future<Map<String, dynamic>> getDocuments() async {
    final r = await _dio.get('/documents');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> uploadDocument(String filePath, {String? category, String? type}) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      if (category != null) 'category': category,
      if (type != null) 'type': type,
    });
    final r = await _dio.post('/documents/upload', data: form);
    return _handleResponse(r);
  }

  Future<void> deleteDocument(String id) async {
    await _dio.delete('/documents/$id');
  }

  // Scholarships
  Future<List<dynamic>> getScholarships({String? country, String? degree}) async {
    final params = <String, dynamic>{};
    if (country != null) params['country'] = country;
    if (degree != null) params['degree'] = degree;
    final r = await _dio.get('/scholarships', queryParameters: params);
    final d = _handleResponse(r);
    return d['scholarships'] as List<dynamic>;
  }

  // Visa
  Future<Map<String, dynamic>> getVisaChecklist({String? country}) async {
    final params = <String, dynamic>{};
    if (country != null) params['country'] = country;
    final r = await _dio.get('/visa/checklist', queryParameters: params);
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> updateVisaItem(String itemId, String status) async {
    final r = await _dio.put('/visa/checklist/item', data: {'itemId': itemId, 'status': status});
    return _handleResponse(r);
  }

  // Activity
  Future<List<dynamic>> getActivities() async {
    final r = await _dio.get('/activity');
    final d = _handleResponse(r);
    return d['activities'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> createActivity(String title, {String? description, String? type, String? icon}) async {
    final r = await _dio.post('/activity', data: {
      'title': title,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (icon != null) 'icon': icon,
    });
    return _handleResponse(r);
  }

  // Consultant
  Future<Map<String, dynamic>> getStudents({String? status, String? search}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    if (search != null) params['search'] = search;
    final r = await _dio.get('/consultant/crm/students', queryParameters: params);
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> getStudentDetail(String id) async {
    final r = await _dio.get('/consultant/crm/students/$id');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> getConsultantInsights() async {
    final r = await _dio.get('/consultant/insights');
    return _handleResponse(r);
  }

  Future<List<dynamic>> getPendingDocuments() async {
    final r = await _dio.get('/consultant/documents/pending');
    final d = _handleResponse(r);
    return d['queue'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> verifyDocument(String id, String status, {String? notes}) async {
    final r = await _dio.put('/consultant/documents/$id/verify', data: {'status': status, if (notes != null) 'notes': notes});
    return _handleResponse(r);
  }

  // Admin
  Future<Map<String, dynamic>> getAdminMonitoring() async {
    final r = await _dio.get('/admin/ai/monitoring');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> getAdminDashboard() async {
    final r = await _dio.get('/admin/dashboard');
    return _handleResponse(r);
  }

  // University Dashboard
  Future<Map<String, dynamic>> getUniversityDashboard() async {
    final r = await _dio.get('/universities/dashboard');
    return _handleResponse(r);
  }

  // Messages
  Future<Map<String, dynamic>> getConversations() async {
    final r = await _dio.get('/messages/conversations');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> getConversationMessages(String id) async {
    final r = await _dio.get('/messages/conversations/$id');
    return _handleResponse(r);
  }

  Future<Map<String, dynamic>> startConversation(String receiverId, {String? initialText}) async {
    final r = await _dio.post('/messages/conversations', data: {'receiverId': receiverId, 'text': initialText ?? ''});
    return _handleResponse(r);
  }

  // Notifications
  Future<List<dynamic>> getNotifications() async {
    final r = await _dio.get('/notifications');
    final d = _handleResponse(r);
    return d['notifications'] as List<dynamic>;
  }
}
