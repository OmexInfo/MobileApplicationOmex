import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:omex_admin_exam/interviewer/screen/verification_screen.dart';

import '../../core/constants/strings.dart';

class InterviewSplashScreen extends StatefulWidget {
  const InterviewSplashScreen({super.key});

  @override
  State<InterviewSplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<InterviewSplashScreen> with TickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _logoController;
  late AnimationController _questionsController;
  late AnimationController _pulsController;
  late AnimationController _floatingController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<Offset> _questionSlideAnimation;
  late Animation<double> _questionFadeAnimation;
  late Animation<double> _pulsAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeApp();
  }

  void _initializeAnimations() {
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _questionsController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _pulsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _floatingController = AnimationController(duration: const Duration(seconds: 3), vsync: this);

    _logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));

    _logoFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));

    _questionSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _questionsController, curve: Curves.bounceOut));

    _questionFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _questionsController, curve: Curves.easeInOut));

    _pulsAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _pulsController, curve: Curves.easeInOut));

    _logoController.forward();

    Timer(const Duration(milliseconds: 800), () {
      if (mounted) _questionsController.forward();
    });

    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _pulsController.repeat(reverse: true);
        _floatingController.repeat();
      }
    });
  }

  Future<void> _initializeApp() async {
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => VerificationScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _logoController.dispose();
    _questionsController.dispose();
    _pulsController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          ...List.generate(8, (index) {
            return AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                final double animValue = (_floatingController.value + index * 0.2) % 1;
                // final double size = 30 + (index % 3) * 10;
                final double left = (index * 60.0 + 40) % (MediaQuery.of(context).size.width - 60);
                final double top = 50 + (MediaQuery.of(context).size.height - 200) * animValue;

                return Positioned(
                  left: left,
                  top: top,
                  child: Opacity(
                    opacity: 0.1,
                    child: Transform.rotate(
                      angle: animValue * 2 * math.pi,
                      child: _buildQuizIcon(index),
                    ),
                  ),
                );
              },
            );
          }),

          AnimatedBuilder(
            animation: _questionsController,
            builder: (context, child) {
              return SlideTransition(
                position: _questionSlideAnimation,
                child: FadeTransition(
                  opacity: _questionFadeAnimation,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 100,
                        left: 50,
                        child: _buildQuestionMark(Colors.blue.shade300, 24),
                      ),
                      Positioned(
                        top: 120,
                        right: 80,
                        child: _buildQuestionMark(Colors.green.shade300, 18),
                      ),

                      Positioned(
                        bottom: 150,
                        left: 80,
                        child: _buildQuestionMark(Colors.orange.shade300, 20),
                      ),
                      Positioned(
                        bottom: 200,
                        right: 60,
                        child: _buildQuestionMark(Colors.purple.shade300, 22),
                      ),

                      Positioned(
                        top: 300,
                        left: 30,
                        child: _buildQuestionMark(Colors.red.shade300, 16),
                      ),
                      Positioned(
                        top: 350,
                        right: 40,
                        child: _buildQuestionMark(Colors.teal.shade300, 26),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_logoController, _pulsController]),
              builder: (context, child) {
                return FadeTransition(
                  opacity: _logoFadeAnimation,
                  child: ScaleTransition(
                    scale: _logoScaleAnimation,
                    child: Transform.scale(
                      scale: _pulsAnimation.value,
                      child: Image.asset(appImageIcon, width: 250),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionMark(Color color, double size) {
    return Text("?", style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.bold));
  }

  Widget _buildQuizIcon(int index) {
    final icons = [
      Icons.quiz_outlined,
      Icons.lightbulb_outline,
      Icons.school_outlined,
      Icons.psychology_outlined,
      Icons.emoji_events_outlined,
      Icons.star_outline,
      Icons.trending_up_outlined,
      Icons.workspace_premium_outlined,
    ];

    final colors = [
      Colors.blue.shade200,
      Colors.green.shade200,
      Colors.orange.shade200,
      Colors.purple.shade200,
      Colors.red.shade200,
      Colors.teal.shade200,
      Colors.indigo.shade200,
      Colors.pink.shade200,
    ];

    return Icon(icons[index % icons.length], size: 30, color: colors[index % colors.length]);
  }
}
