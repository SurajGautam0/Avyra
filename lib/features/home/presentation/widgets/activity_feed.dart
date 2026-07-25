import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ActivityFeed extends StatelessWidget {
  final List<Map<String, dynamic>>? activities;
  const ActivityFeed({super.key, this.activities});

  @override
  Widget build(BuildContext context) {
    final items = activities;
    if (items == null) {
      return _buildList(const [
        _Activity(
          icon: Icons.upload_file_rounded,
          color: Color(0xFF2563EB),
          bgColor: Color(0xFFEEF2FF),
          title: 'IELTS certificate uploaded',
          subtitle: 'Score: 7.5 — matches target',
          time: '2 hours ago',
        ),
        _Activity(
          icon: Icons.auto_awesome_rounded,
          color: Color(0xFF7C3AED),
          bgColor: Color(0xFFF5F3FF),
          title: 'AI reviewed your SOP',
          subtitle: 'Match rate improved from 72% to 85%',
          time: 'Yesterday',
        ),
        _Activity(
          icon: Icons.school_rounded,
          color: Color(0xFF059669),
          bgColor: Color(0xFFF0FDF4),
          title: 'University of Melbourne shortlisted',
          subtitle: 'Match score: 94% — strong fit',
          time: '2 days ago',
        ),
      ]);
    }
    return _buildList(items.take(5).toList().map((a) {
      return _Activity(
        icon: Icons.circle_notifications_rounded,
        color: const Color(0xFF2563EB),
        bgColor: const Color(0xFFEEF2FF),
        title: a['title'] as String? ?? 'Activity',
        subtitle: a['description'] as String? ?? '',
        time: a['time'] as String? ?? 'Recently',
      );
    }).toList());
  }

  Widget _buildList(List<_Activity> list) {
    return Column(
      children: List.generate(list.length, (i) {
        final a = list[i];
        final isLast = i == list.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 32,
              child: Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: a.bgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(a.icon, size: 14, color: a.color),
                  ),
                  if (!isLast)
                    Container(
                      width: 1,
                      height: 28,
                      color: const Color(0xFFE5E7EB),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.time,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: const Color(0xFFD1D5DB),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _Activity {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String title;
  final String subtitle;
  final String time;

  const _Activity({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}
