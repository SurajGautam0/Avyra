import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import 'home_provider.dart';
import 'widgets/activity_feed.dart';
import 'widgets/ai_insight_banner.dart';
import 'widgets/application_tracker.dart';
import 'widgets/deadline_card.dart';
import 'widgets/document_summary.dart';
import 'widgets/filter_bar.dart';
import 'widgets/home_header.dart';
import 'widgets/insight_card.dart';
import 'widgets/journey_card.dart';
import 'widgets/metrics.dart';
import 'widgets/next_action_banner.dart';
import 'widgets/quick_actions.dart';
import 'widgets/readiness_hero.dart';
import 'widgets/scholarship_discovery.dart';
import 'widgets/section_header.dart';
import 'widgets/session_card.dart';
import 'widgets/task_card.dart';
import 'widgets/university_carousel.dart';

/// Tabs available on the home screen filter bar.
///
/// Using an enum instead of a raw index makes `_buildFilteredContent`
/// self-documenting and prevents out-of-range/typo bugs when a new
/// tab is added.
enum HomeFilterTab {
  overview('Overview'),
  matches('Matches'),
  deadlines('Deadlines'),
  visa('Visa');

  const HomeFilterTab(this.label);
  final String label;
}

class RedesignedHomeScreen extends ConsumerStatefulWidget {
  const RedesignedHomeScreen({super.key});

  @override
  ConsumerState<RedesignedHomeScreen> createState() => _RedesignedHomeScreenState();
}

