import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/Login/controller/login_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/strings.dart';
import '../../../routes/admin_route.dart';
import 'controller/admin_splash_screen_controller.dart';

class AdminSplashScreen extends StatefulWidget {
  const AdminSplashScreen({super.key});

  @override
  State<AdminSplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<AdminSplashScreen>
    with TickerProviderStateMixin {
  final SplashController splashController = Get.put(SplashController());

  @override
  void initState() {
    super.initState();
    splashController.initializeAnimations();
    splashController.initializeApp();
  }

  @override
  void dispose() {
    splashController.timer?.cancel();
    splashController.logoController.dispose();
    splashController.questionsController.dispose();
    splashController.pulsController.dispose();
    splashController.floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            ...List.generate(8, (index) {
              return AnimatedBuilder(
                animation: splashController.floatingController,
                builder: (context, child) {
                  final double animValue =
                      (splashController.floatingController.value +
                          index * 0.2) %
                      1;
                  // final double size = 30 + (index % 3) * 10;
                  final double left =
                      (index * 60.0 + 40) %
                      (MediaQuery.of(context).size.width - 60);
                  final double top =
                      50 +
                      (MediaQuery.of(context).size.height - 200) * animValue;

                  return Positioned(
                    left: left,
                    top: top,
                    child: Opacity(
                      opacity: 0.1,
                      child: Transform.rotate(
                        angle: animValue * 2 * math.pi,
                        child: quizIcon(index),
                      ),
                    ),
                  );
                },
              );
            }),

            AnimatedBuilder(
              animation: splashController.questionsController,
              builder: (context, child) {
                return SlideTransition(
                  position: splashController.questionSlideAnimation,
                  child: FadeTransition(
                    opacity: splashController.questionFadeAnimation,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 100,
                          left: 50,
                          child: questionMark(Colors.blue.shade300, 24),
                        ),
                        Positioned(
                          top: 120,
                          right: 80,
                          child: questionMark(Colors.green.shade300, 18),
                        ),
                        Positioned(
                          bottom: 150,
                          left: 80,
                          child: questionMark(Colors.orange.shade300, 20),
                        ),
                        Positioned(
                          bottom: 200,
                          right: 60,
                          child: questionMark(Colors.purple.shade300, 22),
                        ),
                        Positioned(
                          top: 300,
                          left: 30,
                          child: questionMark(Colors.red.shade300, 16),
                        ),
                        Positioned(
                          top: 350,
                          right: 40,
                          child: questionMark(Colors.teal.shade300, 26),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  splashController.logoController,
                  splashController.pulsController,
                ]),
                builder: (context, child) {
                  return FadeTransition(
                    opacity: splashController.logoFadeAnimation,
                    child: ScaleTransition(
                      scale: splashController.logoScaleAnimation,
                      child: Transform.scale(
                        scale: splashController.pulsAnimation.value,
                        child: Image.asset(appImageIcon, width: 250),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget questionMark(Color color, double size) {
    return Text(
      "?",
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget quizIcon(int index) {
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

    return Icon(
      icons[index % icons.length],
      size: 30,
      color: colors[index % colors.length],
    );
  }
}
