import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/drawer_opener.dart';
import '../../features/notifications/presentation/notification_bell.dart';
import '../../features/notifications/presentation/notification_panel.dart';
import '../../features/notifications/presentation/notification_provider.dart';
import '../../features/chat/presentation/chat_provider.dart';
import '../services/socket_service.dart';
import '../../features/authentication/presentation/auth_provider.dart';

import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/home/presentation/redesigned_home_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/ai/presentation/ai_hub_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/universities/presentation/university_detail_screen.dart';
import '../../features/documents/presentation/document_vault_screen.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/university_dashboard/presentation/university_dashboard_screen.dart';
import '../../features/consultants/presentation/consultant_screen.dart';
import '../../features/consultants/presentation/student_detail_screen.dart';

// ─────────────────────────────────────────
//  SHELL SCAFFOLD
// ─────────────────────────────────────────
class ShellScaffold extends ConsumerStatefulWidget {
  final Widget child;
  const ShellScaffold({super.key, required this.child});

  @override
  ConsumerState<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends ConsumerState<ShellScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void openDrawer() => _scaffoldKey.currentState?.openDrawer();
  void openNotifPanel() => _scaffoldKey.currentState?.openEndDrawer();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final user = ref.read(authProvider).user;
      final userId = user?.uid ?? '';
      final socket = ref.read(socketServiceProvider);
      socket.connect('', userId);
      ref.read(notificationProvider.notifier).init(userId);
      ref.read(chatProvider.notifier).setCurrentUserId(userId);
    });
  }

  @override
  void dispose() {
    ref.read(socketServiceProvider).disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF5F7FF),
      drawer: _buildDrawer(context),
      endDrawer: const NotificationPanel(),
      body: Stack(
        children: [
          DrawerOpener(
            openDrawer: openDrawer,
            child: widget.child,
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: GestureDetector(
              onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 2)),
                  ],
                ),
                child: const NotificationBell(iconColor: Color(0xFF374151), iconSize: 22),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _FlatNavBar(
        selectedIndex: selectedIndex,
        onTap: (route) => context.go(route),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/explore')) return 1;
    if (location.startsWith('/ai')) return 2;
    if (location.startsWith('/chat')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white24,
                    child: Text(
                      'SJ',
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sarah Johnson',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'alex.rivers@student.eduz.com',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerTile(Icons.home_outlined, 'Home', () {
                    Navigator.pop(context);
                    context.go('/home');
                  }),
                  _drawerTile(Icons.explore_outlined, 'Explore', () {
                    Navigator.pop(context);
                    context.go('/explore');
                  }),
                  _drawerTile(Icons.school_outlined, 'My Universities', () {
                    Navigator.pop(context);
                  }),
                  _drawerTile(Icons.admin_panel_settings_outlined, 'Admin Dashboard', () {
                    Navigator.pop(context);
                    context.go('/admin');
                  }),
                  _drawerTile(Icons.dashboard_outlined, 'University Dashboard', () {
                    Navigator.pop(context);
                    context.go('/university-dashboard');
                  }),
                  _drawerTile(Icons.support_agent_outlined, 'Consultant Portal', () {
                    Navigator.pop(context);
                    context.go('/consultant');
                  }),
                  _drawerTile(Icons.description_outlined, 'Documents', () {
                    Navigator.pop(context);
                    context.go('/document-vault');
                  }),
                  const Divider(indent: 24, endIndent: 24),
                  _drawerTile(Icons.settings_outlined, 'Settings', () {
                    Navigator.pop(context);
                  }),
                  _drawerTile(Icons.help_outline, 'Help & Support', () {
                    Navigator.pop(context);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF616161)),
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF424242),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFFBDBDBD)),
      onTap: onTap,
    );
  }
}



// ─────────────────────────────────────────
//  FLAT CLEAN NAVBAR (matches chat screen)
// ─────────────────────────────────────────
class _FlatNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(String route) onTap;

  const _FlatNavBar({required this.selectedIndex, required this.onTap});

  static const _items = [
    _NavItem(label: 'Home',    activeIcon: Icons.home_rounded,         inactiveIcon: Icons.home_outlined,              route: '/home'),
    _NavItem(label: 'Explore', activeIcon: Icons.explore_rounded,      inactiveIcon: Icons.explore_outlined,           route: '/explore'),
    _NavItem(label: 'AI',      activeIcon: Icons.bolt_rounded,         inactiveIcon: Icons.bolt_outlined,              route: '/ai'),
    _NavItem(label: 'Chat',    activeIcon: Icons.chat_bubble_rounded,  inactiveIcon: Icons.chat_bubble_outline_rounded, route: '/chat'),
    _NavItem(label: 'Profile', activeIcon: Icons.person_rounded,       inactiveIcon: Icons.person_outline_rounded,     route: '/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final isSelected = i == selectedIndex;
              final isAi = i == 2;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(item.route),
                  behavior: HitTestBehavior.opaque,
                  child: isAi
                      ? _buildAiTab(isSelected)
                      : _buildRegularTab(item, isSelected),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // Center AI tab — small floating gradient circle
  Widget _buildAiTab(bool isSelected) {
    return Center(
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6366F1), Color(0xFF2563EB)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
      ),
    );
  }

  // Regular tab with icon + label + animated indicator line
  Widget _buildRegularTab(_NavItem item, bool isSelected) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Top active indicator line
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 2.5,
          width: isSelected ? 22 : 0,
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        // Icon
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            isSelected ? item.activeIcon : item.inactiveIcon,
            key: ValueKey(isSelected),
            size: 22,
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFAFBACC),
          ),
        ),

        const SizedBox(height: 4),

        // Label
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
          ),
          child: Text(item.label),
        ),
      ],
    );
  }
}

class _NavItem {
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String route;

  const _NavItem({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.route,
  });
}

// ─────────────────────────────────────────
//  APP ROUTER
// ─────────────────────────────────────────
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/university-dashboard',
      builder: (context, state) => const UniversityDashboardScreen(),
    ),
    GoRoute(
      path: '/consultant',
      builder: (context, state) => const ConsultantScreen(),
    ),
    GoRoute(
      path: '/consultant/student/:studentId',
      builder: (context, state) => StudentDetailScreen(
        studentId: state.pathParameters['studentId'] ?? '',
      ),
    ),
    ShellRoute(
      builder: (context, state, child) => ShellScaffold(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const RedesignedHomeScreen(),
        ),
        GoRoute(
          path: '/explore',
          builder: (context, state) => const ExploreScreen(),
        ),
        GoRoute(
          path: '/ai',
          builder: (context, state) => const AiHubScreen(),
        ),
        GoRoute(
          path: '/chat',
          builder: (context, state) => const ChatScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/document-vault',
          builder: (context, state) => const DocumentVaultScreen(),
        ),
        GoRoute(
          path: '/university-detail',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return UniversityDetailScreen(
              name: extra?['name'],
              location: extra?['location'],
              rank: extra?['rank'],
              matchRate: extra?['matchRate'],
            );
          },
        ),
      ],
    ),
  ],
);
