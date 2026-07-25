import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiInsightBanner extends StatefulWidget {
  const AiInsightBanner({super.key});

  @override
  State<AiInsightBanner> createState() => _AiInsightBannerState();
}

class _AiInsightBannerState extends State<AiInsightBanner> {
  int _currentIndex = 0;

  final List<_AiInsight> _insights = const [
    _AiInsight(
      icon: Icons.trending_up_rounded,
      label: 'Match boost',
      message: 'Uploading your transcript increases University of Melbourne match to 97%',
      tag: '+12%',
      tagColor: Color(0xFF059669),
      bgColor: Color(0xFFF0FDF4),
      borderColor: Color(0xFFBBF7D0),
    ),
    _AiInsight(
      icon: Icons.school_rounded,
      label: 'Deadline alert',
      message: 'Melbourne closes Dec 15 — similar profiles improved with IELTS 7.5+',
      tag: '12 days',
      tagColor: Color(0xFFDC2626),
      bgColor: Color(0xFFFEF2F2),
      borderColor: Color(0xFFFECACA),
    ),
    _AiInsight(
      icon: Icons.emoji_events_rounded,
      label: 'Scholarship tip',
      message: 'You qualify for the Melbourne International Award — up to \$15,000',
      tag: 'Apply',
      tagColor: Color(0xFFD97706),
      bgColor: Color(0xFFFFFBEB),
      borderColor: Color(0xFFFDE68A),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startRotation();
  }

  void _startRotation() {
    Future.delayed(const Duration(seconds: 6), () {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _insights.length;
      });
      _startRotation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final insight = _insights[_currentIndex];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(_currentIndex),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: insight.bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: insight.borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(insight.icon, size: 18, color: insight.tagColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        insight.label,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: insight.tagColor,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: insight.tagColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          insight.tag,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: insight.tagColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    insight.message,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF1F2937),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiInsight {
  final IconData icon;
  final String label;
  final String message;
  final String tag;
  final Color tagColor;
  final Color bgColor;
  final Color borderColor;

  const _AiInsight({
    required this.icon,
    required this.label,
    required this.message,
    required this.tag,
    required this.tagColor,
    required this.bgColor,
    required this.borderColor,
  });
}
