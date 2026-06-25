import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.2,
            colors: [
              Color(0xFF1A1050),
              AppColors.bgDark,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Background particles
            ..._buildParticles(),
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.5),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 52,
                    ),
                  )
                  .animate()
                  .scale(
                    duration: 800.ms,
                    curve: Curves.elasticOut,
                    begin: const Offset(0.5, 0.5),
                  )
                  .fadeIn(duration: 400.ms),
                  const SizedBox(height: 28),
                  // App Name
                  const Text(
                    'TaskFlow',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  )
                  .animate(delay: 300.ms)
                  .slideY(begin: 0.3, duration: 600.ms, curve: Curves.easeOutCubic)
                  .fadeIn(duration: 600.ms),
                  const SizedBox(height: 8),
                  const Text(
                    'Flow through your day',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                    ),
                  )
                  .animate(delay: 500.ms)
                  .fadeIn(duration: 600.ms),
                  const SizedBox(height: 60),
                  // Loading indicator
                  SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        backgroundColor: AppColors.bgElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        minHeight: 3,
                      ),
                    ),
                  )
                  .animate(delay: 800.ms)
                  .fadeIn(duration: 400.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildParticles() {
    final positions = [
      const Offset(0.1, 0.2), const Offset(0.85, 0.15),
      const Offset(0.3, 0.8), const Offset(0.7, 0.7),
      const Offset(0.5, 0.1), const Offset(0.9, 0.5),
    ];
    final sizes = [8.0, 5.0, 10.0, 6.0, 4.0, 7.0];
    final colors = [
      AppColors.primary, AppColors.accent, AppColors.primaryLight,
      AppColors.accentGold, AppColors.primary, AppColors.accent,
    ];

    return List.generate(positions.length, (i) {
      return Positioned(
        left: MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.first).size.width * positions[i].dx,
        top: MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.first).size.height * positions[i].dy,
        child: Container(
          width: sizes[i],
          height: sizes[i],
          decoration: BoxDecoration(
            color: colors[i].withOpacity(0.6),
            shape: BoxShape.circle,
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.5, 1.5),
          duration: Duration(seconds: 2 + i),
        )
        .fadeIn(duration: 500.ms, delay: Duration(milliseconds: i * 150)),
      );
    });
  }
}
