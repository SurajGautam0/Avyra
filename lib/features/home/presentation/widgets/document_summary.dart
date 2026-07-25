import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class DocumentSummary extends StatelessWidget {
  final int uploaded;
  final int total;
  const DocumentSummary({super.key, this.uploaded = 4, this.total = 7});

  @override
  Widget build(BuildContext context) {
    const docs = [
      _DocItem('Transcript', true),
      _DocItem('IELTS Certificate', true),
      _DocItem('SOP Draft', true),
      _DocItem('Passport Copy', true),
      _DocItem('LOR — Prof. Sharma', false),
      _DocItem('Financial Statement', false),
      _DocItem('CV / Resume', false),
    ];

    final u = uploaded;
    final t = total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.folder_outlined, size: 18, color: Color(0xFF4F46E5)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Documents',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      '$u of $t uploaded',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: t == 0 ? 0 : u / t,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(docs.length, (i) {
            final doc = docs[i];
            return Padding(
              padding: EdgeInsets.only(bottom: i == docs.length - 1 ? 0 : 8),
              child: Row(
                children: [
                  Icon(
                    doc.isUploaded ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: doc.isUploaded ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    doc.name,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: doc.isUploaded ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
                    ),
                  ),
                  const Spacer(),
                  if (!doc.isUploaded)
                    Text(
                      'Upload',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4F46E5),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DocItem {
  final String name;
  final bool isUploaded;

  const _DocItem(this.name, this.isUploaded);
}
