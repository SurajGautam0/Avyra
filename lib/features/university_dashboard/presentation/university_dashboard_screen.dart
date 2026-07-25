import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../authentication/presentation/auth_provider.dart';
import 'university_dashboard_provider.dart';

class UniversityDashboardScreen extends ConsumerStatefulWidget {
  const UniversityDashboardScreen({super.key});

  @override
  ConsumerState<UniversityDashboardScreen> createState() => _UniversityDashboardScreenState();
}

class _UniversityDashboardScreenState extends ConsumerState<UniversityDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(universityDashboardProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    if (authState.user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48, color: Color(0xFFBDBDBD)),
              const SizedBox(height: 16),
              Text('Login required', style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF757575))),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.go('/login'), child: const Text('Go to Login')),
            ],
          ),
        ),
      );
    }

    final state = ref.watch(universityDashboardProvider);
    final ov = state.overview;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: () => ref.read(universityDashboardProvider.notifier).load(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverAppBar(
              expandedHeight: 80,
              pinned: true,
              backgroundColor: const Color(0xFF1565C0),
              title: Text('University Dashboard', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (state.isLoading)
                    const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
                  else ...[
                    _buildStatGrid(ov),
                    const SizedBox(height: 24),
                    if (state.applicationStages.isNotEmpty) ...[
                      _buildSectionTitle('Application Stages'),
                      const SizedBox(height: 8),
                      _buildBarChart(state.applicationStages, 'status', 'count', const Color(0xFF7C3AED)),
                    ],
                    const SizedBox(height: 24),
                    if (state.applicationsByUniversity.isNotEmpty) ...[
                      _buildSectionTitle('Applications by University'),
                      const SizedBox(height: 8),
                      _buildBarChart(state.applicationsByUniversity, 'name', 'count', const Color(0xFF1565C0)),
                    ],
                    const SizedBox(height: 24),
                    if (state.universities.isNotEmpty) ...[
                      _buildSectionTitle('University List'),
                      const SizedBox(height: 8),
                      _buildUniversityTable(state.universities),
                    ],
                    const SizedBox(height: 32),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatGrid(Map<String, dynamic> ov) {
    final stats = [
      ('Universities', _v(ov['totalUniversities']), Icons.school_outlined, const Color(0xFF1565C0)),
      ('Total Capacity', _v(ov['totalCapacity']), Icons.people_outline, const Color(0xFF10B981)),
      ('Applications', _v(ov['totalApplications']), Icons.assignment_outlined, const Color(0xFF7C3AED)),
      ('Fill Rate', '${_v(ov['fillRate'])}%', Icons.pie_chart_outline, const Color(0xFFF59E0B)),
      ('Documents', _v(ov['totalDocuments']), Icons.description_outlined, const Color(0xFF06B6D4)),
      ('Scholarships', _v(ov['totalScholarships']), Icons.emoji_events_outlined, const Color(0xFF10B981)),
    ];
    return Column(
      children: [
        for (var i = 0; i < stats.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: _StatCard(label: stats[i].$1, value: stats[i].$2, icon: stats[i].$3, color: stats[i].$4)),
              const SizedBox(width: 12),
              if (i + 1 < stats.length)
                Expanded(child: _StatCard(label: stats[i + 1].$1, value: stats[i + 1].$2, icon: stats[i + 1].$3, color: stats[i + 1].$4)),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  String _v(dynamic v) => v?.toString() ?? '0';

  Widget _buildSectionTitle(String title) {
    return Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF212121)));
  }

  double _toDouble(dynamic v) => (v as num?)?.toDouble() ?? 0;

  Widget _buildBarChart(List<Map<String, dynamic>> data, String labelKey, String valueKey, Color barColor) {
    final maxVal = data.fold<double>(0, (m, d) => _toDouble(d[valueKey]) > m ? _toDouble(d[valueKey]) : m);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        children: data.map((d) {
          final label = d[labelKey] as String? ?? '';
          final val = _toDouble(d[valueKey]);
          final pct = maxVal > 0 ? val / maxVal : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(width: 140, child: Text(label, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF616161)))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 18,
                      backgroundColor: const Color(0xFFEEEEEE),
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 40, child: Text(val.toStringAsFixed(0), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF212121)))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUniversityTable(List<Map<String, dynamic>> unis) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        children: unis.map((u) {
          final name = u['name'] as String? ?? 'N/A';
          final country = u['country'] as String? ?? '';
          final rank = u['rank'] as String? ?? '';
          final apps = u['applications'] as int? ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: const Color(0xFF1565C0).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.school_outlined, size: 18, color: Color(0xFF1565C0)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF212121))),
                      Text('$country${rank.isNotEmpty ? ' • $rank' : ''}', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9E9E9E))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(4)),
                  child: Text('$apps apps', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF1565C0))),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF212121))),
                Text(label, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF757575))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
