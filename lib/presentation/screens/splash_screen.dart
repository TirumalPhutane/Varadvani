import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart'; // use your material_ui import if that's what your project uses
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/network/dio_client.dart';
import 'package:varadvani/core/service/storage_service.dart';
import 'package:varadvani/presentation/main_screen.dart';
import 'package:varadvani/presentation/screens/auth/sign_in_screen.dart';
import 'package:varadvani/theme/color_code.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  static const _lines = [
    'मी म्हणजे ना शरीर l मी मद्ग्रंथांचा संभार ll',
    'त्यांचे वाचन चिंतन l यथाशक्ती आचरण ll',
    'हीच गुरुपूजा खरी l नीट धरावे अंतरी ll',
  ];

  late final AnimationController _main;
  late final AnimationController _pulse;

  late final Animation<double> _photoFade;
  late final Animation<double> _photoScale;
  late final Animation<double> _dividerWidth;
  late final List<Animation<double>> _lineAnims;

  late final Widget _nextRoute;

  @override
  void initState() {
    super.initState();

    _nextRoute = _resolveNextRoute();

    _main = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );

    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _photoFade = CurvedAnimation(
      parent: _main,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );

    _photoScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOutBack),
      ),
    );

    _dividerWidth = CurvedAnimation(
      parent: _main,
      curve: const Interval(0.28, 0.42, curve: Curves.easeInOut),
    );

    // Each line starts a bit after the previous one
    _lineAnims = List.generate(_lines.length, (i) {
      final start = 0.42 + i * 0.15;
      return CurvedAnimation(
        parent: _main,
        curve: Interval(start, start + 0.2, curve: Curves.easeOutCubic),
      );
    });

    _main.forward().whenComplete(() async {
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => _nextRoute,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  Widget _resolveNextRoute() {
    final token = ref.read(storageServiceProvider).getAccessToken();
    final isLoggedIn = token != null && token.toString().isNotEmpty;

    if (isLoggedIn) {
      ref.read(dioClientProvider).setAuthToken(token);
      return const MainScreen(); // adjust to your route name
    }
    return const SignInScreen();
  }

  @override
  void dispose() {
    _main.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orange = Color(ColorCode.orange);
    final size = MediaQuery.of(context).size;
    final photoSize = math.min(size.width * 0.58, 260.0);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                orange.withValues(alpha: 0.10),
                Theme.of(context).scaffoldBackgroundColor,
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPhoto(photoSize, orange),
                    const SizedBox(height: 32),
                    _buildDivider(orange),
                    const SizedBox(height: 24),
                    for (int i = 0; i < _lines.length; i++) _buildLine(i),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto(double photoSize, Color orange) {
    return AnimatedBuilder(
      animation: Listenable.merge([_main, _pulse]),
      builder: (context, _) {
        final glow = 12 + (_pulse.value * 18);
        return Opacity(
          opacity: _photoFade.value,
          child: Transform.scale(
            scale: _photoScale.value,
            child: Container(
              width: photoSize,
              height: photoSize,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [orange, orange.withValues(alpha: 0.3), orange],
                ),
                boxShadow: [
                  BoxShadow(
                    color: orange.withValues(alpha: 0.35),
                    blurRadius: glow,
                    spreadRadius: glow / 4,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset('assets/image/appa.jpg', fit: BoxFit.cover),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDivider(Color orange) {
    return AnimatedBuilder(
      animation: _dividerWidth,
      builder: (context, _) {
        return Opacity(
          opacity: _dividerWidth.value,
          child: ClipRect(
            child: Align(
              alignment: Alignment.center,
              widthFactor: _dividerWidth.value,
              child: SizedBox(
                width: 140,
                child: Row(
                  children: [
                    Expanded(child: Container(height: 1.5, color: orange)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.local_florist, size: 14, color: orange),
                    ),
                    Expanded(child: Container(height: 1.5, color: orange)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLine(int index) {
    final anim = _lineAnims[index];
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - anim.value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          _lines[index],
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Mukta_medium',
            fontWeight: FontWeight.w600,
            height: 1.6,
            color: context.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
