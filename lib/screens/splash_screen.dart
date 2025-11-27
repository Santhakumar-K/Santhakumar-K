import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../navigation/app_router.dart';
import '../services/supabase_service.dart';
import '../theme/app_colors.dart';
import '../widgets/lablink_logo.dart';
import '../widgets/loading/animated_dots.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotationAnimation;
  late final Animation<double> _fadeAnimation;

  SupabaseConnectionStatus? _connectionStatus;
  String _statusText = 'Initializing secure workspace';
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.05), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 0.98), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.98, end: 1), weight: 35),
    ]).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeInOutCubic,
    ));

    _rotationAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: -0.03, end: 0.04), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.04, end: 0), weight: 50),
    ]).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.2, 1, curve: Curves.easeOutCubic),
    );

    _startExperience();
  }

  Future<void> _startExperience() async {
    unawaited(_logoController.forward());
    await Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 3600)),
      _runSupabaseCheck(),
    ]);

    if (!mounted || _navigated) return;
    _navigated = true;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRouter.auth);
  }

  Future<void> _runSupabaseCheck() async {
    final status = await SupabaseService.instance.checkConnection();
    if (!mounted) return;
    setState(() {
      _connectionStatus = status;
      _statusText = status.message;
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = _connectionStatus?.isConnected ?? false;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.splashGradient,
              ),
            ),
          ),
          Positioned(
            top: -120,
            right: -60,
            child: _GlowOrb(controller: _pulseController),
          ),
          Positioned(
            bottom: -120,
            left: -60,
            child: _GlowOrb(controller: _pulseController, reverse: true),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Transform.rotate(
                          angle: _rotationAnimation.value,
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: const Hero(
                    tag: 'lablink-logo',
                    child: LabLinkLogo(size: 220),
                  ),
                ),
                const SizedBox(height: 24),
                Column(
                  children: [
                    Text(
                      'Connect labs. Accelerate breakthroughs.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    )
                        .animate(delay: 600.ms)
                        .fadeIn(duration: 500.ms)
                        .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 8),
                    Text(
                      'Real-time collaboration fabric for modern research teams.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withOpacity(0.85),
                            fontWeight: FontWeight.w500,
                          ),
                    )
                        .animate(delay: 750.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.4, end: 0, curve: Curves.easeOutBack),
                  ],
                ),
                const SizedBox(height: 48),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 18,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!isConnected)
                              const SizedBox(
                                width: 32,
                                height: 32,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation(AppColors.green),
                                ),
                              )
                            else
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.green,
                                size: 32,
                              ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                _statusText,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AnimatedDots(color: Colors.white),
                            const SizedBox(width: 12),
                            Text(
                              _connectionStatus?.latencyMs != null &&
                                      _connectionStatus!.latencyMs > 0
                                  ? 'Latency ${_connectionStatus!.latencyMs} ms'
                                  : 'Performing Supabase health check',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.controller, this.reverse = false});

  final AnimationController controller;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = reverse ? 1 - controller.value : controller.value;
        return Transform.scale(
          scale: 0.9 + (value * 0.2),
          child: Opacity(
            opacity: 0.3 + (value * 0.3),
            child: child,
          ),
        );
      },
      child: Container(
        width: 220,
        height: 220,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.green,
              AppColors.teal,
              Colors.transparent,
            ],
            stops: [0, 0.4, 1],
          ),
        ),
      ),
    );
  }
}
