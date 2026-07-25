import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class ScholarshipDiscovery extends StatelessWidget {
  final List<Map<String, dynamic>>? scholarships;
  const ScholarshipDiscovery({super.key, this.scholarships});

  @override
  Widget build(BuildContext context) {
    final items = scholarships;
    if (items == null) {
      return const Column(
        children: [
          _ScholarshipTile(
            name: 'Melbourne International Award',
            amount: '\$15,000',
            deadline: 'Dec 10',
            match: 'High',
            matchColor: AppColors.success,
          ),
          SizedBox(height: 10),
          _ScholarshipTile(
            name: 'Australia Awards Scholarship',
            amount: 'Full tuition',
            deadline: 'Jan 31',
            match: 'Medium',
            matchColor: AppColors.warning,
          ),
          SizedBox(height: 10),
          _ScholarshipTile(
            name: 'UNSW International Grant',
            amount: '\$8,000',
            deadline: 'Feb 15',
            match: 'Medium',
            matchColor: AppColors.warning,
          ),
        ],
      );
    }
    return Column(
      children: items.take(3).toList().map((s) {
        final match = s['match'] as String? ?? 'Medium';
        final matchColor = match == 'High' ? AppColors.success : match == 'Low' ? AppColors.error : AppColors.warning;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ScholarshipTile(
            name: s['name'] as String? ?? 'Scholarship',
            amount: s['amount'] as String? ?? '\$--',
            deadline: s['deadline'] as String? ?? 'TBC',
            match: match,
            matchColor: matchColor,
          ),
        );
      }).toList(),
    );
  }
}

class _ScholarshipTile extends StatelessWidget {
  final String name;
  final String amount;
  final String deadline;
  final String match;
  final Color matchColor;

  const _ScholarshipTile({
    required this.name,
    required this.amount,
    required this.deadline,
    required this.match,
    required this.matchColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.emoji_events_outlined, size: 20, color: Color(0xFFD97706)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$amount · Due $deadline',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: matchColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$match match',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: matchColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
