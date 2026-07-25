import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _planeController;
  late AnimationController _progressController;
  late AnimationController _fadeController;
  late Timer _navigationTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _planeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _startAnimations();

    _navigationTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted) context.go('/login');
    });
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _planeController.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    _fadeController.forward();

    await Future.delayed(const Duration(milliseconds: 200));
    _progressController.forward();
  }

  @override
  void dispose() {
    _navigationTimer.cancel();
    _planeController.dispose();
    _progressController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B1220),
              Color(0xFF111827),
              Color(0xFF1E1B3A),
              Color(0xFF3B1D5C),
              Color(0xFF6B2158),
            ],
            stops: [0.0, 0.3, 0.55, 0.8, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Subtle star dots
            ..._buildStars(),

            // Center content
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),
                    // Flying plane
                    _buildFlyingPlane(),
                    const SizedBox(height: 24),
                    // Brand name
                    _buildBrandName(),
                    const SizedBox(height: 12),
                    // Tagline
                    _buildTagline(),
                    const Spacer(flex: 2),
                    // Progress bar
                    _buildProgressBar(),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStars() {
    final random = math.Random(42);
    return List.generate(30, (index) {
      return Positioned(
        left: random.nextDouble() * MediaQuery.of(context).size.width,
        top: random.nextDouble() * MediaQuery.of(context).size.height,
        child: Container(
          width: random.nextDouble() * 2 + 1,
          height: random.nextDouble() * 2 + 1,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: random.nextDouble() * 0.3 + 0.1),
            shape: BoxShape.circle,
          ),
        ),
      );
    });
  }

  Widget _buildFlyingPlane() {
    return AnimatedBuilder(
      animation: _planeController,
      builder: (context, child) {
        final value = _planeController.value;
        // Ease out curve for smooth flight
        final easedValue = Curves.easeOutCubic.transform(value);

        // Plane flies from left (-100) to center (0)
        final offsetX = -100 + (easedValue * 100);
        // Slight wave motion
        final waveY = math.sin(easedValue * math.pi * 2) * 8;
        // Rotation tilt during flight
        final tilt = (1 - easedValue) * -0.3;

        return Transform.translate(
          offset: Offset(offsetX, waveY),
          child: Transform.rotate(
            angle: tilt,
            child: Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: SizedBox(
                width: 64,
                height: 64,
                child: CustomPaint(
                  painter: _AirplanePainter(
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBrandName() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.0, 0.6),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _fadeController,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
        )),
        child: Text(
          'Avyra',
          style: GoogleFonts.outfit(
            fontSize: 44,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 6,
          ),
        ),
      ),
    );
  }

  Widget _buildTagline() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.3, 0.9),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _fadeController,
          curve: const Interval(0.3, 0.9, curve: Curves.easeOutCubic),
        )),
        child: Text(
          'YOUR STUDY ABROAD, IN YOUR POCKET',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFF59E0B),
            letterSpacing: 3,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.5, 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 60),
        child: AnimatedBuilder(
          animation: _progressController,
          builder: (context, child) {
            return Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progressController.value,
                    minHeight: 3,
                    backgroundColor: const Color(0xFF374151),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFF59E0B)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AirplanePainter extends CustomPainter {
  final Color color;

  _AirplanePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Fuselage (body)
    final bodyPath = Path();
    bodyPath.moveTo(cx - w * 0.35, cy);
    bodyPath.quadraticBezierTo(cx - w * 0.15, cy - h * 0.06, cx + w * 0.35, cy - h * 0.02);
    bodyPath.quadraticBezierTo(cx + w * 0.42, cy, cx + w * 0.35, cy + h * 0.02);
    bodyPath.quadraticBezierTo(cx - w * 0.15, cy + h * 0.06, cx - w * 0.35, cy);
    bodyPath.close();
    canvas.drawPath(bodyPath, paint);

    // Wings
    final wingPath = Path();
    wingPath.moveTo(cx - w * 0.05, cy);
    wingPath.lineTo(cx + w * 0.1, cy - h * 0.38);
    wingPath.lineTo(cx + w * 0.18, cy - h * 0.35);
    wingPath.lineTo(cx + w * 0.12, cy);
    wingPath.lineTo(cx + w * 0.18, cy + h * 0.35);
    wingPath.lineTo(cx + w * 0.1, cy + h * 0.38);
    wingPath.lineTo(cx - w * 0.05, cy);
    wingPath.close();
    canvas.drawPath(wingPath, paint);

    // Tail
    final tailPath = Path();
    tailPath.moveTo(cx - w * 0.3, cy);
    tailPath.lineTo(cx - w * 0.38, cy - h * 0.2);
    tailPath.lineTo(cx - w * 0.28, cy - h * 0.18);
    tailPath.lineTo(cx - w * 0.22, cy);
    tailPath.lineTo(cx - w * 0.28, cy + h * 0.18);
    tailPath.lineTo(cx - w * 0.38, cy + h * 0.2);
    tailPath.lineTo(cx - w * 0.3, cy);
    tailPath.close();
    canvas.drawPath(tailPath, paint);

    // Nose cone (darker shade)
    final nosePaint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    final nosePath = Path();
    nosePath.moveTo(cx + w * 0.35, cy);
    nosePath.lineTo(cx + w * 0.45, cy);
    nosePath.lineTo(cx + w * 0.35, cy - h * 0.015);
    nosePath.close();
    canvas.drawPath(nosePath, nosePaint);
  }

  @override
  bool shouldRepaint(covariant _AirplanePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
