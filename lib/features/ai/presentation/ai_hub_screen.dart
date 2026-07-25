import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_filter_chips.dart';
import '../../../core/widgets/chat_input_bar.dart';

class AiHubScreen extends StatefulWidget {
  const AiHubScreen({super.key});

  @override
  State<AiHubScreen> createState() => _AiHubScreenState();
}

class _AiHubScreenState extends State<AiHubScreen> {
  int _selectedFilterIndex = 0;
  final _filters = ['Chat', 'Brief', 'SOP', 'Visa', 'Docs'];
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Column(
        children: [
          _AiHeader(
            filters: _filters,
            selectedIndex: _selectedFilterIndex,
            onFilterSelected: (i) => setState(() => _selectedFilterIndex = i),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                _AssistantIntro(),
                const SizedBox(height: 20),
                _DailyBriefCard(),
                const SizedBox(height: 20),
                _UserBubble(
                  text: 'What are my chances at University of Melbourne MBA?',
                ),
                const SizedBox(height: 14),
                _AssistantAnalysisCard(),
                const SizedBox(height: 14),
                _SuggestedPrompts(),
              ],
            ),
          ),
          ChatInputBar(
            controller: _messageController,
            hintText: 'Ask EduBot about universities, visas, or documents...',
          ),
        ],
      ),
    );
  }
}

class _AiHeader extends StatelessWidget {
  final List<String> filters;
  final int selectedIndex;
  final ValueChanged<int> onFilterSelected;

  const _AiHeader({
    required this.filters,
    required this.selectedIndex,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        border: const Border(bottom: BorderSide(color: AppColors.lightBorder)),
        boxShadow: AppColors.cardShadow,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EduBot AI', style: AppTypography.title(context)),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Online · Australia specialist',
                              style: AppTypography.caption(context, color: AppColors.success),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.history_rounded, color: AppColors.textSecondaryLight),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppFilterChips(
                filters: filters,
                selectedIndex: selectedIndex,
                onSelected: onFilterSelected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssistantIntro extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppColors.elevatedShadow,
          ),
          child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 14),
        Text('Hello, Sarah', style: AppTypography.headline(context)),
        const SizedBox(height: 4),
        Text(
          'Your profile has been analyzed. Here is your daily brief.',
          textAlign: TextAlign.center,
          style: AppTypography.caption(context),
        ),
      ],
    );
  }
}

class _DailyBriefCard extends StatelessWidget {
  static const _items = [
    (Icons.schedule_rounded, AppColors.warning, 'University of Melbourne deadline in 12 days — upload IELTS to proceed.'),
    (Icons.emoji_events_outlined, AppColors.primaryBlue, 'New match: Melbourne Research Scholarship — 92% eligibility.'),
    (Icons.trending_up_rounded, AppColors.success, 'Readiness score increased 6 points this week.'),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Today\'s brief', style: AppTypography.overline(context)),
              Text('Jul 22', style: AppTypography.caption(context)),
            ],
          ),
          const SizedBox(height: 14),
          ..._items.map((item) {
            final isLast = item == _items.last;
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: item.$2.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.$1, size: 16, color: item.$2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.$3, style: AppTypography.bodyMedium(context)),
                    ),
                  ],
                ),
                if (!isLast) ...[
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.lightBorder, height: 1),
                  const SizedBox(height: 12),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  final String text;
  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(4),
          ),
          boxShadow: AppColors.elevatedShadow,
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _AssistantAnalysisCard extends StatelessWidget {
  static const _points = [
    (Icons.check_circle_outline_rounded, AppColors.success, 'GPA 3.6/4.0 — above 3.0 minimum'),
    (Icons.check_circle_outline_rounded, AppColors.success, 'IELTS 7.5 — meets requirement'),
    (Icons.info_outline_rounded, AppColors.warning, 'Work experience — 2 years (3+ recommended)'),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile analysis', style: AppTypography.title(context)),
          const SizedBox(height: 4),
          Text(
            'Based on your current credentials for Melbourne MBA:',
            style: AppTypography.caption(context),
          ),
          const SizedBox(height: 14),
          ..._points.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(p.$1, size: 18, color: p.$2),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.$3, style: AppTypography.bodyMedium(context))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
                side: const BorderSide(color: AppColors.lightBorder),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusSm),
                ),
              ),
              onPressed: () {},
              child: Text(
                'View detailed report',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedPrompts extends StatelessWidget {
  static const _prompts = [
    'Compare my top 3 universities',
    'Draft SOP introduction',
    'Visa interview tips',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Suggested prompts', style: AppTypography.label(context)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _prompts.map((prompt) {
            return ActionChip(
              label: Text(prompt),
              labelStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
              backgroundColor: AppColors.lightSurface,
              side: const BorderSide(color: AppColors.lightBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onPressed: () {},
            );
          }).toList(),
        ),
      ],
    );
  }
}
