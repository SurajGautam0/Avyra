import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class JourneyCard extends StatelessWidget {
  const JourneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = ['Profile', 'Shortlist', 'Apply', 'Offer', 'Visa', 'Enroll'];
    const currentStep = 2;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Application journey',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Text(
                'Stage ${currentStep + 1} of ${steps.length}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (currentStep + 1) / steps.length,
              minHeight: 6,
              backgroundColor: const Color(0xFFEFF6FF),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryBlue),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(steps.length, (i) {
              final isDone = i < currentStep;
              final isCurrent = i == currentStep;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? AppColors.primaryBlue
                            : isCurrent
                                ? Colors.white
                                : AppColors.lightCard,
                        border: Border.all(
                          color: isCurrent || isDone
                              ? AppColors.primaryBlue
                              : AppColors.lightBorder,
                          width: isCurrent ? 2 : 1,
                        ),
                      ),
                      child: Icon(
                        isDone
                            ? Icons.check_rounded
                            : isCurrent
                                ? Icons.circle
                                : Icons.circle_outlined,
                        size: isDone ? 14 : isCurrent ? 8 : 12,
                        color: isDone
                            ? Colors.white
                            : isCurrent
                                ? AppColors.primaryBlue
                                : AppColors.textSecondaryLight.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                        color: isCurrent
                            ? AppColors.primaryBlue
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
