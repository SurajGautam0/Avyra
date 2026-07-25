import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class UniData {
  final String code;
  final String name;
  final String course;
  final int match;
  final String tuition;
  final String rank;
  final Color color;

  const UniData({
    required this.code,
    required this.name,
    required this.course,
    required this.match,
    required this.tuition,
    required this.rank,
    required this.color,
  });
}

class UniversityCarousel extends StatelessWidget {
  final List<Map<String, dynamic>>? universities;
  const UniversityCarousel({super.key, this.universities});

  @override
  Widget build(BuildContext context) {
    final items = universities;
    if (items != null && items.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: Text('No universities found')));
    }
    return SizedBox(
      height: 232,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items?.length ?? 3,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          if (items != null) {
            final u = items[i];
            return UniCard(
              data: UniData(
                code: (u['country'] as String? ?? 'AU').substring(0, 2).toUpperCase(),
                name: u['name'] as String? ?? 'University',
                course: u['course'] as String? ?? 'Course',
                match: (u['matchScore'] as num?)?.toInt() ?? 85,
                tuition: u['tuition'] as String? ?? '\$--',
                rank: u['rank'] as String? ?? 'Top 100',
                color: _colorForIndex(i),
              ),
            );
          }
          return UniCard(data: _universities[i]);
        },
      ),
    );
  }

  static Color _colorForIndex(int i) {
    const colors = [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFF0891B2), Color(0xFF059669), Color(0xFFD97706)];
    return colors[i % colors.length];
  }

  static const _universities = [
    UniData(
      code: 'AU',
      name: 'University of Melbourne',
      course: 'MBA \u00B7 Business Analytics',
      match: 96,
      tuition: '\$42,000/yr',
      rank: '#14 Global',
      color: Color(0xFF2563EB),
    ),
    UniData(
      code: 'AU',
      name: 'University of Sydney',
      course: 'MS \u00B7 Computer Science',
      match: 91,
      tuition: '\$44,800/yr',
      rank: '#19 Global',
      color: Color(0xFF7C3AED),
    ),
    UniData(
      code: 'AU',
      name: 'UNSW Sydney',
      course: 'MEng \u00B7 Software Systems',
      match: 88,
      tuition: '\$43,200/yr',
      rank: '#22 Global',
      color: Color(0xFF0891B2),
    ),
  ];
}

class UniCard extends StatelessWidget {
  final UniData data;
  const UniCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {},
        child: Container(
          width: 210,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.lightBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 76,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [data.color.withValues(alpha: 0.85), data.color],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: Icon(
                        Icons.account_balance_rounded,
                        size: 56,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.rank,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                data.code,
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${data.match}% match',
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data.name,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryLight,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                data.course,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textSecondaryLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    data.tuition,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, size: 16, color: data.color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
