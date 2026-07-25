import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import 'documents_provider.dart';

// ─────────────────────────────────────────
//  DATA MODEL
// ─────────────────────────────────────────

enum DocStatus { verified, aiReviewed, pending }

class _DocFile {
  final String name;
  final String size;
  final String date;
  final DocStatus status;

  const _DocFile({
    required this.name,
    required this.size,
    required this.date,
    required this.status,
  });
}

class _DocCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<_DocFile> files;

  const _DocCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.files,
  });
}

// ─────────────────────────────────────────
//  DOCUMENT VAULT SCREEN
// ─────────────────────────────────────────

class DocumentVaultScreen extends ConsumerStatefulWidget {
  const DocumentVaultScreen({super.key});

  @override
  ConsumerState<DocumentVaultScreen> createState() => _DocumentVaultScreenState();
}

class _DocumentVaultScreenState extends ConsumerState<DocumentVaultScreen> {
  final List<_DocCategory> _categories = const [
    _DocCategory(
      title: 'Identity Documents',
      icon: Icons.badge_outlined,
      color: AppColors.primaryBlue,
      files: [
        _DocFile(name: 'Passport_International.pdf', size: '1.2 MB', date: 'Jul 10', status: DocStatus.verified),
        _DocFile(name: 'National_ID_Card.pdf', size: '0.8 MB', date: 'Jul 10', status: DocStatus.verified),
      ],
    ),
    _DocCategory(
      title: 'Academic Records',
      icon: Icons.school_outlined,
      color: AppColors.primaryPurple,
      files: [
        _DocFile(name: 'University_Transcript.pdf', size: '3.4 MB', date: 'Jul 12', status: DocStatus.aiReviewed),
        _DocFile(name: 'Degree_Certificate.pdf', size: '1.1 MB', date: 'Jul 14', status: DocStatus.pending),
        _DocFile(name: 'IELTS_Score_Card.pdf', size: '0.6 MB', date: 'Jul 15', status: DocStatus.pending),
      ],
    ),
    _DocCategory(
      title: 'Application Docs',
      icon: Icons.description_outlined,
      color: AppColors.accentEmerald,
      files: [
        _DocFile(name: 'Statement_of_Purpose.docx', size: '0.3 MB', date: 'Jul 18', status: DocStatus.aiReviewed),
        _DocFile(name: 'CV_Resume_2024.pdf', size: '0.2 MB', date: 'Jul 20', status: DocStatus.verified),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    Future.microtask(() => ref.read(documentsProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── PREMIUM APP BAR ──
          _buildSliverAppBar(context),

          // ── CONTENT ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  _buildSearchBar(),
                  const SizedBox(height: 24),
                  _buildStorageOverview(),
                  const SizedBox(height: 24),
                  _buildQuickFilters(),
                  const SizedBox(height: 28),
                  Text(
                    'Your Folders',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ── CATEGORIES LIST ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _CategoryCard(category: _categories[index]),
                  ).animate(delay: Duration(milliseconds: 100 * index))
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, curve: Curves.easeOutCubic);
                },
                childCount: _categories.length,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUploadSheet(context),
        backgroundColor: AppColors.primaryBlue,
        elevation: 6,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Add Document',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 100,
      collapsedHeight: 70,
      pinned: true,
      elevation: 0,
      centerTitle: false,
      backgroundColor: AppColors.lightBackground,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          'Document Vault',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryLight,
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: AppColors.lightSurface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.lightBorder),
          ),
          child: IconButton(
            icon: const Icon(Icons.history_rounded, size: 20, color: AppColors.textSecondaryLight),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: AppColors.cardShadow,
      ),
      child: TextField(
        decoration: InputDecoration(
          icon: const Icon(Icons.search_rounded, color: AppColors.textSecondaryLight, size: 22),
          hintText: 'Search your vault...',
          hintStyle: GoogleFonts.inter(color: AppColors.textSecondaryLight, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildStorageOverview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.elevatedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cloud Storage',
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(Icons.cloud_queue_rounded, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${ref.watch(documentsProvider).uploaded} of ${ref.watch(documentsProvider).total} documents',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.24,
              backgroundColor: Colors.white.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_user_rounded, color: AppColors.accentEmerald, size: 14),
                const SizedBox(width: 6),
                Text(
                  'End-to-End Encrypted',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilters() {
    final filters = [
      {'label': 'All', 'icon': Icons.grid_view_rounded},
      {'label': 'PDFs', 'icon': Icons.picture_as_pdf_rounded},
      {'label': 'Images', 'icon': Icons.image_rounded},
      {'label': 'Docs', 'icon': Icons.description_rounded},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final bool isFirst = filters.indexOf(f) == 0;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Text(f['label'] as String),
              avatar: Icon(f['icon'] as IconData, size: 16, color: isFirst ? Colors.white : AppColors.textSecondaryLight),
              onSelected: (val) {},
              selected: isFirst,
              showCheckmark: false,
              backgroundColor: AppColors.lightSurface,
              selectedColor: AppColors.primaryBlue,
              labelStyle: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isFirst ? Colors.white : AppColors.textSecondaryLight,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: isFirst ? Colors.transparent : AppColors.lightBorder),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showUploadSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _UploadBottomSheet(),
    );
  }
}

// ─────────────────────────────────────────
//  CATEGORY CARD
// ─────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final _DocCategory category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        children: [
          // Category Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: category.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(category.icon, color: category.color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.title,
                        style: GoogleFonts.outfit(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        '${category.files.length} items',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.lightBorder),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.lightBorder),
          ...category.files.asMap().entries.map((e) {
            return _FileItem(file: e.value, isLast: e.key == category.files.length - 1);
          }),
        ],
      ),
    );
  }
}

class _FileItem extends StatelessWidget {
  final _DocFile file;
  final bool isLast;

  const _FileItem({required this.file, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              file.name.endsWith('.pdf') ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
              color: file.name.endsWith('.pdf') ? const Color(0xFFE11D48) : AppColors.primaryBlue,
              size: 20,
            ),
          ),
          title: Text(
            file.name,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Row(
            children: [
              Text(
                '${file.size} • ${file.date}',
                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondaryLight),
              ),
              const SizedBox(width: 8),
              _StatusDot(status: file.status),
            ],
          ),
          trailing: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textSecondaryLight),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.only(left: 76, right: 20),
            child: Divider(height: 1, color: AppColors.lightBorder.withOpacity(0.5)),
          ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  final DocStatus status;
  const _StatusDot({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status == DocStatus.verified 
        ? AppColors.accentEmerald 
        : status == DocStatus.aiReviewed 
            ? AppColors.primaryPurple 
            : AppColors.accentOrange;
    
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _UploadBottomSheet extends StatelessWidget {
  const _UploadBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.lightBorder, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          Text('Add Document', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 32),
          _buildOption(Icons.camera_enhance_rounded, 'Scan with AI', 'Instant text recognition', AppColors.primaryBlue),
          const SizedBox(height: 12),
          _buildOption(Icons.file_upload_outlined, 'Upload Files', 'PDF, PNG, JPG, or DOCX', AppColors.primaryPurple),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildOption(IconData icon, String title, String sub, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15)),
              Text(sub, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondaryLight)),
            ]),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondaryLight),
        ],
      ),
    );
  }
}
