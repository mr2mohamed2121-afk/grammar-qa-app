import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:lottie/lottie.dart';
import 'package:just_audio/just_audio.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _bounceController;
  late AnimationController _glowController;
  late AnimationController _exitFadeController;
  late AnimationController _exitScaleController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _exitFadeAnimation;
  late Animation<double> _exitScaleAnimation;

  late ConfettiController _confettiController;
  late ConfettiController _confettiControllerLeft;
  late ConfettiController _confettiControllerRight;

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _audioAvailable = false;
  bool _lottieAvailable = true;

  double _progress = 0.0;
  Timer? _progressTimer;
  int _featureIndex = 0;

  final List<Map<String, dynamic>> _features = [
    {'icon': Icons.quiz, 'label': 'اختبارات'},
    {'icon': Icons.menu_book, 'label': 'دروس'},
    {'icon': Icons.emoji_events, 'label': 'شهادات'},
    {'icon': Icons.smart_toy, 'label': 'مساعد ذكي'},
  ];

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initConfetti();
    _loadCompletionSound();
    _startLoadingSequence();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _bounceAnimation = Tween<double>(begin: 0, end: 15).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _exitFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _exitFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitFadeController, curve: Curves.easeOut),
    );

    _exitScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _exitScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _exitScaleController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _scaleController.forward();
  }

  void _initConfetti() {
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiControllerLeft = ConfettiController(duration: const Duration(seconds: 3));
    _confettiControllerRight = ConfettiController(duration: const Duration(seconds: 3));
  }

  Future<void> _loadCompletionSound() async {
    try {
      await _audioPlayer.setAsset('assets/audio/success.mp3');
      _audioAvailable = true;
    } catch (e) {
      _audioAvailable = false;
    }
  }

  void _startLoadingSequence() {
    _progressTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (!mounted) return;

      setState(() {
        _progress += 0.01;

        if (_progress >= 0.25 && _featureIndex == 0) _featureIndex = 1;
        if (_progress >= 0.50 && _featureIndex == 1) _featureIndex = 2;
        if (_progress >= 0.75 && _featureIndex == 2) _featureIndex = 3;

        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          _completeLoading();
        }
      });
    });
  }

  Future<void> _completeLoading() async {
    _confettiControllerLeft.play();
    _confettiControllerRight.play();
    _confettiController.play();

    if (_audioAvailable) {
      try {
        await _audioPlayer.play();
      } catch (e) {
        // Audio not available, continue silently
      }
    }

    await Future.delayed(const Duration(milliseconds: 1500));

    _exitFadeController.forward();
    _exitScaleController.forward();

    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _bounceController.dispose();
    _glowController.dispose();
    _exitFadeController.dispose();
    _exitScaleController.dispose();
    _confettiController.dispose();
    _confettiControllerLeft.dispose();
    _confettiControllerRight.dispose();
    _audioPlayer.dispose();
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _exitFadeAnimation,
        _exitScaleAnimation,
      ]),
      builder: (context, child) {
        return Opacity(
          opacity: _exitFadeAnimation.value,
          child: Transform.scale(
            scale: _exitScaleAnimation.value,
            child: child,
          ),
        );
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A0A1A), Color(0xFF1A1A2E), Color(0xFF16213E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              _buildParticles(),
              _buildConfettiLayer(),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),

                          // Lottie Book Animation
                          AnimatedBuilder(
                            animation: _bounceAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, -_bounceAnimation.value),
                                child: child,
                              );
                            },
                            child: _buildBookIcon(),
                          ),
                          const SizedBox(height: 24),

                          // Title with Shimmer
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: ScaleTransition(
                              scale: _scaleAnimation,
                              child: ShaderMask(
                                shaderCallback: (bounds) {
                                  return LinearGradient(
                                    colors: [
                                      const Color(0xFFD4AF37),
                                      Colors.white,
                                      const Color(0xFFD4AF37),
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                    begin: const Alignment(-1.0, 0.0),
                                    end: const Alignment(1.0, 0.0),
                                    tileMode: TileMode.clamp,
                                    transform: const GradientRotation(0.5),
                                  ).createShader(bounds);
                                },
                                child: const Text(
                                  'أستاذ النحو العربي',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Subtitle
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Text(
                              'تعلم قواعد اللغة العربية بإتقان',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withValues(alpha: 0.7),
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Teacher Name Box
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: AnimatedBuilder(
                              animation: _glowAnimation,
                              builder: (context, child) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFD4AF37).withValues(
                                        alpha: _glowAnimation.value,
                                      ),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFD4AF37).withValues(
                                          alpha: _glowAnimation.value * 0.3,
                                        ),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'إعداد',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withValues(alpha: 0.6),
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'مستر محمد أحمد الوهيدي',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFD4AF37),
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'معلم اللغة العربية',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withValues(alpha: 0.6),
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 40),

                          // Progress Bar
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Container(
                              width: 280,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerRight,
                                widthFactor: _progress,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFD4AF37), Color(0xFFE94560)],
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Progress Percentage
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Text(
                              '${(_progress * 100).toInt()}%',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD4AF37),
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Loading Text
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Text(
                              'جاري التحميل...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.5),
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Feature Cards
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: List.generate(_features.length, (index) {
                                return AnimatedOpacity(
                                  opacity: index <= _featureIndex ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 500),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _features[index]['icon'],
                                          size: 18,
                                          color: const Color(0xFFD4AF37),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _features[index]['label'],
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70,
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookIcon() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFD4AF37), Color(0xFFE94560)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: const Icon(
        Icons.menu_book_rounded,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  Widget _buildParticles() {
    return IgnorePointer(
      child: Stack(
        children: List.generate(30, (index) {
          final random = Random(index);
          return AnimatedPositioned(
            duration: Duration(milliseconds: 3000 + random.nextInt(4000)),
            curve: Curves.easeInOut,
            top: random.nextDouble() * MediaQuery.of(context).size.height,
            left: random.nextDouble() * MediaQuery.of(context).size.width,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 2000),
              opacity: 0.1 + random.nextDouble() * 0.3,
              child: Container(
                width: 3 + random.nextDouble() * 5,
                height: 3 + random.nextDouble() * 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: [
                    const Color(0xFFD4AF37),
                    const Color(0xFFE94560),
                    Colors.white,
                  ][random.nextInt(3)],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildConfettiLayer() {
    return Stack(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConfettiWidget(
            confettiController: _confettiControllerLeft,
            blastDirection: -pi / 4,
            blastDirectionality: BlastDirectionality.explosive,
            particleDrag: 0.05,
            emissionFrequency: 0.05,
            numberOfParticles: 20,
            gravity: 0.2,
            shouldLoop: false,
            colors: const [
              Color(0xFFD4AF37),
              Color(0xFFE94560),
              Colors.white,
              Color(0xFF00D2FF),
            ],
            createParticlePath: (size) {
              return Path()..addOval(Rect.fromLTWH(0, 0, size.width, size.height));
            },
          ),
        ),
        Align(
          alignment: Alignment.topRight,
          child: ConfettiWidget(
            confettiController: _confettiControllerRight,
            blastDirection: -3 * pi / 4,
            blastDirectionality: BlastDirectionality.explosive,
            particleDrag: 0.05,
            emissionFrequency: 0.05,
            numberOfParticles: 20,
            gravity: 0.2,
            shouldLoop: false,
            colors: const [
              Color(0xFFD4AF37),
              Color(0xFFE94560),
              Colors.white,
              Color(0xFF00D2FF),
            ],
            createParticlePath: (size) {
              return Path()..addStar(Rect.fromLTWH(0, 0, size.width, size.height));
            },
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: -pi / 2,
            blastDirectionality: BlastDirectionality.explosive,
            particleDrag: 0.05,
            emissionFrequency: 0.1,
            numberOfParticles: 30,
            gravity: 0.3,
            shouldLoop: false,
            colors: const [
              Color(0xFFD4AF37),
              Color(0xFFE94560),
              Colors.white,
              Color(0xFF00D2FF),
              Color(0xFFFF6B6B),
            ],
          ),
        ),
      ],
    );
  }
}

extension PathExtension on Path {
  void addStar(Rect rect) {
    final center = rect.center;
    final radius = rect.width / 2;
    final innerRadius = radius * 0.4;

    moveTo(center.dx, center.dy - radius);
    for (int i = 0; i < 5; i++) {
      final angle = -pi / 2 + i * 2 * pi / 5;
      final innerAngle = angle + pi / 5;

      lineTo(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      lineTo(
        center.dx + innerRadius * cos(innerAngle),
        center.dy + innerRadius * sin(innerAngle),
      );
    }
    close();
  }
}