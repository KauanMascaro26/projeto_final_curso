import 'dart:async';

import 'package:flutter/material.dart';

import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _titleOffset;
  late final Animation<double> _titleOpacity;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );
    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0, 0.42, curve: Curves.easeOut),
    );
    _titleOffset = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.35, 0.9, curve: Curves.easeOutCubic),
    ));
    _titleOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.35, 0.82, curve: Curves.easeOut),
    );

    _introController.forward();
    Timer(const Duration(milliseconds: 2900), _openHome);
  }

  void _openHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF5FAF7);
    const forest = Color(0xFF203D30);
    const green = Color(0xFF55B98A);
    const muted = Color(0xFF718078);

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          const Positioned(
            top: -145,
            right: -115,
            child: _AmbientCircle(size: 330, color: Color(0xFFE5F4EB)),
          ),
          const Positioned(
            bottom: -190,
            left: -125,
            child: _AmbientCircle(size: 390, color: Color(0xFFEAF5EF)),
          ),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _logoOpacity,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) {
                          final pulse = _pulseController.value;
                          return SizedBox(
                            width: 202,
                            height: 202,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 194,
                                  height: 194,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: green.withValues(
                                        alpha: 0.12 + pulse * 0.10,
                                      ),
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 158,
                                  height: 158,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.88),
                                    boxShadow: [
                                      BoxShadow(
                                        color: green.withValues(
                                          alpha: 0.12 + pulse * 0.08,
                                        ),
                                        blurRadius: 34 + pulse * 12,
                                        spreadRadius: 1 + pulse * 3,
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.park_rounded,
                                      size: 100,
                                      color: forest,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: _titleOpacity,
                    child: SlideTransition(
                      position: _titleOffset,
                      child: Column(
                        children: const [
                          Text(
                            'Descarte Inteligente',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: forest,
                              fontSize: 25,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                          SizedBox(height: 11),
                          Text(
                            'Cuidar do futuro começa com\no descarte correto.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: muted,
                              fontSize: 14,
                              height: 1.55,
                            ),
                          ),
                          SizedBox(height: 30),
                          _LoadingIndicator(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: SafeArea(
              top: false,
              child: Text(
                'UM PEQUENO GESTO FAZ A DIFERENÇA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF91A198),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.7,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );
}

class _LoadingIndicator extends StatefulWidget {
  const _LoadingIndicator();

  @override
  State<_LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<_LoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (_controller.value - index * 0.18) % 1.0;
            final opacity = 0.25 + (0.75 * (1 - (phase - 0.5).abs() * 2));
            return Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF55B98A).withValues(alpha: opacity),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      );
}
