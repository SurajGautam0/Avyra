import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  static const _actions = [
    QuickAction(icon: Icons.school_rounded, label: 'Universities', color: Color(0xFF2563EB)),
    QuickAction(icon: Icons.description_rounded, label: 'SOP', color: Color(0xFF7C3AED)),
    QuickAction(icon: Icons.flight_takeoff_rounded, label: 'Visa', color: Color(0xFF0891B2)),
    QuickAction(icon: Icons.folder_open_rounded, label: 'Documents', color: Color(0xFFD97706)),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _actions.map((action) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: action == _actions.last ? 0 : 10),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.lightBorder),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: action.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(action.icon, size: 20, color: action.color),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        action.label,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  const QuickAction({required this.icon, required this.label, required this.color});
}