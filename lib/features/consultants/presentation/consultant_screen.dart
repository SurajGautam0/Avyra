import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'consultant_provider.dart';
import '../../../core/theme/app_colors.dart';

class ConsultantScreen extends ConsumerStatefulWidget {
  const ConsultantScreen({super.key});

  @override
  ConsumerState<ConsultantScreen> createState() => _ConsultantScreenState();
}

class _ConsultantScreenState extends ConsumerState<ConsultantScreen> {
  String _search = '';
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(consultantProvider.notifier).loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consultantProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text('Consultant Portal', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: TabBar(
          onTap: (i) => setState(() => _tabIndex = i),
          labelColor: const Color(0xFF2563EB),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF2563EB),
          tabs: const [
            Tab(text: 'Students'),
            Tab(text: 'Documents'),
            Tab(text: 'Insights'),
          ],
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text('Error: ${state.error}'))
              : IndexedStack(
                  index: _tabIndex,
                  children: [
                    _buildStudentsTab(state),
                    _buildDocumentsTab(state),
                    _buildInsightsTab(state),
                  ],
                ),
    );
  }

  Widget _buildStudentsTab(ConsultantState state) {
    final filtered = state.students.where((s) =>
      _search.isEmpty || s.displayName.toLowerCase().contains(_search.toLowerCase()) || s.email.toLowerCase().contains(_search.toLowerCase())
    ).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search students...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No students found'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final s = filtered[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFEEF2FF),
                          child: Text(
                            s.displayName.isNotEmpty ? s.displayName[0].toUpperCase() : '?',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF2563EB)),
                          ),
                        ),
                        title: Text(s.displayName, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('${s.email} · ${s.applicationCount} apps · ${s.documentCount} docs', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
                        trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFFBDBDBD)),
                        onTap: () => context.push('/consultant/student/${s.id}'),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDocumentsTab(ConsultantState state) {
    final docs = state.pendingDocuments;
    if (docs.isEmpty) {
      return const Center(child: Text('No pending documents'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      itemBuilder: (context, i) {
        final d = docs[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.description_outlined, size: 18, color: Color(0xFFD97706)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.user?['displayName'] as String? ?? 'Unknown', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(d.documentType ?? 'Document', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    if (d.aiConfidence != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (d.aiConfidence ?? 0) > 80 ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('${d.aiConfidence}%', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => ref.read(consultantProvider.notifier).verifyDocument(d.id, 'verified'),
                      icon: const Icon(Icons.check_circle_outline, size: 16),
                      label: const Text('Approve'),
                      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF059669), side: const BorderSide(color: Color(0xFF059669))),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => ref.read(consultantProvider.notifier).verifyDocument(d.id, 'rejected'),
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFEF4444), side: const BorderSide(color: Color(0xFFEF4444))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsightsTab(ConsultantState state) {
    final i = state.insights;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _statCard('Students', i.totalStudents.toString(), const Color(0xFF2563EB), Icons.people_outline),
            const SizedBox(width: 12),
            _statCard('Applications', i.totalApplications.toString(), const Color(0xFF7C3AED), Icons.article_outlined),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _statCard('Verified', i.verifiedStudents.toString(), const Color(0xFF059669), Icons.verified_outlined),
            const SizedBox(width: 12),
            _statCard('Countries', i.topDestinations.length.toString(), const Color(0xFFD97706), Icons.public_outlined),
          ],
        ),
        const SizedBox(height: 24),
        Text('Eligibility Distribution', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        if (i.eligibilityDistribution.isNotEmpty)
          ...i.eligibilityDistribution.entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Text(e.key, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: e.value / (i.totalStudents > 0 ? i.totalStudents : 1),
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(e.value.toString(), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          )),
        const SizedBox(height: 24),
        Text('Top Destinations', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ...i.topDestinations.map((d) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.public_rounded, size: 18, color: Color(0xFF2563EB)),
          title: Text(d['name'] as String? ?? '', style: GoogleFonts.inter(fontSize: 14)),
          trailing: Text('${d['count']} students', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
        )),
      ],
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A))),
            Text(label, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}
