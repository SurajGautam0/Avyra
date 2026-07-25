import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

enum SocialAuthType { google, apple }

class SocialAuthButton extends StatelessWidget {
  final SocialAuthType type;
  final VoidCallback? onPressed;

  const SocialAuthButton({
    super.key,
    required this.type,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isApple = type == SocialAuthType.apple;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isApple ? AppColors.textPrimaryLight : AppColors.lightSurface,
          foregroundColor: isApple ? Colors.white : AppColors.textPrimaryLight,
          side: BorderSide(
            color: isApple ? AppColors.textPrimaryLight : AppColors.lightBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isApple)
              const Icon(Icons.apple, size: 22)
            else
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.lightCard,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'G',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFEA4335),
                    fontSize: 14,
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Text(
              isApple ? 'Continue with Apple' : 'Continue with Google',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isApple ? Colors.white : AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