class _RedesignedHomeScreenState extends ConsumerState<RedesignedHomeScreen> {
  HomeFilterTab _selectedFilter = HomeFilterTab.overview;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeProvider.notifier).loadData());
  }

  Future<void> _onRefresh() async {
    await ref.read(homeProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Scoping the overlay style to this screen (rather than calling
      // SystemChrome.setSystemUIOverlayStyle imperatively in initState)
      // means it's automatically restored when navigating away, and
      // reapplied correctly if this screen is pushed back on top.
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppColors.primaryBlue,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: HomeHeader(greeting: _greeting)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const ReadinessHero()
                        .animate()
                        .fadeIn(duration: 450.ms)
                        .slideY(begin: 0.06, duration: 450.ms, curve: Curves.easeOutCubic),
                    const SizedBox(height: 20),
                    const QuickActionsRow()
                        .animate(delay: 80.ms)
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.05, duration: 400.ms),
                    const SizedBox(height: 24),
                    HomeFilterBar(
                      filters: HomeFilterTab.values.map((f) => f.label).toList(growable: false),
                      selected: _selectedFilter.index,
                      onSelect: (i) => setState(
                            () => _selectedFilter = HomeFilterTab.values[i],
                      ),
                    ).animate(delay: 120.ms).fadeIn(duration: 350.ms),
                    const SizedBox(height: 20),
                    ..._buildFilteredContent(_selectedFilter),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFilteredContent(HomeFilterTab tab) {
    final homeData = ref.watch(homeProvider);

    switch (tab) {
      case HomeFilterTab.matches:
        if (homeData.isLoading) {
          return const [Center(child: CircularProgressIndicator())];
        }
        return [
          const HomeSectionHeader(title: 'Top AI matches', action: 'View all'),
          const SizedBox(height: 14),
          UniversityCarousel(universities: homeData.universities),
          const SizedBox(height: 24),
          InsightCard(),
        ];

      case HomeFilterTab.deadlines:
        if (homeData.isLoading) {
          return [const Center(child: CircularProgressIndicator())];
        }
        return [
          for (final app in homeData.universities.take(3)) ...[
            DeadlineCard(
              university: app['name'] ?? 'University',
              daysLeft: (app['deadlineDays'] as int?) ?? 30,
              date: app['deadline'] ?? 'TBC',
              progress: (app['progress'] as num?)?.toDouble() ?? 0.5,
            ),
            const SizedBox(height: 12),
          ],
        ];

      case HomeFilterTab.visa:
        return [
          MetricRow(
            scholarshipsAward: '\$${_formatNumber(homeData.scholarships.where((s) => s['awarded'] == true).fold<double>(0, (sum, s) => sum + ((s['amount'] as num?)?.toDouble() ?? 0)))}',
            visaScore: '${((homeData.activities.where((a) => a['type'] == 'visa').length / 5).clamp(0, 1) * 100).toInt()}%',
            completionRate: '${(homeData.documentUploaded / (homeData.documentTotal == 0 ? 1 : homeData.documentTotal) * 100).toInt()}%',
          ),
          const SizedBox(height: 20),
          JourneyCard(),
          const SizedBox(height: 20),
          SessionCard(),
        ];

      case HomeFilterTab.overview:
        if (homeData.isLoading) {
          return [const Center(child: CircularProgressIndicator())];
        }
        return [
          ApplicationTracker(count: homeData.applicationCount, total: homeData.totalApplications),
          const SizedBox(height: 16),
          NextActionBanner(),
          const SizedBox(height: 20),
          MetricRow(
            scholarshipsAward: '\$${_formatNumber(homeData.scholarships.where((s) => s['awarded'] == true).fold<double>(0, (sum, s) => sum + ((s['amount'] as num?)?.toDouble() ?? 0)))}',
            visaScore: '${((homeData.activities.where((a) => a['type'] == 'visa').length / 5).clamp(0, 1) * 100).toInt()}%',
            completionRate: '${(homeData.documentUploaded / (homeData.documentTotal == 0 ? 1 : homeData.documentTotal) * 100).toInt()}%',
          ),
          const SizedBox(height: 20),
          AiInsightBanner(),
          const SizedBox(height: 24),
          const HomeSectionHeader(title: 'Recommended universities', action: 'See all'),
          const SizedBox(height: 14),
          UniversityCarousel(universities: homeData.universities),
          const SizedBox(height: 28),
          const HomeSectionHeader(title: 'Matching scholarships', action: 'View all'),
          const SizedBox(height: 14),
          ScholarshipDiscovery(scholarships: homeData.scholarships),
          const SizedBox(height: 28),
          const HomeSectionHeader(title: "Today's tasks", action: '3 pending'),
          const SizedBox(height: 14),
          TaskCard(
            icon: Icons.upload_file_rounded,
            iconColor: AppColors.primaryBlue,
            iconBg: const Color(0xFFEFF6FF),
            title: 'Upload IELTS certificate',
            subtitle: 'Adds +12 pts to readiness score',
            tag: 'High impact',
            tagColor: AppColors.primaryBlue,
            isDone: false,
          ),
          const SizedBox(height: 10),
          TaskCard(
            icon: Icons.edit_document,
            iconColor: AppColors.warning,
            iconBg: const Color(0xFFFEF3C7),
            title: 'Finalize SOP draft',
            subtitle: 'AI review improved match to 85%',
            tag: 'AI ready',
            tagColor: AppColors.warning,
            isDone: false,
          ),
          const SizedBox(height: 10),
          TaskCard(
            icon: Icons.videocam_rounded,
            iconColor: AppColors.success,
            iconBg: const Color(0xFFD1FAE5),
            title: 'Advisor session \u2014 Dr. Priya Sharma',
            subtitle: 'Tomorrow \u00B7 10:00 AM \u00B7 Visa strategy',
            tag: 'Confirmed',
            tagColor: AppColors.success,
            isDone: true,
          ),
          const SizedBox(height: 24),
          JourneyCard(),
          const SizedBox(height: 28),
          HomeSectionHeader(title: 'Document checklist', action: '${homeData.documentUploaded}/${homeData.documentTotal} done'),
          const SizedBox(height: 14),
          DocumentSummary(uploaded: homeData.documentUploaded, total: homeData.documentTotal),
          const SizedBox(height: 28),
          const HomeSectionHeader(title: 'Recent activity', action: ''),
          const SizedBox(height: 14),
          ActivityFeed(activities: homeData.activities),
          const SizedBox(height: 24),
          SessionCard(),
        ];
    }
  }

  String _formatNumber(num n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toStringAsFixed(0);
  }
}