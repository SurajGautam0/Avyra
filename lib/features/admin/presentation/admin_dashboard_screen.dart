import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../authentication/presentation/auth_provider.dart';
import 'admin_dashboard_provider.dart';
import 'widgets/admin_stat_card.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(adminDashboardProvider.notifier).load());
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

    final state = ref.watch(adminDashboardProvider);
    final ov = state.overview;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: () => ref.read(adminDashboardProvider.notifier).load(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverAppBar(
              expandedHeight: 80,
              pinned: true,
              backgroundColor: const Color(0xFF1565C0),
              title: Text('Admin Dashboard', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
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
                    if (state.roleDistribution.isNotEmpty) ...[
                      _buildSectionTitle('User Roles'),
                      const SizedBox(height: 8),
                      _buildBarChart(state.roleDistribution, 'role', 'count', const Color(0xFF1565C0)),
                    ],
                    const SizedBox(height: 24),
                    if (state.applicationStages.isNotEmpty) ...[
                      _buildSectionTitle('Application Stages'),
                      const SizedBox(height: 8),
                      _buildBarChart(state.applicationStages, 'status', 'count', const Color(0xFF7C3AED)),
                    ],
                    const SizedBox(height: 24),
                    if (state.monthlySignups.isNotEmpty) ...[
                      _buildSectionTitle('Monthly Signups'),
                      const SizedBox(height: 8),
                      _buildLineChart(state.monthlySignups, 'month', 'count', const Color(0xFF10B981)),
                    ],
                    const SizedBox(height: 24),
                    if (state.monthlyApplications.isNotEmpty) ...[
                      _buildSectionTitle('Monthly Applications'),
                      const SizedBox(height: 8),
                      _buildLineChart(state.monthlyApplications, 'month', 'count', const Color(0xFF2563EB)),
                    ],
                    const SizedBox(height: 24),
                    if (state.recentAuditLogs.isNotEmpty) ...[
                      _buildSectionTitle('Recent Activity'),
                      const SizedBox(height: 8),
                      _buildAuditLogTable(state.recentAuditLogs),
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
      ('Total Users', _v(ov['totalUsers']), Icons.people_outline, const Color(0xFF1565C0), null),
      ('Active Today', _v(ov['activeToday']), Icons.trending_up, const Color(0xFF10B981), null),
      ('Applications', _v(ov['totalApplications']), Icons.assignment_outlined, const Color(0xFF7C3AED), null),
      ('Documents', _v(ov['totalDocuments']), Icons.description_outlined, const Color(0xFFF59E0B), null),
      ('Universities', _v(ov['totalUniversities']), Icons.school_outlined, const Color(0xFF06B6D4), null),
      ('Pending KYC', _v(ov['pendingKyc']), Icons.verified_outlined, const Color(0xFFEF4444), null),
    ];
    return Column(
      children: [
        for (var i = 0; i < stats.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: AdminStatCard(label: stats[i].$1, value: stats[i].$2, icon: stats[i].$3, color: stats[i].$4, subtitle: stats[i].$5)),
              const SizedBox(width: 12),
              if (i + 1 < stats.length)
                Expanded(child: AdminStatCard(label: stats[i + 1].$1, value: stats[i + 1].$2, icon: stats[i + 1].$3, color: stats[i + 1].$4, subtitle: stats[i + 1].$5)),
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
                SizedBox(width: 100, child: Text(label, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF616161)))),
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

  Widget _buildLineChart(List<Map<String, dynamic>> data, String labelKey, String valueKey, Color lineColor) {
    final maxVal = data.fold<double>(0, (m, d) => _toDouble(d[valueKey]) > m ? _toDouble(d[valueKey]) : m);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: data.map((d) {
          final label = d[labelKey] as String? ?? '';
          final val = (d[valueKey] as num?)?.toDouble() ?? 0;
          final pct = maxVal > 0 ? val / maxVal : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(width: 70, child: Text(label, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9E9E9E)))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 14,
                      backgroundColor: const Color(0xFFEEEEEE),
                      valueColor: AlwaysStoppedAnimation<Color>(lineColor),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(width: 30, child: Text(val.toStringAsFixed(0), style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF212121)))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAuditLogTable(List<Map<String, dynamic>> logs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: Column(
        children: logs.map((l) {
          final user = l['user'] as Map<String, dynamic>?;
          final name = user?['displayName'] as String? ?? l['userId'] as String? ?? 'N/A';
          final action = l['action'] as String? ?? '';
          final severity = l['severity'] as String? ?? 'info';
          final color = severity == 'warning' ? const Color(0xFFF59E0B) : severity == 'error' ? const Color(0xFFEF4444) : const Color(0xFF757575);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(action, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF212121))),
                      Text(name, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9E9E9E))),
                    ],
                  ),
                ),
                Text(l['createdAt']?.toString().substring(0, 10) ?? '', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFBDBDBD))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
