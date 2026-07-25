import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';

class StudentDetailScreen extends ConsumerStatefulWidget {
  final String studentId;
  const StudentDetailScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends ConsumerState<StudentDetailScreen> {
  Map<String, dynamic>? _student;
  List<Map<String, dynamic>> _applications = [];
  List<Map<String, dynamic>> _documents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.getStudentDetail(widget.studentId);
      if (mounted) {
        setState(() {
          _student = data['student'] as Map<String, dynamic>?;
          _applications = ((data['applications'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>();
          _documents = ((data['documents'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(_student?['displayName'] as String? ?? 'Student Details', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _student == null
              ? const Center(child: Text('Student not found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: const Color(0xFFEEF2FF),
                              child: Text(
                                (_student!['displayName'] as String? ?? '?')[0].toUpperCase(),
                                style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w600, color: const Color(0xFF2563EB)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(_student!['displayName'] as String? ?? '', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600)),
                            Text(_student!['email'] as String? ?? '', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _chip('${_applications.length} Applications'),
                                const SizedBox(width: 8),
                                _chip('${_documents.length} Documents'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Applications', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    ..._applications.map((a) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        title: Text(a['universityName'] as String? ?? '', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                        subtitle: Text('${a['courseName'] as String? ?? ''} · ${a['status'] as String? ?? ''}'),
                        trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFFBDBDBD)),
                      ),
                    )),
                    const SizedBox(height: 20),
                    Text('Documents', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    ..._documents.map((d) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: const Icon(Icons.description_outlined, color: Color(0xFF2563EB)),
                        title: Text(d['type'] as String? ?? d['name'] as String? ?? 'Document', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                        subtitle: Text(d['status'] as String? ?? ''),
                        trailing: d['status'] == 'verified'
                            ? const Icon(Icons.check_circle, color: Color(0xFF059669))
                            : const Icon(Icons.access_time, color: Color(0xFFD97706)),
                      ),
                    )),
                  ],
                ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF2563EB), fontWeight: FontWeight.w600)),
    );
  }
}
