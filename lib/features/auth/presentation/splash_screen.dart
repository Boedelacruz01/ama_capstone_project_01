import 'package:ama_capstone_project_01/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  late final AnimationController _progressController;
  late final Animation<double> _progressAnimation;

  String _statusMessage = 'Initializing AMAU Connect...';

  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOutCubic,
    )..addListener(_updateStatusFromProgress);

    _runStartupSequence();
  }

  void _updateStatusFromProgress() {
    final value = _progressAnimation.value;
    final String nextMessage;

    if (value < 0.25) {
      nextMessage = 'Initializing AMAU Connect...';
    } else if (value < 0.55) {
      nextMessage = 'Verifying campus security...';
    } else if (value < 0.85) {
      nextMessage = 'Loading Gen. Trias directory...';
    } else if (value < 1.0) {
      nextMessage = 'Preparing offline AI & Registrar...';
    } else {
      nextMessage = 'Ready!';
    }

    if (nextMessage != _statusMessage && mounted) {
      setState(() => _statusMessage = nextMessage);
    }
  }

  Future<void> _runStartupSequence() async {
    _introController.forward();
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    // Wait until the progress bar animation completely finishes at 100%
    await _progressController.forward();
    if (!mounted) return;

    // Brief pause at 100% so "Ready!" is clearly visible before Login
    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _progressController.removeListener(_updateStatusFromProgress);
    _introController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.amaMaroon,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/amau_connect_icon.png',
                      width: 140,
                      height: 140,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'AMAU Connect',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'AMA Computer College • Gen. Trias, Cavite',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Interactive Progress Bar & Status Indicator
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, _) {
                          final value = _progressAnimation.value;
                          final percent = (value * 100).round();

                          return Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: value,
                                  minHeight: 6,
                                  backgroundColor: Colors.white24,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    Color(0xFFFFD54F), // AMA Gold accent
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: Align(
                                        key: ValueKey<String>(_statusMessage),
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          _statusMessage,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$percent%',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFFFD54F),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}