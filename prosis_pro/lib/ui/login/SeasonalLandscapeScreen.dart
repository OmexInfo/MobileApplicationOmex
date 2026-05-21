// import 'dart:math' as math;
// import 'package:flutter/material.dart';
//
// class SeasonalLandscapeScreen extends StatefulWidget {
//   const SeasonalLandscapeScreen({super.key});
//
//   @override
//   State<SeasonalLandscapeScreen> createState() => _SeasonalLandscapeScreenState();
// }
//
// class _SeasonalLandscapeScreenState extends State<SeasonalLandscapeScreen> {
//   Season currentSeason = Season.winter;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Animated seasonal background
//           AnimatedSwitcher(
//             duration: const Duration(milliseconds: 800),
//             child: _buildSeasonalBackground(currentSeason),
//           ),
//
//           // Theme selector buttons
//           Positioned(
//             top: 50,
//             right: 20,
//             child: Column(
//               children: [
//                 _buildSeasonButton(
//                   season: Season.summer,
//                   icon: Icons.wb_sunny,
//                   color: const Color(0xFFFF9800),
//                   label: 'Summer',
//                 ),
//                 const SizedBox(height: 12),
//                 _buildSeasonButton(
//                   season: Season.winter,
//                   icon: Icons.ac_unit,
//                   color: const Color(0xFF4A90E2),
//                   label: 'Winter',
//                 ),
//                 const SizedBox(height: 12),
//                 _buildSeasonButton(
//                   season: Season.monsoon,
//                   icon: Icons.water_drop,
//                   color: const Color(0xFF607D8B),
//                   label: 'Monsoon',
//                 ),
//               ],
//             ),
//           ),
//
//           // Season name display
//           Positioned(
//             bottom: 40,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.3),
//                   borderRadius: BorderRadius.circular(5),
//                   border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
//                 ),
//                 child: Text(
//                   currentSeason.name.toUpperCase(),
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     letterSpacing: 2,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSeasonButton({
//     required Season season,
//     required IconData icon,
//     required Color color,
//     required String label,
//   }) {
//     final isSelected = currentSeason == season;
//
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           currentSeason = season;
//         });
//       },
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         width: isSelected ? 140 : 60,
//         height: 60,
//         decoration: BoxDecoration(
//           color: isSelected ? color : Colors.white.withOpacity(0.9),
//           borderRadius: BorderRadius.circular(5),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(0.3),
//               blurRadius: 15,
//               spreadRadius: isSelected ? 3 : 0,
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               icon,
//               color: isSelected ? Colors.white : color,
//               size: 28,
//             ),
//             if (isSelected) ...[
//               const SizedBox(width: 8),
//               Text(
//                 label,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSeasonalBackground(Season season) {
//     switch (season) {
//       case Season.summer:
//         return const SummerLandscape(key: ValueKey('summer'));
//       case Season.winter:
//         return const WinterLandscape(key: ValueKey('winter'));
//       case Season.monsoon:
//         return const MonsoonLandscape(key: ValueKey('monsoon'));
//     }
//   }
// }
//
// enum Season { summer, winter, monsoon }
//
// // ============ SUMMER LANDSCAPE ============
//
// class SummerLandscape extends StatefulWidget {
//   const SummerLandscape({super.key});
//
//   @override
//   State<SummerLandscape> createState() => _SummerLandscapeState();
// }
//
// class _SummerLandscapeState extends State<SummerLandscape>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 20),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         // Sky gradient
//         Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Color(0xFF87CEEB),
//                 Color(0xFF9ED7F0),
//                 Color(0xFFB4E1F5),
//                 Color(0xFFFFE5B4),
//               ],
//               stops: [0.0, 0.4, 0.7, 1.0],
//             ),
//           ),
//         ),
//
//         // Sun
//         AnimatedBuilder(
//           animation: _controller,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: SunPainter(animationValue: _controller.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//
//         // Landscape
//         CustomPaint(
//           painter: SummerLandscapePainter(),
//           size: Size.infinite,
//         ),
//
//         // Butterflies
//         AnimatedBuilder(
//           animation: _controller,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: ButterflyPainter(animationValue: _controller.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//
//         // Flying birds
//         AnimatedBuilder(
//           animation: _controller,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: BirdsPainter(animationValue: _controller.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//
//         // Animated boat on river
//         AnimatedBuilder(
//           animation: _controller,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: BoatPainter(animationValue: _controller.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//       ],
//     );
//   }
// }
//
// class SunPainter extends CustomPainter {
//   final double animationValue;
//
//   SunPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final sunCenter = Offset(size.width * 0.8, size.height * 0.15);
//     final sunRadius = 40.0;
//
//     // Sun glow
//     final glowPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           const Color(0xFFFFD700).withOpacity(0.3),
//           const Color(0xFFFFD700).withOpacity(0.0),
//         ],
//       ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius * 2));
//     canvas.drawCircle(sunCenter, sunRadius * 2, glowPaint);
//
//     // Sun body
//     final sunPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           const Color(0xFFFFEB3B),
//           const Color(0xFFFFC107),
//         ],
//       ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius));
//     canvas.drawCircle(sunCenter, sunRadius, sunPaint);
//
//     // Rotating sun rays
//     final rayPaint = Paint()
//       ..color = const Color(0xFFFFD700).withOpacity(0.6)
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke;
//
//     for (int i = 0; i < 12; i++) {
//       final angle = (i * math.pi / 6) + (animationValue * 2 * math.pi);
//       final start = Offset(
//         sunCenter.dx + (sunRadius + 10) * math.cos(angle),
//         sunCenter.dy + (sunRadius + 10) * math.sin(angle),
//       );
//       final end = Offset(
//         sunCenter.dx + (sunRadius + 25) * math.cos(angle),
//         sunCenter.dy + (sunRadius + 25) * math.sin(angle),
//       );
//       canvas.drawLine(start, end, rayPaint);
//     }
//   }
//
//   @override
//   bool shouldRepaint(SunPainter oldDelegate) => true;
// }
//
// class SummerLandscapePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     // Green hills
//     final hillPaint1 = Paint()
//       ..color = const Color(0xFF7CB342)
//       ..style = PaintingStyle.fill;
//
//     final hillPath1 = Path();
//     hillPath1.moveTo(0, size.height * 0.6);
//     hillPath1.quadraticBezierTo(
//       size.width * 0.25, size.height * 0.45,
//       size.width * 0.5, size.height * 0.55,
//     );
//     hillPath1.quadraticBezierTo(
//       size.width * 0.75, size.height * 0.65,
//       size.width, size.height * 0.5,
//     );
//     hillPath1.lineTo(size.width, size.height);
//     hillPath1.lineTo(0, size.height);
//     hillPath1.close();
//     canvas.drawPath(hillPath1, hillPaint1);
//
//     // Darker green hill
//     final hillPaint2 = Paint()
//       ..color = const Color(0xFF558B2F)
//       ..style = PaintingStyle.fill;
//
//     final hillPath2 = Path();
//     hillPath2.moveTo(0, size.height * 0.7);
//     hillPath2.quadraticBezierTo(
//       size.width * 0.3, size.height * 0.55,
//       size.width * 0.6, size.height * 0.65,
//     );
//     hillPath2.quadraticBezierTo(
//       size.width * 0.8, size.height * 0.7,
//       size.width, size.height * 0.6,
//     );
//     hillPath2.lineTo(size.width, size.height);
//     hillPath2.lineTo(0, size.height);
//     hillPath2.close();
//     canvas.drawPath(hillPath2, hillPaint2);
//
//     // Draw river with water
//     _drawRiver(canvas, size);
//
//     // Grass foreground
//     final grassPaint = Paint()
//       ..color = const Color(0xFF33691E)
//       ..style = PaintingStyle.fill;
//
//     final grassPath = Path();
//     grassPath.moveTo(0, size.height * 0.8);
//     for (double x = 0; x <= size.width; x += 20) {
//       final y = size.height * 0.8 + math.sin(x / 30) * 5;
//       grassPath.lineTo(x, y);
//     }
//     grassPath.lineTo(size.width, size.height);
//     grassPath.lineTo(0, size.height);
//     grassPath.close();
//     canvas.drawPath(grassPath, grassPaint);
//
//     // Draw trees
//     _drawSummerTree(canvas, Offset(size.width * 0.15, size.height * 0.65), 1.0);
//     _drawSummerTree(canvas, Offset(size.width * 0.3, size.height * 0.72), 0.8);
//     _drawSummerTree(canvas, Offset(size.width * 0.75, size.height * 0.68), 0.9);
//     _drawSummerTree(canvas, Offset(size.width * 0.85, size.height * 0.75), 1.1);
//
//     // Draw stone path
//     _drawPath(canvas, size);
//
//     // Draw house
//     _drawHouse(canvas, Offset(size.width * 0.5, size.height * 0.65), 1.0);
//
//     // Draw fence
//     _drawFence(canvas, size);
//
//     // Draw flowers and garden
//     final random = math.Random(42);
//     for (int i = 0; i < 50; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * 0.75 + random.nextDouble() * size.height * 0.15;
//       _drawFlower(canvas, Offset(x, y), random);
//     }
//
//     // Draw bushes
//     _drawBush(canvas, Offset(size.width * 0.38, size.height * 0.73), 0.8);
//     _drawBush(canvas, Offset(size.width * 0.62, size.height * 0.73), 0.8);
//   }
//
//   void _drawPath(Canvas canvas, Size size) {
//     final pathPaint = Paint()
//       ..color = const Color(0xFFBCAAA4)
//       ..style = PaintingStyle.fill;
//
//     final pathShadowPaint = Paint()
//       ..color = const Color(0xFF8D6E63).withOpacity(0.3)
//       ..style = PaintingStyle.fill;
//
//     // Stone path leading to house
//     for (double y = 0.78; y >= 0.65; y -= 0.04) {
//       final width = 0.12 + (0.65 - y) * 0.3;
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(size.width * 0.5, size.height * y),
//           width: size.width * width,
//           height: size.height * 0.03,
//         ),
//         pathPaint,
//       );
//
//       // Shadow
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(size.width * 0.5 + 2, size.height * y + 2),
//           width: size.width * width * 0.95,
//           height: size.height * 0.025,
//         ),
//         pathShadowPaint,
//       );
//     }
//
//     // Individual stones
//     final random = math.Random(789);
//     for (int i = 0; i < 20; i++) {
//       final x = size.width * (0.45 + random.nextDouble() * 0.1);
//       final y = size.height * (0.65 + random.nextDouble() * 0.13);
//       final stoneSize = 5.0 + random.nextDouble() * 8.0;
//
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x, y),
//           width: stoneSize,
//           height: stoneSize * 0.8,
//         ),
//         Paint()..color = const Color(0xFF9E9E9E),
//       );
//     }
//   }
//
//   void _drawFence(Canvas canvas, Size size) {
//     final fencePaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..style = PaintingStyle.fill;
//
//     final fenceTopPaint = Paint()
//       ..color = const Color(0xFFA1887F)
//       ..style = PaintingStyle.fill;
//
//     // Left fence
//     for (int i = 0; i < 8; i++) {
//       final x = size.width * (0.15 + i * 0.025);
//       final height = 35.0 + math.sin(i * 0.5) * 5;
//
//       canvas.drawRRect(
//         RRect.fromRectAndRadius(
//           Rect.fromLTWH(x, size.height * 0.68 - height, 3, height),
//           const Radius.circular(1.5),
//         ),
//         fencePaint,
//       );
//
//       // Fence top
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x + 1.5, size.height * 0.68 - height),
//           width: 5,
//           height: 6,
//         ),
//         fenceTopPaint,
//       );
//     }
//
//     // Horizontal bars - left
//     canvas.drawRect(
//       Rect.fromLTWH(size.width * 0.15, size.height * 0.655, size.width * 0.175, 2.5),
//       fencePaint,
//     );
//     canvas.drawRect(
//       Rect.fromLTWH(size.width * 0.15, size.height * 0.67, size.width * 0.175, 2.5),
//       fencePaint,
//     );
//
//     // Right fence
//     for (int i = 0; i < 8; i++) {
//       final x = size.width * (0.675 + i * 0.025);
//       final height = 35.0 + math.sin(i * 0.5) * 5;
//
//       canvas.drawRRect(
//         RRect.fromRectAndRadius(
//           Rect.fromLTWH(x, size.height * 0.68 - height, 3, height),
//           const Radius.circular(1.5),
//         ),
//         fencePaint,
//       );
//
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x + 1.5, size.height * 0.68 - height),
//           width: 5,
//           height: 6,
//         ),
//         fenceTopPaint,
//       );
//     }
//
//     // Horizontal bars - right
//     canvas.drawRect(
//       Rect.fromLTWH(size.width * 0.675, size.height * 0.655, size.width * 0.175, 2.5),
//       fencePaint,
//     );
//     canvas.drawRect(
//       Rect.fromLTWH(size.width * 0.675, size.height * 0.67, size.width * 0.175, 2.5),
//       fencePaint,
//     );
//   }
//
//   void _drawBush(Canvas canvas, Offset position, double scale) {
//     final bushPaint = Paint()
//       ..color = const Color(0xFF66BB6A)
//       ..style = PaintingStyle.fill;
//
//     final darkBushPaint = Paint()
//       ..color = const Color(0xFF4CAF50)
//       ..style = PaintingStyle.fill;
//
//     final baseSize = 30.0 * scale;
//
//     // Multiple overlapping circles for bushy look
//     canvas.drawCircle(Offset(position.dx - baseSize * 0.3, position.dy), baseSize * 0.5, darkBushPaint);
//     canvas.drawCircle(Offset(position.dx + baseSize * 0.3, position.dy), baseSize * 0.5, darkBushPaint);
//     canvas.drawCircle(Offset(position.dx, position.dy - baseSize * 0.2), baseSize * 0.6, bushPaint);
//     canvas.drawCircle(Offset(position.dx - baseSize * 0.15, position.dy + baseSize * 0.1), baseSize * 0.4, bushPaint);
//     canvas.drawCircle(Offset(position.dx + baseSize * 0.15, position.dy + baseSize * 0.1), baseSize * 0.4, bushPaint);
//   }
//
//   void _drawRiver(Canvas canvas, Size size) {
//     // River water
//     final riverPaint = Paint()
//       ..shader = LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [
//           const Color(0xFF42A5F5),
//           const Color(0xFF1E88E5),
//           const Color(0xFF1976D2),
//         ],
//         stops: const [0.0, 0.5, 1.0],
//       ).createShader(Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.08));
//
//     final riverPath = Path();
//     riverPath.moveTo(0, size.height * 0.72);
//
//     // Wavy river surface
//     for (double x = 0; x <= size.width; x += 20) {
//       final y = size.height * 0.72 + math.sin(x / 40) * 3;
//       riverPath.lineTo(x, y);
//     }
//
//     riverPath.lineTo(size.width, size.height * 0.8);
//
//     // Bottom edge
//     for (double x = size.width; x >= 0; x -= 20) {
//       final y = size.height * 0.8 + math.sin(x / 40 + math.pi) * 3;
//       riverPath.lineTo(x, y);
//     }
//
//     riverPath.close();
//     canvas.drawPath(riverPath, riverPaint);
//
//     // River bank shadows
//     final bankShadowPaint = Paint()
//       ..color = const Color(0xFF558B2F).withOpacity(0.5)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromLTWH(0, size.height * 0.72, size.width, 5),
//       bankShadowPaint,
//     );
//
//     // Water reflections/sparkles
//     final sparklePaint = Paint()
//       ..color = Colors.white.withOpacity(0.6)
//       ..style = PaintingStyle.fill;
//
//     final random = math.Random(1234);
//     for (int i = 0; i < 15; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * (0.73 + random.nextDouble() * 0.06);
//
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x, y),
//           width: 3 + random.nextDouble() * 4,
//           height: 2,
//         ),
//         sparklePaint,
//       );
//     }
//
//     // River reeds/grass on banks
//     final reedPaint = Paint()
//       ..color = const Color(0xFF558B2F)
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     for (int i = 0; i < 8; i++) {
//       final x = (i * size.width / 7) + random.nextDouble() * 20;
//       final height = 15 + random.nextDouble() * 10;
//
//       canvas.drawLine(
//         Offset(x, size.height * 0.72),
//         Offset(x + 5, size.height * 0.72 - height),
//         reedPaint,
//       );
//     }
//   }
//
//   void _drawHouse(Canvas canvas, Offset position, double scale) {
//     final baseSize = 80.0 * scale;
//
//     // House shadow
//     final shadowPaint = Paint()
//       ..color = Colors.black.withOpacity(0.15)
//       ..style = PaintingStyle.fill
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + 5, position.dy + baseSize * 0.3),
//         width: baseSize * 1.22,
//         height: baseSize * 0.75,
//       ),
//       shadowPaint,
//     );
//
//     // House walls
//     final wallPaint = Paint()
//       ..color = const Color(0xFFD32F2F)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy + baseSize * 0.2),
//         width: baseSize * 1.2,
//         height: baseSize * 0.8,
//       ),
//       wallPaint,
//     );
//
//     // Brick texture
//     final brickPaint = Paint()
//       ..color = const Color(0xFFC62828).withOpacity(0.3)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1;
//
//     for (int row = 0; row < 8; row++) {
//       final y = position.dy - baseSize * 0.18 + (row * baseSize * 0.1);
//       final offset = (row % 2) * baseSize * 0.15;
//       for (double x = -0.6; x < 0.6; x += 0.3) {
//         canvas.drawRect(
//           Rect.fromLTWH(
//             position.dx + baseSize * x + offset,
//             y,
//             baseSize * 0.28,
//             baseSize * 0.09,
//           ),
//           brickPaint,
//         );
//       }
//     }
//
//     // Roof
//     final roofPaint = Paint()
//       ..color = const Color(0xFF6D4C41)
//       ..style = PaintingStyle.fill;
//
//     final roofPath = Path();
//     roofPath.moveTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofPath.lineTo(position.dx, position.dy - baseSize * 0.6);
//     roofPath.lineTo(position.dx + baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofPath.close();
//     canvas.drawPath(roofPath, roofPaint);
//
//     // Roof tiles
//     final tilePaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5;
//
//     for (int i = 0; i < 10; i++) {
//       final startY = position.dy - baseSize * 0.15 - (i * baseSize * 0.045);
//       final width = (i * baseSize * 0.075);
//       canvas.drawLine(
//         Offset(position.dx - width, startY),
//         Offset(position.dx + width, startY),
//         tilePaint,
//       );
//     }
//
//     // Roof highlight
//     final roofHighlightPaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..style = PaintingStyle.fill;
//
//     final roofHighlightPath = Path();
//     roofHighlightPath.moveTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofHighlightPath.lineTo(position.dx, position.dy - baseSize * 0.6);
//     roofHighlightPath.lineTo(position.dx, position.dy - baseSize * 0.15);
//     roofHighlightPath.close();
//     canvas.drawPath(roofHighlightPath, roofHighlightPaint);
//
//     // Door
//     final doorPaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.45),
//           width: baseSize * 0.25,
//           height: baseSize * 0.4,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       doorPaint,
//     );
//
//     // Door panels
//     final doorPanelPaint = Paint()
//       ..color = const Color(0xFF4E342E)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.38),
//           width: baseSize * 0.18,
//           height: baseSize * 0.12,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       doorPanelPaint,
//     );
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.52),
//           width: baseSize * 0.18,
//           height: baseSize * 0.12,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       doorPanelPaint,
//     );
//
//     // Door knob with shine
//     final knobPaint = Paint()
//       ..color = const Color(0xFFFFD700)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.08, position.dy + baseSize * 0.45),
//       baseSize * 0.025,
//       knobPaint,
//     );
//
//     final knobShinePaint = Paint()
//       ..color = Colors.white.withOpacity(0.6)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.075, position.dy + baseSize * 0.44),
//       baseSize * 0.01,
//       knobShinePaint,
//     );
//
//     // Door mat
//     final matPaint = Paint()
//       ..color = const Color(0xFF8B4513)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.65),
//           width: baseSize * 0.28,
//           height: baseSize * 0.08,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       matPaint,
//     );
//
//     // Windows with shutters
//     final windowPaint = Paint()
//       ..color = const Color(0xFF81D4FA)
//       ..style = PaintingStyle.fill;
//
//     final windowFramePaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2.5;
//
//     final shutterPaint = Paint()
//       ..color = const Color(0xFF1B5E20)
//       ..style = PaintingStyle.fill;
//
//     // Left window with shutters
//     // Left shutter
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx - baseSize * 0.47, position.dy + baseSize * 0.15),
//           width: baseSize * 0.08,
//           height: baseSize * 0.22,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       shutterPaint,
//     );
//
//     // Window
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowPaint,
//     );
//
//     // Window reflection
//     final reflectionPaint = Paint()
//       ..color = Colors.white.withOpacity(0.3)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx - baseSize * 0.45,
//         position.dy + baseSize * 0.05,
//         baseSize * 0.08,
//         baseSize * 0.12,
//       ),
//       reflectionPaint,
//     );
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.05),
//       Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.25),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.45, position.dy + baseSize * 0.15),
//       Offset(position.dx - baseSize * 0.25, position.dy + baseSize * 0.15),
//       windowFramePaint,
//     );
//
//     // Right shutter
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx - baseSize * 0.23, position.dy + baseSize * 0.15),
//           width: baseSize * 0.08,
//           height: baseSize * 0.22,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       shutterPaint,
//     );
//
//     // Curtain
//     final curtainPaint = Paint()
//       ..color = const Color(0xFFFFFFFF).withOpacity(0.7)
//       ..style = PaintingStyle.fill;
//
//     final curtainPath = Path();
//     curtainPath.moveTo(position.dx - baseSize * 0.45, position.dy + baseSize * 0.05);
//     for (double x = -0.45; x <= -0.25; x += 0.02) {
//       final y = position.dy + baseSize * 0.05 + math.sin((x + 0.45) * 50) * baseSize * 0.01;
//       curtainPath.lineTo(position.dx + baseSize * x, y);
//     }
//     curtainPath.lineTo(position.dx - baseSize * 0.25, position.dy + baseSize * 0.25);
//     curtainPath.lineTo(position.dx - baseSize * 0.45, position.dy + baseSize * 0.25);
//     curtainPath.close();
//     canvas.drawPath(curtainPath, curtainPaint);
//
//     // Right window with shutters
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx + baseSize * 0.23, position.dy + baseSize * 0.15),
//           width: baseSize * 0.08,
//           height: baseSize * 0.22,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       shutterPaint,
//     );
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowPaint,
//     );
//
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx + baseSize * 0.37,
//         position.dy + baseSize * 0.05,
//         baseSize * 0.08,
//         baseSize * 0.12,
//       ),
//       reflectionPaint,
//     );
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.05),
//       Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.25),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.25, position.dy + baseSize * 0.15),
//       Offset(position.dx + baseSize * 0.45, position.dy + baseSize * 0.15),
//       windowFramePaint,
//     );
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx + baseSize * 0.47, position.dy + baseSize * 0.15),
//           width: baseSize * 0.08,
//           height: baseSize * 0.22,
//         ),
//         Radius.circular(baseSize * 0.01),
//       ),
//       shutterPaint,
//     );
//
//     // Curtain
//     final curtainPath2 = Path();
//     curtainPath2.moveTo(position.dx + baseSize * 0.25, position.dy + baseSize * 0.05);
//     for (double x = 0.25; x <= 0.45; x += 0.02) {
//       final y = position.dy + baseSize * 0.05 + math.sin((x - 0.25) * 50) * baseSize * 0.01;
//       curtainPath2.lineTo(position.dx + baseSize * x, y);
//     }
//     curtainPath2.lineTo(position.dx + baseSize * 0.45, position.dy + baseSize * 0.25);
//     curtainPath2.lineTo(position.dx + baseSize * 0.25, position.dy + baseSize * 0.25);
//     curtainPath2.close();
//     canvas.drawPath(curtainPath2, curtainPaint);
//
//     // Flower pots under windows
//     final potPaint = Paint()..color = const Color(0xFF8D6E63);
//     final flowerPaint1 = Paint()..color = const Color(0xFFE91E63);
//     final flowerPaint2 = Paint()..color = const Color(0xFFFF5722);
//
//     // Left pot
//     canvas.drawPath(
//       Path()
//         ..moveTo(position.dx - baseSize * 0.4, position.dy + baseSize * 0.25)
//         ..lineTo(position.dx - baseSize * 0.37, position.dy + baseSize * 0.3)
//         ..lineTo(position.dx - baseSize * 0.27, position.dy + baseSize * 0.3)
//         ..lineTo(position.dx - baseSize * 0.3, position.dy + baseSize * 0.25)
//         ..close(),
//       potPaint,
//     );
//
//     for (int i = 0; i < 3; i++) {
//       canvas.drawCircle(
//         Offset(position.dx - baseSize * (0.35 - i * 0.03), position.dy + baseSize * 0.23),
//         baseSize * 0.02,
//         i % 2 == 0 ? flowerPaint1 : flowerPaint2,
//       );
//     }
//
//     // Right pot
//     canvas.drawPath(
//       Path()
//         ..moveTo(position.dx + baseSize * 0.3, position.dy + baseSize * 0.25)
//         ..lineTo(position.dx + baseSize * 0.27, position.dy + baseSize * 0.3)
//         ..lineTo(position.dx + baseSize * 0.37, position.dy + baseSize * 0.3)
//         ..lineTo(position.dx + baseSize * 0.4, position.dy + baseSize * 0.25)
//         ..close(),
//       potPaint,
//     );
//
//     for (int i = 0; i < 3; i++) {
//       canvas.drawCircle(
//         Offset(position.dx + baseSize * (0.32 + i * 0.03), position.dy + baseSize * 0.23),
//         baseSize * 0.02,
//         i % 2 == 0 ? flowerPaint2 : flowerPaint1,
//       );
//     }
//
//     // Chimney
//     final chimneyPaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx + baseSize * 0.35,
//         position.dy - baseSize * 0.5,
//         baseSize * 0.15,
//         baseSize * 0.4,
//       ),
//       chimneyPaint,
//     );
//
//     // Chimney bricks
//     for (int i = 0; i < 5; i++) {
//       canvas.drawLine(
//         Offset(position.dx + baseSize * 0.35, position.dy - baseSize * (0.5 - i * 0.08)),
//         Offset(position.dx + baseSize * 0.5, position.dy - baseSize * (0.5 - i * 0.08)),
//         Paint()..color = const Color(0xFF6D4C41)..strokeWidth = 1,
//       );
//     }
//
//     // Chimney top
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx + baseSize * 0.32,
//         position.dy - baseSize * 0.52,
//         baseSize * 0.21,
//         baseSize * 0.05,
//       ),
//       chimneyPaint,
//     );
//
//     // Smoke with more detail
//     final smokePaint = Paint()
//       ..color = Colors.grey.withOpacity(0.5)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.42, position.dy - baseSize * 0.55),
//       baseSize * 0.04,
//       smokePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.38, position.dy - baseSize * 0.6),
//       baseSize * 0.05,
//       smokePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.44, position.dy - baseSize * 0.65),
//       baseSize * 0.045,
//       smokePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.4, position.dy - baseSize * 0.7),
//       baseSize * 0.04,
//       Paint()..color = Colors.grey.withOpacity(0.3),
//     );
//
//     // Mailbox
//     final mailboxPaint = Paint()..color = const Color(0xFF1976D2);
//     final mailboxPostPaint = Paint()..color = const Color(0xFF5D4037);
//
//     // Post
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx - baseSize * 0.65, position.dy + baseSize * 0.5),
//           width: baseSize * 0.03,
//           height: baseSize * 0.25,
//         ),
//         Radius.circular(baseSize * 0.015),
//       ),
//       mailboxPostPaint,
//     );
//
//     // Box
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx - baseSize * 0.65, position.dy + baseSize * 0.33),
//           width: baseSize * 0.12,
//           height: baseSize * 0.08,
//         ),
//         Radius.circular(baseSize * 0.04),
//       ),
//       mailboxPaint,
//     );
//
//     // Flag
//     final flagPaint = Paint()..color = const Color(0xFFE53935);
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx - baseSize * 0.73,
//         position.dy + baseSize * 0.31,
//         baseSize * 0.05,
//         baseSize * 0.03,
//       ),
//       flagPaint,
//     );
//   }
//
//   void _drawSummerTree(Canvas canvas, Offset position, double scale) {
//     final trunkPaint = Paint()..color = const Color(0xFF5D4037);
//     final leafPaint = Paint()..color = const Color(0xFF43A047);
//
//     final baseSize = 50.0 * scale;
//
//     // Trunk
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.4),
//           width: baseSize * 0.2,
//           height: baseSize * 0.8,
//         ),
//         Radius.circular(baseSize * 0.1),
//       ),
//       trunkPaint,
//     );
//
//     // Leafy crown (circles)
//     canvas.drawCircle(
//       Offset(position.dx - baseSize * 0.3, position.dy - baseSize * 0.2),
//       baseSize * 0.4,
//       leafPaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.3, position.dy - baseSize * 0.2),
//       baseSize * 0.4,
//       leafPaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx, position.dy - baseSize * 0.5),
//       baseSize * 0.45,
//       leafPaint,
//     );
//   }
//
//   void _drawFlower(Canvas canvas, Offset position, math.Random random) {
//     final colors = [
//       const Color(0xFFE91E63),
//       const Color(0xFF9C27B0),
//       const Color(0xFFFF5722),
//       const Color(0xFFFFEB3B),
//     ];
//
//     final petalPaint = Paint()..color = colors[random.nextInt(colors.length)];
//     final centerPaint = Paint()..color = const Color(0xFFFFEB3B);
//
//     final petalSize = 3.0 + random.nextDouble() * 2.0;
//
//     // Draw petals
//     for (int i = 0; i < 5; i++) {
//       final angle = (i * 2 * math.pi / 5);
//       final petalCenter = Offset(
//         position.dx + petalSize * 1.5 * math.cos(angle),
//         position.dy + petalSize * 1.5 * math.sin(angle),
//       );
//       canvas.drawCircle(petalCenter, petalSize, petalPaint);
//     }
//
//     // Draw center
//     canvas.drawCircle(position, petalSize * 0.8, centerPaint);
//   }
//
//   @override
//   bool shouldRepaint(SummerLandscapePainter oldDelegate) => false;
// }
//
// class ButterflyPainter extends CustomPainter {
//   final double animationValue;
//
//   ButterflyPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final random = math.Random(789);
//
//     for (int i = 0; i < 5; i++) {
//       final baseX = random.nextDouble() * size.width;
//       final baseY = size.height * 0.3 + random.nextDouble() * size.height * 0.4;
//       final speed = 0.05 + random.nextDouble() * 0.1;
//
//       final x = baseX + math.sin(animationValue * 2 * math.pi * speed + i) * 100;
//       final y = baseY + math.cos(animationValue * 2 * math.pi * speed * 0.5 + i) * 50;
//
//       _drawButterfly(canvas, Offset(x, y), animationValue + i, random);
//     }
//   }
//
//   void _drawButterfly(Canvas canvas, Offset position, double phase, math.Random random) {
//     final wingPaint = Paint()
//       ..color = const Color(0xFFFF6F00).withOpacity(0.8)
//       ..style = PaintingStyle.fill;
//
//     final bodyPaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.fill;
//
//     final wingFlap = math.sin(phase * 20 * math.pi) * 0.3;
//
//     canvas.save();
//     canvas.translate(position.dx, position.dy);
//
//     // Left wing
//     canvas.save();
//     canvas.rotate(-0.5 + wingFlap);
//     final leftWingPath = Path();
//     leftWingPath.addOval(Rect.fromCenter(center: const Offset(-6, 0), width: 8, height: 12));
//     canvas.drawPath(leftWingPath, wingPaint);
//     canvas.restore();
//
//     // Right wing
//     canvas.save();
//     canvas.rotate(0.5 - wingFlap);
//     final rightWingPath = Path();
//     rightWingPath.addOval(Rect.fromCenter(center: const Offset(6, 0), width: 8, height: 12));
//     canvas.drawPath(rightWingPath, wingPaint);
//     canvas.restore();
//
//     // Body
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         const Rect.fromLTWH(-1, -4, 2, 8),
//         const Radius.circular(1),
//       ),
//       bodyPaint,
//     );
//
//     canvas.restore();
//   }
//
//   @override
//   bool shouldRepaint(ButterflyPainter oldDelegate) => true;
// }
//
// class BirdsPainter extends CustomPainter {
//   final double animationValue;
//
//   BirdsPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final birdPaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2
//       ..strokeCap = StrokeCap.round;
//
//     final random = math.Random(456);
//
//     // Multiple flocks of birds
//     for (int flock = 0; flock < 3; flock++) {
//       final flockY = size.height * (0.15 + flock * 0.12);
//       final flockSpeed = 0.03 + flock * 0.01;
//
//       for (int i = 0; i < 5; i++) {
//         final baseX = (animationValue * flockSpeed * size.width * 2) % (size.width + 100);
//         final x = baseX + i * 40 - 50;
//         final y = flockY + math.sin(animationValue * 4 * math.pi + i) * 10;
//
//         _drawBird(canvas, Offset(x, y), animationValue + i, birdPaint);
//       }
//     }
//   }
//
//   void _drawBird(Canvas canvas, Offset position, double phase, Paint paint) {
//     final wingAngle = math.sin(phase * 20 * math.pi) * 0.4;
//
//     canvas.save();
//     canvas.translate(position.dx, position.dy);
//
//     // Left wing
//     canvas.save();
//     canvas.rotate(-0.3 + wingAngle);
//     canvas.drawArc(
//       Rect.fromCenter(center: const Offset(-5, 0), width: 12, height: 8),
//       -math.pi / 4,
//       math.pi / 2,
//       false,
//       paint,
//     );
//     canvas.restore();
//
//     // Right wing
//     canvas.save();
//     canvas.rotate(0.3 - wingAngle);
//     canvas.drawArc(
//       Rect.fromCenter(center: const Offset(5, 0), width: 12, height: 8),
//       math.pi - math.pi / 4,
//       math.pi / 2,
//       false,
//       paint,
//     );
//     canvas.restore();
//
//     canvas.restore();
//   }
//
//   @override
//   bool shouldRepaint(BirdsPainter oldDelegate) => true;
// }
//
// class BoatPainter extends CustomPainter {
//   final double animationValue;
//
//   BoatPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     // Boat moves from left to right
//     final boatX = (animationValue * size.width * 1.3) % (size.width + 150) - 75;
//     final boatY = size.height * 0.76 + math.sin(animationValue * 8 * math.pi) * 3;
//
//     _drawBoat(canvas, Offset(boatX, boatY), 1.0);
//   }
//
//   void _drawBoat(Canvas canvas, Offset position, double scale) {
//     final baseSize = 40.0 * scale;
//
//     // Boat shadow in water
//     final shadowPaint = Paint()
//       ..color = Colors.black.withOpacity(0.2)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
//
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy + baseSize * 0.4),
//         width: baseSize * 1.5,
//         height: baseSize * 0.15,
//       ),
//       shadowPaint,
//     );
//
//     // Boat hull
//     final hullPaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..style = PaintingStyle.fill;
//
//     final hullPath = Path();
//     hullPath.moveTo(position.dx - baseSize * 0.6, position.dy + baseSize * 0.2);
//     hullPath.quadraticBezierTo(
//       position.dx - baseSize * 0.7,
//       position.dy + baseSize * 0.3,
//       position.dx - baseSize * 0.65,
//       position.dy + baseSize * 0.35,
//     );
//     hullPath.lineTo(position.dx + baseSize * 0.65, position.dy + baseSize * 0.35);
//     hullPath.quadraticBezierTo(
//       position.dx + baseSize * 0.7,
//       position.dy + baseSize * 0.3,
//       position.dx + baseSize * 0.6,
//       position.dy + baseSize * 0.2,
//     );
//     hullPath.close();
//     canvas.drawPath(hullPath, hullPaint);
//
//     // Boat interior
//     final interiorPaint = Paint()
//       ..color = const Color(0xFF6D4C41)
//       ..style = PaintingStyle.fill;
//
//     final interiorPath = Path();
//     interiorPath.moveTo(position.dx - baseSize * 0.5, position.dy + baseSize * 0.2);
//     interiorPath.lineTo(position.dx + baseSize * 0.5, position.dy + baseSize * 0.2);
//     interiorPath.lineTo(position.dx + baseSize * 0.55, position.dy + baseSize * 0.3);
//     interiorPath.lineTo(position.dx - baseSize * 0.55, position.dy + baseSize * 0.3);
//     interiorPath.close();
//     canvas.drawPath(interiorPath, interiorPaint);
//
//     // Seats
//     final seatPaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx - baseSize * 0.2, position.dy + baseSize * 0.25),
//           width: baseSize * 0.3,
//           height: baseSize * 0.08,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       seatPaint,
//     );
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx + baseSize * 0.2, position.dy + baseSize * 0.25),
//           width: baseSize * 0.3,
//           height: baseSize * 0.08,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       seatPaint,
//     );
//
//     // Oars
//     final oarPaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..strokeWidth = 2.5
//       ..strokeCap = StrokeCap.round;
//
//     final oarAngle = math.sin(animationValue * 10 * math.pi) * 0.3;
//
//     // Left oar
//     canvas.save();
//     canvas.translate(position.dx - baseSize * 0.4, position.dy + baseSize * 0.25);
//     canvas.rotate(-math.pi / 4 + oarAngle);
//     canvas.drawLine(
//       Offset.zero,
//       Offset(-baseSize * 0.5, 0),
//       oarPaint,
//     );
//     // Oar blade
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(-baseSize * 0.55, 0),
//         width: baseSize * 0.15,
//         height: baseSize * 0.08,
//       ),
//       Paint()..color = const Color(0xFF8D6E63),
//     );
//     canvas.restore();
//
//     // Right oar
//     canvas.save();
//     canvas.translate(position.dx + baseSize * 0.4, position.dy + baseSize * 0.25);
//     canvas.rotate(math.pi / 4 - oarAngle);
//     canvas.drawLine(
//       Offset.zero,
//       Offset(baseSize * 0.5, 0),
//       oarPaint,
//     );
//     // Oar blade
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(baseSize * 0.55, 0),
//         width: baseSize * 0.15,
//         height: baseSize * 0.08,
//       ),
//       Paint()..color = const Color(0xFF8D6E63),
//     );
//     canvas.restore();
//
//     // Person rowing (simple)
//     final personPaint = Paint()
//       ..color = const Color(0xFF1976D2)
//       ..style = PaintingStyle.fill;
//
//     // Body
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.25,
//       ),
//       personPaint,
//     );
//
//     // Head
//     final headPaint = Paint()
//       ..color = const Color(0xFFFFDBAC)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx, position.dy - baseSize * 0.05),
//       baseSize * 0.12,
//       headPaint,
//     );
//
//     // Hat
//     final hatPaint = Paint()
//       ..color = const Color(0xFFFFEB3B)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy - baseSize * 0.12),
//         width: baseSize * 0.25,
//         height: baseSize * 0.08,
//       ),
//       hatPaint,
//     );
//
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy - baseSize * 0.2),
//         width: baseSize * 0.15,
//         height: baseSize * 0.12,
//       ),
//       hatPaint,
//     );
//
//     // Water ripples behind boat
//     final ripplePaint = Paint()
//       ..color = Colors.white.withOpacity(0.4)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5;
//
//     for (int i = 0; i < 3; i++) {
//       canvas.drawArc(
//         Rect.fromCenter(
//           center: Offset(position.dx - baseSize * (0.7 + i * 0.2), position.dy + baseSize * 0.35),
//           width: baseSize * (0.6 + i * 0.3),
//           height: baseSize * 0.3,
//         ),
//         -math.pi / 6,
//         math.pi / 3,
//         false,
//         ripplePaint,
//       );
//     }
//   }
//
//   @override
//   bool shouldRepaint(BoatPainter oldDelegate) => true;
// }
//
// // ============ WINTER LANDSCAPE ============
//
// class WinterLandscape extends StatefulWidget {
//   const WinterLandscape({super.key});
//
//   @override
//   State<WinterLandscape> createState() => _WinterLandscapeState();
// }
//
// class _WinterLandscapeState extends State<WinterLandscape>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _snowController;
//
//   @override
//   void initState() {
//     super.initState();
//     _snowController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 10),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _snowController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Color(0xFF1E3C72),
//                 Color(0xFF2A5298),
//                 Color(0xFF7E9AC5),
//                 Color(0xFFB4C5D8),
//               ],
//               stops: [0.0, 0.3, 0.7, 1.0],
//             ),
//           ),
//         ),
//         CustomPaint(
//           painter: WinterLandscapePainter(),
//           size: Size.infinite,
//         ),
//         AnimatedBuilder(
//           animation: _snowController,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: SnowfallPainter(animationValue: _snowController.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//       ],
//     );
//   }
// }
//
// class WinterLandscapePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     _drawMountains(canvas, size);
//     _drawTrees(canvas, size);
//     _drawGroundSnow(canvas, size);
//     _drawIceCrystals(canvas, size);
//   }
//
//   void _drawMountains(Canvas canvas, Size size) {
//     final farMountainPaint = Paint()
//       ..color = const Color(0xFF4A6B8C).withOpacity(0.6)
//       ..style = PaintingStyle.fill;
//
//     final farMountainPath = Path();
//     farMountainPath.moveTo(0, size.height * 0.5);
//     farMountainPath.lineTo(size.width * 0.15, size.height * 0.35);
//     farMountainPath.lineTo(size.width * 0.3, size.height * 0.42);
//     farMountainPath.lineTo(size.width * 0.45, size.height * 0.3);
//     farMountainPath.lineTo(size.width * 0.6, size.height * 0.4);
//     farMountainPath.lineTo(size.width * 0.75, size.height * 0.35);
//     farMountainPath.lineTo(size.width, size.height * 0.45);
//     farMountainPath.lineTo(size.width, size.height * 0.5);
//     farMountainPath.close();
//     canvas.drawPath(farMountainPath, farMountainPaint);
//
//     final farSnowPaint = Paint()
//       ..color = Colors.white.withOpacity(0.8)
//       ..style = PaintingStyle.fill;
//
//     final peaks = [
//       {'x': 0.15, 'y': 0.35},
//       {'x': 0.45, 'y': 0.3},
//       {'x': 0.75, 'y': 0.35},
//     ];
//
//     for (var peak in peaks) {
//       final farSnowPath = Path();
//       farSnowPath.moveTo(size.width * (peak['x']! - 0.02), size.height * (peak['y']! + 0.02));
//       farSnowPath.lineTo(size.width * peak['x']!, size.height * peak['y']!);
//       farSnowPath.lineTo(size.width * (peak['x']! + 0.02), size.height * (peak['y']! + 0.02));
//       farSnowPath.close();
//       canvas.drawPath(farSnowPath, farSnowPaint);
//     }
//
//     final midMountainPaint = Paint()
//       ..color = const Color(0xFF5A7B9C).withOpacity(0.75)
//       ..style = PaintingStyle.fill;
//
//     final midMountainPath = Path();
//     midMountainPath.moveTo(0, size.height * 0.6);
//     midMountainPath.lineTo(size.width * 0.2, size.height * 0.45);
//     midMountainPath.lineTo(size.width * 0.35, size.height * 0.52);
//     midMountainPath.lineTo(size.width * 0.5, size.height * 0.4);
//     midMountainPath.lineTo(size.width * 0.65, size.height * 0.48);
//     midMountainPath.lineTo(size.width * 0.8, size.height * 0.42);
//     midMountainPath.lineTo(size.width, size.height * 0.55);
//     midMountainPath.lineTo(size.width, size.height * 0.6);
//     midMountainPath.close();
//     canvas.drawPath(midMountainPath, midMountainPaint);
//
//     final midSnowPaint = Paint()
//       ..color = Colors.white.withOpacity(0.9)
//       ..style = PaintingStyle.fill;
//
//     final midPeaks = [
//       {'x': 0.2, 'y': 0.45},
//       {'x': 0.5, 'y': 0.4},
//       {'x': 0.8, 'y': 0.42},
//     ];
//
//     for (var peak in midPeaks) {
//       final midSnowPath = Path();
//       midSnowPath.moveTo(size.width * (peak['x']! - 0.02), size.height * (peak['y']! + 0.02));
//       midSnowPath.lineTo(size.width * peak['x']!, size.height * peak['y']!);
//       midSnowPath.lineTo(size.width * (peak['x']! + 0.02), size.height * (peak['y']! + 0.02));
//       midSnowPath.close();
//       canvas.drawPath(midSnowPath, midSnowPaint);
//     }
//   }
//
//   void _drawTrees(Canvas canvas, Size size) {
//     // Draw frozen river first
//     _drawFrozenRiver(canvas, size);
//
//     final treePositions = [
//       {'x': 0.1, 'y': 0.58, 'scale': 0.8},
//       {'x': 0.15, 'y': 0.62, 'scale': 1.0},
//       {'x': 0.25, 'y': 0.6, 'scale': 0.9},
//       {'x': 0.7, 'y': 0.59, 'scale': 0.85},
//       {'x': 0.8, 'y': 0.63, 'scale': 1.1},
//       {'x': 0.88, 'y': 0.61, 'scale': 0.95},
//     ];
//
//     for (var pos in treePositions) {
//       _drawPineTree(
//         canvas,
//         Offset(size.width * (pos['x'] as double), size.height * (pos['y'] as double)),
//         pos['scale'] as double,
//       );
//     }
//
//     // Draw winter house
//     _drawWinterHouse(canvas, Offset(size.width * 0.5, size.height * 0.63), 1.0);
//   }
//
//   void _drawPineTree(Canvas canvas, Offset position, double scale) {
//     final treePaint = Paint()
//       ..color = const Color(0xFF1B4D3E)
//       ..style = PaintingStyle.fill;
//
//     final trunkPaint = Paint()
//       ..color = const Color(0xFF3E2723)
//       ..style = PaintingStyle.fill;
//
//     final snowPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.fill;
//
//     final baseSize = 40.0 * scale;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.3),
//           width: baseSize * 0.15,
//           height: baseSize * 0.6,
//         ),
//         Radius.circular(baseSize * 0.075),
//       ),
//       trunkPaint,
//     );
//
//     final layers = 4;
//     for (int i = 0; i < layers; i++) {
//       final layerY = position.dy - (i * baseSize * 0.25);
//       final layerWidth = baseSize * (1 - i * 0.15);
//
//       final treePath = Path();
//       treePath.moveTo(position.dx, layerY - baseSize * 0.3);
//       treePath.lineTo(position.dx - layerWidth * 0.5, layerY + baseSize * 0.1);
//       treePath.lineTo(position.dx + layerWidth * 0.5, layerY + baseSize * 0.1);
//       treePath.close();
//       canvas.drawPath(treePath, treePaint);
//
//       final snowPath = Path();
//       snowPath.moveTo(position.dx, layerY - baseSize * 0.3);
//       snowPath.lineTo(position.dx - layerWidth * 0.25, layerY - baseSize * 0.05);
//       snowPath.lineTo(position.dx + layerWidth * 0.25, layerY - baseSize * 0.05);
//       snowPath.close();
//       canvas.drawPath(snowPath, snowPaint);
//     }
//   }
//
//   void _drawWinterHouse(Canvas canvas, Offset position, double scale) {
//     final baseSize = 80.0 * scale;
//
//     // House walls - wooden cabin style
//     final wallPaint = Paint()
//       ..color = const Color(0xFF795548)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy + baseSize * 0.2),
//         width: baseSize * 1.2,
//         height: baseSize * 0.8,
//       ),
//       wallPaint,
//     );
//
//     // Wooden planks effect
//     final plankPaint = Paint()
//       ..color = const Color(0xFF6D4C41)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5;
//
//     for (int i = 0; i < 6; i++) {
//       final y = position.dy - baseSize * 0.15 + (i * baseSize * 0.15);
//       canvas.drawLine(
//         Offset(position.dx - baseSize * 0.6, y),
//         Offset(position.dx + baseSize * 0.6, y),
//         plankPaint,
//       );
//     }
//
//     // Roof with thick snow
//     final roofPaint = Paint()
//       ..color = const Color(0xFF4E342E)
//       ..style = PaintingStyle.fill;
//
//     final roofPath = Path();
//     roofPath.moveTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofPath.lineTo(position.dx, position.dy - baseSize * 0.6);
//     roofPath.lineTo(position.dx + baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofPath.close();
//     canvas.drawPath(roofPath, roofPaint);
//
//     // Snow on roof
//     final snowPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.fill;
//
//     final snowRoofPath = Path();
//     snowRoofPath.moveTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15);
//     snowRoofPath.quadraticBezierTo(
//       position.dx - baseSize * 0.4, position.dy - baseSize * 0.35,
//       position.dx, position.dy - baseSize * 0.6,
//     );
//     snowRoofPath.quadraticBezierTo(
//       position.dx + baseSize * 0.4, position.dy - baseSize * 0.35,
//       position.dx + baseSize * 0.75, position.dy - baseSize * 0.15,
//     );
//     snowRoofPath.lineTo(position.dx + baseSize * 0.75, position.dy - baseSize * 0.1);
//     snowRoofPath.lineTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.1);
//     snowRoofPath.close();
//     canvas.drawPath(snowRoofPath, snowPaint);
//
//     // Icicles
//     final iciclePaint = Paint()
//       ..color = const Color(0xFFE3F2FD)
//       ..style = PaintingStyle.fill;
//
//     for (double x = -0.6; x <= 0.6; x += 0.2) {
//       final iciclePath = Path();
//       iciclePath.moveTo(position.dx + baseSize * x, position.dy - baseSize * 0.1);
//       iciclePath.lineTo(position.dx + baseSize * x - baseSize * 0.02, position.dy - baseSize * 0.05);
//       iciclePath.lineTo(position.dx + baseSize * x, position.dy);
//       iciclePath.lineTo(position.dx + baseSize * x + baseSize * 0.02, position.dy - baseSize * 0.05);
//       iciclePath.close();
//       canvas.drawPath(iciclePath, iciclePaint);
//     }
//
//     // Door
//     final doorPaint = Paint()
//       ..color = const Color(0xFF3E2723)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.45),
//           width: baseSize * 0.25,
//           height: baseSize * 0.4,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       doorPaint,
//     );
//
//     // Door frame with snow
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(
//           position.dx - baseSize * 0.13,
//           position.dy + baseSize * 0.22,
//           baseSize * 0.26,
//           baseSize * 0.05,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       snowPaint,
//     );
//
//     // Windows with warm glow
//     final windowPaint = Paint()
//       ..color = const Color(0xFFFFD54F)
//       ..style = PaintingStyle.fill;
//
//     final windowFramePaint = Paint()
//       ..color = const Color(0xFF3E2723)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2;
//
//     // Left window
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowPaint,
//     );
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.05),
//       Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.25),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.45, position.dy + baseSize * 0.15),
//       Offset(position.dx - baseSize * 0.25, position.dy + baseSize * 0.15),
//       windowFramePaint,
//     );
//
//     // Right window
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowPaint,
//     );
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.05),
//       Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.25),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.25, position.dy + baseSize * 0.15),
//       Offset(position.dx + baseSize * 0.45, position.dy + baseSize * 0.15),
//       windowFramePaint,
//     );
//
//     // Chimney with snow
//     final chimneyPaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx + baseSize * 0.35,
//         position.dy - baseSize * 0.5,
//         baseSize * 0.15,
//         baseSize * 0.4,
//       ),
//       chimneyPaint,
//     );
//
//     // Snow on chimney
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(
//           position.dx + baseSize * 0.32,
//           position.dy - baseSize * 0.52,
//           baseSize * 0.21,
//           baseSize * 0.08,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       snowPaint,
//     );
//
//     // Warm smoke
//     final smokePaint = Paint()
//       ..color = Colors.grey.withOpacity(0.6)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.42, position.dy - baseSize * 0.55),
//       baseSize * 0.04,
//       smokePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.38, position.dy - baseSize * 0.6),
//       baseSize * 0.05,
//       smokePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.44, position.dy - baseSize * 0.65),
//       baseSize * 0.045,
//       smokePaint,
//     );
//   }
//
//   void _drawGroundSnow(Canvas canvas, Size size) {
//     final groundPaint = Paint()
//       ..shader = LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [
//           const Color(0xFFE8F4F8),
//           const Color(0xFFF5FBFD),
//           Colors.white,
//         ],
//       ).createShader(Rect.fromLTWH(0, size.height * 0.65, size.width, size.height * 0.35));
//
//     final groundPath = Path();
//     groundPath.moveTo(0, size.height * 0.65);
//
//     for (double x = 0; x <= size.width; x += size.width / 20) {
//       final y = size.height * 0.65 +
//           math.sin(x / size.width * math.pi * 4) * 15 +
//           math.cos(x / size.width * math.pi * 6) * 8;
//       groundPath.lineTo(x, y);
//     }
//
//     groundPath.lineTo(size.width, size.height);
//     groundPath.lineTo(0, size.height);
//     groundPath.close();
//
//     canvas.drawPath(groundPath, groundPaint);
//
//     // Snow drifts and shadows
//     final shadowPaint = Paint()
//       ..color = const Color(0xFFD5E8F0).withOpacity(0.3)
//       ..style = PaintingStyle.fill;
//
//     for (double x = 0; x < size.width; x += 80) {
//       final shadowPath = Path();
//       final y = size.height * 0.68;
//       shadowPath.addOval(Rect.fromCenter(
//         center: Offset(x, y),
//         width: 60,
//         height: 20,
//       ));
//       canvas.drawPath(shadowPath, shadowPaint);
//     }
//
//     // Draw snowman
//     _drawSnowman(canvas, Offset(size.width * 0.25, size.height * 0.75), 1.0);
//
//     // Draw sled
//     _drawSled(canvas, Offset(size.width * 0.75, size.height * 0.78), 0.8);
//
//     // Draw footprints in snow
//     _drawFootprints(canvas, size);
//   }
//
//   void _drawSnowman(Canvas canvas, Offset position, double scale) {
//     final snowPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.fill;
//
//     final shadowPaint = Paint()
//       ..color = const Color(0xFFE0E0E0)
//       ..style = PaintingStyle.fill;
//
//     final baseSize = 35.0 * scale;
//
//     // Shadows
//     canvas.drawOval(
//       Rect.fromCenter(
//         center: Offset(position.dx + 2, position.dy + baseSize * 0.45 + 2),
//         width: baseSize * 1.1,
//         height: baseSize * 0.25,
//       ),
//       shadowPaint,
//     );
//
//     // Bottom snowball
//     canvas.drawCircle(
//       Offset(position.dx, position.dy + baseSize * 0.4),
//       baseSize * 0.5,
//       snowPaint,
//     );
//
//     // Middle snowball
//     canvas.drawCircle(
//       Offset(position.dx, position.dy),
//       baseSize * 0.37,
//       snowPaint,
//     );
//
//     // Top snowball (head)
//     canvas.drawCircle(
//       Offset(position.dx, position.dy - baseSize * 0.5),
//       baseSize * 0.28,
//       snowPaint,
//     );
//
//     // Eyes
//     final eyePaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx - baseSize * 0.12, position.dy - baseSize * 0.55),
//       baseSize * 0.04,
//       eyePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.12, position.dy - baseSize * 0.55),
//       baseSize * 0.04,
//       eyePaint,
//     );
//
//     // Carrot nose
//     final nosePaint = Paint()
//       ..color = const Color(0xFFFF6F00)
//       ..style = PaintingStyle.fill;
//
//     final nosePath = Path();
//     nosePath.moveTo(position.dx, position.dy - baseSize * 0.48);
//     nosePath.lineTo(position.dx + baseSize * 0.25, position.dy - baseSize * 0.5);
//     nosePath.lineTo(position.dx, position.dy - baseSize * 0.45);
//     nosePath.close();
//     canvas.drawPath(nosePath, nosePaint);
//
//     // Smile
//     final smilePaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5
//       ..strokeCap = StrokeCap.round;
//
//     final smilePath = Path();
//     smilePath.moveTo(position.dx - baseSize * 0.15, position.dy - baseSize * 0.38);
//     smilePath.quadraticBezierTo(
//       position.dx,
//       position.dy - baseSize * 0.32,
//       position.dx + baseSize * 0.15,
//       position.dy - baseSize * 0.38,
//     );
//     canvas.drawPath(smilePath, smilePaint);
//
//     // Buttons
//     final buttonPaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 3; i++) {
//       canvas.drawCircle(
//         Offset(position.dx, position.dy - baseSize * 0.15 + i * baseSize * 0.15),
//         baseSize * 0.035,
//         buttonPaint,
//       );
//     }
//
//     // Hat
//     final hatPaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.fill;
//
//     // Brim
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy - baseSize * 0.72),
//           width: baseSize * 0.7,
//           height: baseSize * 0.08,
//         ),
//         Radius.circular(baseSize * 0.04),
//       ),
//       hatPaint,
//     );
//
//     // Top
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy - baseSize * 0.95),
//           width: baseSize * 0.45,
//           height: baseSize * 0.35,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       hatPaint,
//     );
//
//     // Stick arms
//     final stickPaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..strokeWidth = 2.5
//       ..strokeCap = StrokeCap.round;
//
//     // Left arm
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.35, position.dy - baseSize * 0.05),
//       Offset(position.dx - baseSize * 0.65, position.dy - baseSize * 0.25),
//       stickPaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.65, position.dy - baseSize * 0.25),
//       Offset(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15),
//       stickPaint,
//     );
//
//     // Right arm
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.35, position.dy - baseSize * 0.05),
//       Offset(position.dx + baseSize * 0.65, position.dy - baseSize * 0.25),
//       stickPaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.65, position.dy - baseSize * 0.25),
//       Offset(position.dx + baseSize * 0.75, position.dy - baseSize * 0.15),
//       stickPaint,
//     );
//   }
//
//   void _drawSled(Canvas canvas, Offset position, double scale) {
//     final sledPaint = Paint()
//       ..color = const Color(0xFFD32F2F)
//       ..style = PaintingStyle.fill;
//
//     final runnerPaint = Paint()
//       ..color = const Color(0xFF424242)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 3
//       ..strokeCap = StrokeCap.round;
//
//     final baseSize = 40.0 * scale;
//
//     // Sled body
//     final sledPath = Path();
//     sledPath.moveTo(position.dx - baseSize * 0.5, position.dy);
//     sledPath.lineTo(position.dx + baseSize * 0.5, position.dy);
//     sledPath.lineTo(position.dx + baseSize * 0.45, position.dy + baseSize * 0.15);
//     sledPath.lineTo(position.dx - baseSize * 0.45, position.dy + baseSize * 0.15);
//     sledPath.close();
//     canvas.drawPath(sledPath, sledPaint);
//
//     // Sled front curve
//     final frontPath = Path();
//     frontPath.moveTo(position.dx - baseSize * 0.5, position.dy);
//     frontPath.quadraticBezierTo(
//       position.dx - baseSize * 0.55,
//       position.dy - baseSize * 0.15,
//       position.dx - baseSize * 0.4,
//       position.dy - baseSize * 0.2,
//     );
//     canvas.drawPath(frontPath, Paint()..color = const Color(0xFFD32F2F)..strokeWidth = 3..style = PaintingStyle.stroke);
//
//     // Runners (bottom rails)
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.45, position.dy + baseSize * 0.15),
//       Offset(position.dx - baseSize * 0.55, position.dy - baseSize * 0.1),
//       runnerPaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.45, position.dy + baseSize * 0.15),
//       Offset(position.dx + baseSize * 0.35, position.dy - baseSize * 0.1),
//       runnerPaint,
//     );
//
//     // Rope
//     final ropePaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.4, position.dy - baseSize * 0.2),
//       Offset(position.dx - baseSize * 0.3, position.dy - baseSize * 0.25),
//       ropePaint,
//     );
//   }
//
//   void _drawFootprints(Canvas canvas, Size size) {
//     final printPaint = Paint()
//       ..color = const Color(0xFFB0BEC5).withOpacity(0.4)
//       ..style = PaintingStyle.fill;
//
//     final random = math.Random(999);
//
//     // Path of footprints
//     for (int i = 0; i < 12; i++) {
//       final x = size.width * (0.15 + i * 0.06);
//       final y = size.height * (0.72 + math.sin(i * 0.5) * 0.02);
//       final side = i % 2;
//
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x + side * 8, y),
//           width: 12,
//           height: 18,
//         ),
//         printPaint,
//       );
//
//       // Toes
//       for (int toe = 0; toe < 3; toe++) {
//         canvas.drawCircle(
//           Offset(x + side * 8 + (toe - 1) * 3, y - 10),
//           2,
//           printPaint,
//         );
//       }
//     }
//   }
//
//   void _drawFrozenRiver(Canvas canvas, Size size) {
//     // Frozen river ice
//     final icePaint = Paint()
//       ..shader = LinearGradient(
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//         colors: [
//           const Color(0xFFE3F2FD),
//           const Color(0xFFBBDEFB),
//           const Color(0xFFE1F5FE),
//         ],
//       ).createShader(Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.08));
//
//     final riverPath = Path();
//     riverPath.moveTo(0, size.height * 0.72);
//
//     for (double x = 0; x <= size.width; x += 20) {
//       final y = size.height * 0.72 + math.sin(x / 40) * 2;
//       riverPath.lineTo(x, y);
//     }
//
//     riverPath.lineTo(size.width, size.height * 0.8);
//
//     for (double x = size.width; x >= 0; x -= 20) {
//       final y = size.height * 0.8 + math.sin(x / 40 + math.pi) * 2;
//       riverPath.lineTo(x, y);
//     }
//
//     riverPath.close();
//     canvas.drawPath(riverPath, icePaint);
//
//     // Ice cracks
//     final crackPaint = Paint()
//       ..color = const Color(0xFF90CAF9).withOpacity(0.4)
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//
//     final random = math.Random(555);
//     for (int i = 0; i < 8; i++) {
//       final startX = random.nextDouble() * size.width;
//       final startY = size.height * (0.73 + random.nextDouble() * 0.06);
//
//       final crackPath = Path();
//       crackPath.moveTo(startX, startY);
//
//       var currentX = startX;
//       var currentY = startY;
//
//       for (int j = 0; j < 4; j++) {
//         currentX += (random.nextDouble() - 0.5) * 40;
//         currentY += (random.nextDouble() - 0.5) * 15;
//         crackPath.lineTo(currentX, currentY);
//       }
//
//       canvas.drawPath(crackPath, crackPaint);
//     }
//
//     // Ice shine/reflections
//     final shinePaint = Paint()
//       ..color = Colors.white.withOpacity(0.5)
//       ..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 12; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * (0.73 + random.nextDouble() * 0.06);
//
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x, y),
//           width: 8 + random.nextDouble() * 12,
//           height: 3,
//         ),
//         shinePaint,
//       );
//     }
//
//     // Frozen reeds poking through ice
//     final frozenReedPaint = Paint()
//       ..color = const Color(0xFF8D6E63).withOpacity(0.6)
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     for (int i = 0; i < 6; i++) {
//       final x = (i * size.width / 5) + random.nextDouble() * 30;
//       final height = 12 + random.nextDouble() * 8;
//
//       canvas.drawLine(
//         Offset(x, size.height * 0.72),
//         Offset(x + 3, size.height * 0.72 - height),
//         frozenReedPaint,
//       );
//     }
//   }
//
//   void _drawIceCrystals(Canvas canvas, Size size) {
//     final random = math.Random(99);
//     final crystalPaint = Paint()..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 30; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * 0.65 + random.nextDouble() * size.height * 0.15;
//       final opacity = 0.3 + random.nextDouble() * 0.4;
//
//       crystalPaint.color = Colors.white.withOpacity(opacity);
//
//       final crystalSize = 2.0 + random.nextDouble() * 3.0;
//       _drawStar(canvas, Offset(x, y), crystalSize, crystalPaint);
//     }
//   }
//
//   void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
//     final path = Path();
//     for (int i = 0; i < 8; i++) {
//       final angle = (i * math.pi / 4);
//       final radius = (i % 2 == 0) ? size : size * 0.4;
//       final x = center.dx + radius * math.cos(angle);
//       final y = center.dy + radius * math.sin(angle);
//
//       if (i == 0) {
//         path.moveTo(x, y);
//       } else {
//         path.lineTo(x, y);
//       }
//     }
//     path.close();
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(WinterLandscapePainter oldDelegate) => false;
// }
//
// class SnowfallPainter extends CustomPainter {
//   final double animationValue;
//
//   SnowfallPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.fill;
//
//     final random = math.Random(12345);
//
//     for (int layer = 0; layer < 3; layer++) {
//       final layerSpeed = 0.3 + (layer * 0.3);
//       final snowflakeCount = 50 - (layer * 10);
//
//       for (int i = 0; i < snowflakeCount; i++) {
//         final x = (random.nextDouble() * size.width +
//             math.sin(animationValue * 2 * math.pi + i) * 30) % size.width;
//         final baseY = random.nextDouble() * size.height * 1.5;
//         final y = (baseY + (animationValue * layerSpeed * size.height * 1.5)) % (size.height * 1.2);
//
//         final snowflakeSize = 2.0 + random.nextDouble() * 3.0 + (layer * 1.5);
//         final opacity = (0.4 + random.nextDouble() * 0.3) * (1 - layer * 0.2);
//
//         paint.color = Colors.white.withOpacity(opacity);
//
//         _drawDetailedSnowflake(
//           canvas,
//           Offset(x, y),
//           snowflakeSize,
//           paint,
//           animationValue * 2 * math.pi + i,
//         );
//       }
//     }
//   }
//
//   void _drawDetailedSnowflake(
//       Canvas canvas,
//       Offset center,
//       double size,
//       Paint paint,
//       double rotation,
//       ) {
//     canvas.save();
//     canvas.translate(center.dx, center.dy);
//     canvas.rotate(rotation);
//
//     for (int i = 0; i < 6; i++) {
//       canvas.save();
//       canvas.rotate((math.pi / 3) * i);
//
//       final branchPath = Path();
//       branchPath.moveTo(0, 0);
//       branchPath.lineTo(0, -size);
//       canvas.drawPath(branchPath, paint..strokeWidth = 1.0..style = PaintingStyle.stroke);
//
//       canvas.drawLine(
//         Offset(0, -size * 0.6),
//         Offset(-size * 0.3, -size * 0.75),
//         paint,
//       );
//       canvas.drawLine(
//         Offset(0, -size * 0.6),
//         Offset(size * 0.3, -size * 0.75),
//         paint,
//       );
//
//       canvas.drawLine(
//         Offset(0, -size * 0.3),
//         Offset(-size * 0.2, -size * 0.4),
//         paint,
//       );
//       canvas.drawLine(
//         Offset(0, -size * 0.3),
//         Offset(size * 0.2, -size * 0.4),
//         paint,
//       );
//
//       canvas.restore();
//     }
//
//     canvas.drawCircle(Offset.zero, size * 0.15, paint..style = PaintingStyle.fill);
//
//     canvas.restore();
//   }
//
//   @override
//   bool shouldRepaint(SnowfallPainter oldDelegate) => true;
// }
//
// // ============ MONSOON LANDSCAPE ============
//
// class MonsoonLandscape extends StatefulWidget {
//   const MonsoonLandscape({super.key});
//
//   @override
//   State<MonsoonLandscape> createState() => _MonsoonLandscapeState();
// }
//
// class _MonsoonLandscapeState extends State<MonsoonLandscape>
//     with TickerProviderStateMixin {
//   late AnimationController _rainController;
//   late AnimationController _lightningController;
//
//   @override
//   void initState() {
//     super.initState();
//     _rainController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     )..repeat();
//
//     _lightningController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 5),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _rainController.dispose();
//     _lightningController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         // Dark stormy sky
//         Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Color(0xFF2C3E50),
//                 Color(0xFF34495E),
//                 Color(0xFF455A64),
//                 Color(0xFF607D8B),
//               ],
//               stops: [0.0, 0.3, 0.6, 1.0],
//             ),
//           ),
//         ),
//
//         // Lightning effect
//         AnimatedBuilder(
//           animation: _lightningController,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: LightningPainter(animationValue: _lightningController.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//
//         // Landscape
//         CustomPaint(
//           painter: MonsoonLandscapePainter(),
//           size: Size.infinite,
//         ),
//
//         // Rain
//         AnimatedBuilder(
//           animation: _rainController,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: RainPainter(animationValue: _rainController.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//
//         // Clouds
//         AnimatedBuilder(
//           animation: _rainController,
//           builder: (context, child) {
//             return CustomPaint(
//               painter: CloudPainter(animationValue: _rainController.value),
//               size: Size.infinite,
//             );
//           },
//         ),
//       ],
//     );
//   }
// }
//
// class LightningPainter extends CustomPainter {
//   final double animationValue;
//
//   LightningPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     // Create lightning flash at specific intervals
//     final flashPhase = (animationValue * 10) % 1.0;
//
//     if (flashPhase < 0.1) {
//       final opacity = math.sin(flashPhase * 10 * math.pi);
//       final flashPaint = Paint()
//         ..color = Colors.white.withOpacity(opacity * 0.3);
//
//       canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), flashPaint);
//
//       // Draw lightning bolt
//       final boltPaint = Paint()
//         ..color = Colors.white.withOpacity(opacity * 0.8)
//         ..strokeWidth = 3
//         ..style = PaintingStyle.stroke;
//
//       final random = math.Random((animationValue * 100).toInt());
//       final startX = size.width * (0.3 + random.nextDouble() * 0.4);
//
//       final boltPath = Path();
//       boltPath.moveTo(startX, 0);
//
//       var currentX = startX;
//       var currentY = 0.0;
//
//       while (currentY < size.height * 0.4) {
//         final segmentLength = 30.0 + random.nextDouble() * 40.0;
//         final angle = math.pi / 2 + (random.nextDouble() - 0.5) * 0.8;
//
//         currentX += segmentLength * math.sin(angle);
//         currentY += segmentLength * math.cos(angle);
//
//         boltPath.lineTo(currentX, currentY);
//       }
//
//       canvas.drawPath(boltPath, boltPaint);
//     }
//   }
//
//   @override
//   bool shouldRepaint(LightningPainter oldDelegate) => true;
// }
//
// class MonsoonLandscapePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     // Wet dark green hills
//     final hillPaint1 = Paint()
//       ..color = const Color(0xFF2E7D32)
//       ..style = PaintingStyle.fill;
//
//     final hillPath1 = Path();
//     hillPath1.moveTo(0, size.height * 0.6);
//     hillPath1.quadraticBezierTo(
//       size.width * 0.25, size.height * 0.5,
//       size.width * 0.5, size.height * 0.55,
//     );
//     hillPath1.quadraticBezierTo(
//       size.width * 0.75, size.height * 0.6,
//       size.width, size.height * 0.52,
//     );
//     hillPath1.lineTo(size.width, size.height);
//     hillPath1.lineTo(0, size.height);
//     hillPath1.close();
//     canvas.drawPath(hillPath1, hillPaint1);
//
//     // Darker hill
//     final hillPaint2 = Paint()
//       ..color = const Color(0xFF1B5E20)
//       ..style = PaintingStyle.fill;
//
//     final hillPath2 = Path();
//     hillPath2.moveTo(0, size.height * 0.7);
//     hillPath2.quadraticBezierTo(
//       size.width * 0.3, size.height * 0.6,
//       size.width * 0.6, size.height * 0.65,
//     );
//     hillPath2.quadraticBezierTo(
//       size.width * 0.8, size.height * 0.68,
//       size.width, size.height * 0.62,
//     );
//     hillPath2.lineTo(size.width, size.height);
//     hillPath2.lineTo(0, size.height);
//     hillPath2.close();
//     canvas.drawPath(hillPath2, hillPaint2);
//
//     // Draw rainy river
//     _drawRainyRiver(canvas, size);
//
//     // Ground with puddles effect
//     final groundPaint = Paint()
//       ..color = const Color(0xFF33691E)
//       ..style = PaintingStyle.fill;
//
//     final groundPath = Path();
//     groundPath.moveTo(0, size.height * 0.8);
//     groundPath.lineTo(size.width, size.height * 0.78);
//     groundPath.lineTo(size.width, size.height);
//     groundPath.lineTo(0, size.height);
//     groundPath.close();
//     canvas.drawPath(groundPath, groundPaint);
//
//     // Draw wet trees
//     _drawWetTree(canvas, Offset(size.width * 0.2, size.height * 0.68), 1.0);
//     _drawWetTree(canvas, Offset(size.width * 0.35, size.height * 0.72), 0.8);
//     _drawWetTree(canvas, Offset(size.width * 0.7, size.height * 0.7), 0.9);
//     _drawWetTree(canvas, Offset(size.width * 0.85, size.height * 0.74), 1.1);
//
//     // Draw monsoon house
//     _drawMonsoonHouse(canvas, Offset(size.width * 0.5, size.height * 0.66), 1.0);
//
//     // Water puddles with ripples
//     final puddlePaint = Paint()
//       ..color = const Color(0xFF546E7A).withOpacity(0.5)
//       ..style = PaintingStyle.fill;
//
//     final ripplePaint = Paint()
//       ..color = const Color(0xFF78909C).withOpacity(0.3)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5;
//
//     for (double x = 0; x < size.width; x += 150) {
//       // Puddle
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(x + 50, size.height * 0.85),
//           width: 80,
//           height: 20,
//         ),
//         puddlePaint,
//       );
//
//       // Ripples
//       for (int r = 1; r <= 2; r++) {
//         canvas.drawOval(
//           Rect.fromCenter(
//             center: Offset(x + 50, size.height * 0.85),
//             width: 80 + r * 15,
//             height: 20 + r * 5,
//           ),
//           ripplePaint,
//         );
//       }
//     }
//
//     // Draw umbrella
//     _drawUmbrella(canvas, Offset(size.width * 0.82, size.height * 0.75), 1.0);
//
//     // Rain splashes on ground
//     _drawRainSplashes(canvas, size);
//   }
//
//   void _drawUmbrella(Canvas canvas, Offset position, double scale) {
//     final baseSize = 45.0 * scale;
//
//     // Handle
//     final handlePaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     final handlePath = Path();
//     handlePath.moveTo(position.dx, position.dy);
//     handlePath.lineTo(position.dx, position.dy + baseSize * 0.6);
//     handlePath.quadraticBezierTo(
//       position.dx + baseSize * 0.15,
//       position.dy + baseSize * 0.7,
//       position.dx + baseSize * 0.15,
//       position.dy + baseSize * 0.75,
//     );
//     canvas.drawPath(handlePath, handlePaint);
//
//     // Umbrella canopy
//     final canopyPaint = Paint()
//       ..color = const Color(0xFFE53935)
//       ..style = PaintingStyle.fill;
//
//     final canopyPath = Path();
//     canopyPath.moveTo(position.dx - baseSize * 0.6, position.dy);
//
//     // Create scalloped edge
//     for (int i = 0; i < 6; i++) {
//       final startX = position.dx - baseSize * 0.6 + (i * baseSize * 0.24);
//       final endX = startX + baseSize * 0.24;
//       final controlY = position.dy + baseSize * 0.1;
//
//       canopyPath.quadraticBezierTo(
//         (startX + endX) / 2,
//         controlY,
//         endX,
//         position.dy,
//       );
//     }
//
//     canopyPath.lineTo(position.dx + baseSize * 0.6, position.dy - baseSize * 0.15);
//     canopyPath.lineTo(position.dx, position.dy - baseSize * 0.3);
//     canopyPath.lineTo(position.dx - baseSize * 0.6, position.dy - baseSize * 0.15);
//     canopyPath.close();
//     canvas.drawPath(canopyPath, canopyPaint);
//
//     // Umbrella ribs
//     final ribPaint = Paint()
//       ..color = Colors.black
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//
//     for (int i = 0; i < 7; i++) {
//       final angle = -math.pi * 0.7 + (i * math.pi * 0.23);
//       final endX = position.dx + baseSize * 0.6 * math.cos(angle);
//       final endY = position.dy + baseSize * 0.05 * math.sin(angle);
//
//       canvas.drawLine(
//         Offset(position.dx, position.dy - baseSize * 0.3),
//         Offset(endX, endY),
//         ribPaint,
//       );
//     }
//
//     // Top point
//     final topPaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx, position.dy - baseSize * 0.3),
//       baseSize * 0.04,
//       topPaint,
//     );
//
//     // Water drops on umbrella
//     final dropletPaint = Paint()
//       ..color = const Color(0xFF81D4FA).withOpacity(0.7)
//       ..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 8; i++) {
//       final dropX = position.dx - baseSize * 0.5 + i * baseSize * 0.14;
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(dropX, position.dy + baseSize * 0.08),
//           width: 3,
//           height: 6,
//         ),
//         dropletPaint,
//       );
//     }
//   }
//
//   void _drawRainSplashes(Canvas canvas, Size size) {
//     final splashPaint = Paint()
//       ..color = Colors.white.withOpacity(0.4)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1
//       ..strokeCap = StrokeCap.round;
//
//     final random = math.Random(7777);
//
//     for (int i = 0; i < 30; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * (0.78 + random.nextDouble() * 0.15);
//
//       // Splash effect
//       for (int j = 0; j < 4; j++) {
//         final angle = (j * math.pi / 2) + random.nextDouble() * 0.5;
//         final length = 3 + random.nextDouble() * 5;
//
//         canvas.drawLine(
//           Offset(x, y),
//           Offset(x + length * math.cos(angle), y + length * math.sin(angle)),
//           splashPaint,
//         );
//       }
//     }
//   }
//
//   void _drawRainyRiver(Canvas canvas, Size size) {
//     // Turbulent rainy river
//     final riverPaint = Paint()
//       ..shader = LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [
//           const Color(0xFF546E7A),
//           const Color(0xFF455A64),
//           const Color(0xFF37474F),
//         ],
//       ).createShader(Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.08));
//
//     final riverPath = Path();
//     riverPath.moveTo(0, size.height * 0.72);
//
//     // Choppy water surface
//     for (double x = 0; x <= size.width; x += 15) {
//       final y = size.height * 0.72 + math.sin(x / 30) * 5 + math.cos(x / 20) * 3;
//       riverPath.lineTo(x, y);
//     }
//
//     riverPath.lineTo(size.width, size.height * 0.8);
//
//     for (double x = size.width; x >= 0; x -= 15) {
//       final y = size.height * 0.8 + math.sin(x / 30 + math.pi) * 4;
//       riverPath.lineTo(x, y);
//     }
//
//     riverPath.close();
//     canvas.drawPath(riverPath, riverPaint);
//
//     // Waves and ripples
//     final wavePaint = Paint()
//       ..color = const Color(0xFF78909C).withOpacity(0.5)
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//
//     final random = math.Random(888);
//     for (int i = 0; i < 12; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * (0.73 + random.nextDouble() * 0.06);
//
//       canvas.drawArc(
//         Rect.fromCenter(
//           center: Offset(x, y),
//           width: 20 + random.nextDouble() * 15,
//           height: 10,
//         ),
//         -math.pi / 3,
//         2 * math.pi / 3,
//         false,
//         wavePaint,
//       );
//     }
//
//     // Rain hitting water - splashes
//     final splashPaint = Paint()
//       ..color = Colors.white.withOpacity(0.4)
//       ..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 25; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * (0.72 + random.nextDouble() * 0.08);
//
//       // Small splash circles
//       canvas.drawCircle(Offset(x, y), 2, splashPaint);
//
//       // Ripple rings
//       canvas.drawCircle(
//         Offset(x, y),
//         4 + random.nextDouble() * 3,
//         Paint()
//           ..color = Colors.white.withOpacity(0.2)
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 1,
//       );
//     }
//
//     // Muddy water streaks
//     final streakPaint = Paint()
//       ..color = const Color(0xFF6D4C41).withOpacity(0.3)
//       ..strokeWidth = 3
//       ..strokeCap = StrokeCap.round;
//
//     for (int i = 0; i < 6; i++) {
//       final x = (i * size.width / 5) + random.nextDouble() * 30;
//       final y = size.height * 0.76;
//
//       canvas.drawLine(
//         Offset(x, y - 10),
//         Offset(x + 15, y + 10),
//         streakPaint,
//       );
//     }
//
//     // Debris (leaves, twigs)
//     final debrisPaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 8; i++) {
//       final x = random.nextDouble() * size.width;
//       final y = size.height * (0.74 + random.nextDouble() * 0.04);
//
//       canvas.save();
//       canvas.translate(x, y);
//       canvas.rotate(random.nextDouble() * math.pi * 2);
//
//       // Small twig/leaf
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset.zero,
//           width: 6,
//           height: 3,
//         ),
//         debrisPaint,
//       );
//
//       canvas.restore();
//     }
//   }
//
//   void _drawWetTree(Canvas canvas, Offset position, double scale) {
//     final trunkPaint = Paint()..color = const Color(0xFF3E2723);
//     final leafPaint = Paint()..color = const Color(0xFF1B5E20);
//
//     final baseSize = 50.0 * scale;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.4),
//           width: baseSize * 0.2,
//           height: baseSize * 0.8,
//         ),
//         Radius.circular(baseSize * 0.1),
//       ),
//       trunkPaint,
//     );
//
//     canvas.drawCircle(
//       Offset(position.dx - baseSize * 0.3, position.dy - baseSize * 0.2),
//       baseSize * 0.35,
//       leafPaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.3, position.dy - baseSize * 0.2),
//       baseSize * 0.35,
//       leafPaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx, position.dy - baseSize * 0.5),
//       baseSize * 0.4,
//       leafPaint,
//     );
//   }
//
//   void _drawMonsoonHouse(Canvas canvas, Offset position, double scale) {
//     final baseSize = 80.0 * scale;
//
//     // House walls - darker during rain
//     final wallPaint = Paint()
//       ..color = const Color(0xFF8D6E63)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx, position.dy + baseSize * 0.2),
//         width: baseSize * 1.2,
//         height: baseSize * 0.8,
//       ),
//       wallPaint,
//     );
//
//     // Wet wall effect (darker shade)
//     final wetPaint = Paint()
//       ..color = const Color(0xFF5D4037).withOpacity(0.3)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx - baseSize * 0.6,
//         position.dy - baseSize * 0.2,
//         baseSize * 0.3,
//         baseSize * 0.8,
//       ),
//       wetPaint,
//     );
//
//     // Roof - darker and wet
//     final roofPaint = Paint()
//       ..color = const Color(0xFF4E342E)
//       ..style = PaintingStyle.fill;
//
//     final roofPath = Path();
//     roofPath.moveTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofPath.lineTo(position.dx, position.dy - baseSize * 0.6);
//     roofPath.lineTo(position.dx + baseSize * 0.75, position.dy - baseSize * 0.15);
//     roofPath.close();
//     canvas.drawPath(roofPath, roofPaint);
//
//     // Wet roof shine
//     final shinePaint = Paint()
//       ..color = Colors.white.withOpacity(0.1)
//       ..style = PaintingStyle.fill;
//
//     final shinePath = Path();
//     shinePath.moveTo(position.dx - baseSize * 0.75, position.dy - baseSize * 0.15);
//     shinePath.lineTo(position.dx, position.dy - baseSize * 0.6);
//     shinePath.lineTo(position.dx, position.dy - baseSize * 0.15);
//     shinePath.close();
//     canvas.drawPath(shinePath, shinePaint);
//
//     // Water dripping from roof
//     final dropPaint = Paint()
//       ..color = const Color(0xFF90CAF9).withOpacity(0.6)
//       ..style = PaintingStyle.fill;
//
//     for (double x = -0.6; x <= 0.6; x += 0.25) {
//       canvas.drawOval(
//         Rect.fromCenter(
//           center: Offset(position.dx + baseSize * x, position.dy - baseSize * 0.13),
//           width: baseSize * 0.03,
//           height: baseSize * 0.06,
//         ),
//         dropPaint,
//       );
//     }
//
//     // Door
//     final doorPaint = Paint()
//       ..color = const Color(0xFF3E2723)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromCenter(
//           center: Offset(position.dx, position.dy + baseSize * 0.45),
//           width: baseSize * 0.25,
//           height: baseSize * 0.4,
//         ),
//         Radius.circular(baseSize * 0.02),
//       ),
//       doorPaint,
//     );
//
//     // Door knob
//     final knobPaint = Paint()
//       ..color = const Color(0xFF9E9E9E)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.08, position.dy + baseSize * 0.45),
//       baseSize * 0.02,
//       knobPaint,
//     );
//
//     // Windows with dim light (rainy atmosphere)
//     final windowPaint = Paint()
//       ..color = const Color(0xFFFFB74D).withOpacity(0.7)
//       ..style = PaintingStyle.fill;
//
//     final windowFramePaint = Paint()
//       ..color = const Color(0xFF3E2723)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2;
//
//     // Left window
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowPaint,
//     );
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.05),
//       Offset(position.dx - baseSize * 0.35, position.dy + baseSize * 0.25),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx - baseSize * 0.45, position.dy + baseSize * 0.15),
//       Offset(position.dx - baseSize * 0.25, position.dy + baseSize * 0.15),
//       windowFramePaint,
//     );
//
//     // Rain drops on window
//     final rainDropPaint = Paint()
//       ..color = const Color(0xFF81D4FA).withOpacity(0.5)
//       ..style = PaintingStyle.fill;
//
//     for (int i = 0; i < 5; i++) {
//       canvas.drawCircle(
//         Offset(
//           position.dx - baseSize * 0.35 + (i - 2) * baseSize * 0.04,
//           position.dy + baseSize * 0.15 + (i % 2) * baseSize * 0.04,
//         ),
//         baseSize * 0.015,
//         rainDropPaint,
//       );
//     }
//
//     // Right window
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowPaint,
//     );
//     canvas.drawRect(
//       Rect.fromCenter(
//         center: Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.15),
//         width: baseSize * 0.2,
//         height: baseSize * 0.2,
//       ),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.05),
//       Offset(position.dx + baseSize * 0.35, position.dy + baseSize * 0.25),
//       windowFramePaint,
//     );
//     canvas.drawLine(
//       Offset(position.dx + baseSize * 0.25, position.dy + baseSize * 0.15),
//       Offset(position.dx + baseSize * 0.45, position.dy + baseSize * 0.15),
//       windowFramePaint,
//     );
//
//     // Rain drops on right window
//     for (int i = 0; i < 5; i++) {
//       canvas.drawCircle(
//         Offset(
//           position.dx + baseSize * 0.35 + (i - 2) * baseSize * 0.04,
//           position.dy + baseSize * 0.15 + (i % 2) * baseSize * 0.04,
//         ),
//         baseSize * 0.015,
//         rainDropPaint,
//       );
//     }
//
//     // Chimney
//     final chimneyPaint = Paint()
//       ..color = const Color(0xFF5D4037)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx + baseSize * 0.35,
//         position.dy - baseSize * 0.5,
//         baseSize * 0.15,
//         baseSize * 0.4,
//       ),
//       chimneyPaint,
//     );
//
//     // Chimney top
//     canvas.drawRect(
//       Rect.fromLTWH(
//         position.dx + baseSize * 0.32,
//         position.dy - baseSize * 0.52,
//         baseSize * 0.21,
//         baseSize * 0.05,
//       ),
//       chimneyPaint,
//     );
//
//     // Light smoke (struggling in rain)
//     final smokePaint = Paint()
//       ..color = Colors.grey.withOpacity(0.4)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.42, position.dy - baseSize * 0.54),
//       baseSize * 0.035,
//       smokePaint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseSize * 0.39, position.dy - baseSize * 0.58),
//       baseSize * 0.04,
//       smokePaint,
//     );
//   }
//
//   @override
//   bool shouldRepaint(MonsoonLandscapePainter oldDelegate) => false;
// }
//
// class RainPainter extends CustomPainter {
//   final double animationValue;
//
//   RainPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final rainPaint = Paint()
//       ..color = Colors.white.withOpacity(0.6)
//       ..strokeWidth = 1.5
//       ..strokeCap = StrokeCap.round;
//
//     final random = math.Random(456);
//
//     for (int i = 0; i < 200; i++) {
//       final x = (random.nextDouble() * size.width + random.nextDouble() * 50) % size.width;
//       final baseY = random.nextDouble() * size.height;
//       final speed = 0.8 + random.nextDouble() * 0.4;
//       final y = (baseY + (animationValue * speed * size.height * 2)) % (size.height + 100);
//
//       final dropLength = 15.0 + random.nextDouble() * 10.0;
//
//       canvas.drawLine(
//         Offset(x, y),
//         Offset(x - 2, y + dropLength),
//         rainPaint,
//       );
//     }
//   }
//
//   @override
//   bool shouldRepaint(RainPainter oldDelegate) => true;
// }
//
// class CloudPainter extends CustomPainter {
//   final double animationValue;
//
//   CloudPainter({required this.animationValue});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final cloudPaint = Paint()
//       ..color = const Color(0xFF37474F).withOpacity(0.7)
//       ..style = PaintingStyle.fill;
//
//     final clouds = [
//       {'x': 0.2, 'y': 0.15, 'scale': 1.0},
//       {'x': 0.5, 'y': 0.1, 'scale': 1.2},
//       {'x': 0.8, 'y': 0.18, 'scale': 0.9},
//     ];
//
//     for (var cloud in clouds) {
//       final baseX = size.width * (cloud['x'] as double);
//       final offsetX = (animationValue * size.width * 0.1) % (size.width * 0.2);
//       final x = (baseX + offsetX) % (size.width + 100) - 50;
//       final y = size.height * (cloud['y'] as double);
//       final scale = cloud['scale'] as double;
//
//       _drawCloud(canvas, Offset(x, y), scale, cloudPaint);
//     }
//   }
//
//   void _drawCloud(Canvas canvas, Offset position, double scale, Paint paint) {
//     final baseRadius = 30.0 * scale;
//
//     canvas.drawCircle(Offset(position.dx, position.dy), baseRadius, paint);
//     canvas.drawCircle(
//       Offset(position.dx - baseRadius * 0.6, position.dy + baseRadius * 0.2),
//       baseRadius * 0.8,
//       paint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseRadius * 0.6, position.dy + baseRadius * 0.2),
//       baseRadius * 0.8,
//       paint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx - baseRadius * 0.3, position.dy - baseRadius * 0.3),
//       baseRadius * 0.6,
//       paint,
//     );
//     canvas.drawCircle(
//       Offset(position.dx + baseRadius * 0.3, position.dy - baseRadius * 0.3),
//       baseRadius * 0.6,
//       paint,
//     );
//   }
//
//   @override
//   bool shouldRepaint(CloudPainter oldDelegate) => true;
// }