// ignore_for_file: unnecessary_import, deprecated_member_use, use_key_in_widget_constructors

import 'package:ezoo/login_screen/login_screen.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:google_fonts/google_fonts.dart';




class SplashScreen extends StatefulWidget {
  
  

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Animation Controllers
  late AnimationController _drawController;
  late AnimationController _fadeController;
  late AnimationController _floatController;
  late AnimationController _loadingController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    // 1. Car Outline Draw Animation (3s ease-in-out)
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // 2. Text Fade In Up (1s duration, delayed by 0.5s)
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    // 3. Floating Animation (6s infinite)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // 4. Loading Bar Animation (1.5s infinite)
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // 5. Glow Pulse Animation (3s infinite)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true); // Reverse to simulate pulse up/down

    // Start Sequence
    _startAnimations();
  }

  void _startAnimations() async {
    // 1. Start the car drawing
    _drawController.forward();

    // 2. Wait 0.5s then start text fade
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) _fadeController.forward();

    // 3. Wait for the remaining time (Total desired time - time already elapsed)
    // You want 4 seconds total. We already waited 0.5s.
    // So we wait 3.5s more.
    await Future.delayed(const Duration(milliseconds: 4000));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // A smooth Fade Transition
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _drawController.dispose();
    _fadeController.dispose();
    _floatController.dispose();
    _loadingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // ignore: unused_local_variable
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // --- Background Patterns ---
          
          // Top Left Pattern
          Positioned(
            top: 0,
            left: 0,
            child: Opacity(
              opacity: 0.9,
              child: CustomPaint(
                size: const Size(256, 256), // w-64 h-64
                painter: TrianglePatternPainter(isBottom: false),
              ),
            ),
          ),

          // Bottom Right Pattern (Rotated)
          Positioned(
            bottom: 0,
            right: 0,
            child: Transform.rotate(
              angle: math.pi,
              child: Opacity(
                opacity: 0.9,
                child: CustomPaint(
                  size: const Size(288, 288), // w-72 h-72
                  painter: TrianglePatternPainter(isBottom: true),
                ),
              ),
            ),
          ),

        

          // --- Main Content ---
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. Car Graphic Section
              SizedBox(
                width: 192, // w-48
                height: 192, // h-48
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Blue Glow Pulse
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: isDark 
                              ? 0.1 + (_pulseController.value * 0.1) // 0.1 to 0.2
                              : 0.2 + (_pulseController.value * 0.2), // 0.2 to 0.4
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              color: Colors.blue[400],
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ).blur(radius: 40),
                        );
                      },
                    ),

                    // Floating Car SVG
                    AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) {
                        // Float animation: 0 -> -10 -> 0
                        // sin(0..2pi) goes -1..1. We want 0..-10..0.
                        // We can map sine wave to translation.
                        final floatY = -10 * (0.5 + 0.5 * math.sin(_floatController.value * 2 * math.pi));
                        
                        return Transform.translate(
                          offset: Offset(0, floatY),
                          child: SizedBox(
                            width: 160, // w-40
                            height: 160, // h-40
                            child: AnimatedBuilder(
                              animation: _drawController,
                              builder: (context, child) {
                                return CustomPaint(
                                  painter: CarPainter(
                                    progress: Curves.easeInOut.transform(_drawController.value),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32), // mb-8

              // 2. Text Section (Fade In Up)
              AnimatedBuilder(
                animation: _fadeController,
                builder: (context, child) {
                  final val = Curves.easeOut.transform(_fadeController.value);
                  final opacity = val;
                  final translateY = 20 * (1 - val);

                  return Opacity(
                    opacity: opacity,
                    child: Transform.translate(
                      offset: Offset(0, translateY),
                      child: Column(
                        children: [
                          // Gradient "Ccar"
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF1A73E8), Color(0xFF4DAAFF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                            child: Text(
                              'Ccar',
                              style: GoogleFonts.exo2(
                                fontSize: 60, // text-6xl
                                fontWeight: FontWeight.w900, // font-black
                                height: 1.0,
                                letterSpacing: -1.5, // tracking-tight
                                color: Colors.white,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 8), // mb-2

                          // Divider Line + Subtitle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                height: 1,
                                width: 32,
                                color: isDark ? Colors.grey[700] : Colors.grey[300],
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'PREMIUM MOBILITY',
                                  style: GoogleFonts.exo2(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 4.2, // 0.3em ~ 4.2px
                                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                                  ),
                                ),
                              ),
                              Container(
                                height: 1,
                                width: 32,
                                color: isDark ? Colors.grey[700] : Colors.grey[300],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          // --- Bottom Loading Indicator ---
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _fadeController,
              builder: (context, child) {
                // The loading bar appears after the text, roughly 1.5s delay in CSS
                // We'll just attach it to the end of the fade controller for simplicity
                // or use a separate delay logic. Given CSS `1.5s delay`, it starts late.
                final opacity = (_fadeController.value > 0.8) ? (_fadeController.value - 0.8) * 5 : 0.0;
                
                return Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Column(
                    children: [
                      // Loading Bar Container
                      Container(
                        width: 48,
                        height: 4,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: AnimatedBuilder(
                          animation: _loadingController,
                          builder: (context, child) {
                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final w = constraints.maxWidth;
                                // CSS: translateX(-100%) to translateX(200%)
                                // Range is -w to 2*w
                                final offset = -w + (3 * w * Curves.easeInOut.transform(_loadingController.value));
                                
                                return Stack(
                                  children: [
                                    Positioned(
                                      left: offset,
                                      child: Container(
                                        width: w / 2, // w-1/2
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1A73E8), // primary
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ),
                 
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------
// Custom Painters
// --------------------------------------------------------------------------

class CarPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  CarPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();
    
    // Scale the SVG (200x120 viewBox) to the container size
    final scaleX = size.width / 200;
    final scaleY = size.height / 120;
    
    // Helper to scale points
    void moveTo(double x, double y) => path.moveTo(x * scaleX, y * scaleY);
    void lineTo(double x, double y) => path.lineTo(x * scaleX, y * scaleY);
    void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) =>
        path.cubicTo(x1 * scaleX, y1 * scaleY, x2 * scaleX, y2 * scaleY, x3 * scaleX, y3 * scaleY);

    // SVG Path Command Translation
    // M 20,70 L 40,70 C 45,70 50,65 55,50 
    moveTo(20, 70);
    lineTo(40, 70);
    cubicTo(45, 70, 50, 65, 55, 50);
    
    // L 70,30 C 75,20 85,20 90,20 
    lineTo(70, 30);
    cubicTo(75, 20, 85, 20, 90, 20);
    
    // L 130,20 C 145,20 155,30 160,40 
    lineTo(130, 20);
    cubicTo(145, 20, 155, 30, 160, 40);
    
    // L 175,70 L 190,70 C 195,70 200,75 200,80 
    lineTo(175, 70);
    lineTo(190, 70);
    cubicTo(195, 70, 200, 75, 200, 80);
    
    // L 200,90 C 200,95 195,100 190,100 L 170,100 
    lineTo(200, 90);
    cubicTo(200, 95, 195, 100, 190, 100);
    lineTo(170, 100);
    
    // M 40,100 L 20,100 C 10,100 0,95 0,90 
    path.moveTo(40 * scaleX, 100 * scaleY); // New sub-path
    lineTo(20, 100);
    cubicTo(10, 100, 0, 95, 0, 90);
    
    // L 0,80 C 0,75 5,70 10,70 L 20,70
    lineTo(0, 80);
    cubicTo(0, 75, 5, 70, 10, 70);
    lineTo(20, 70);
    
    // Wheel Arches:
    // M 40,100 A 15,15 0 0 1 70,100
    // Flutter arcToPoint uses radius
    path.moveTo(40 * scaleX, 100 * scaleY);
    path.arcToPoint(
      Offset(70 * scaleX, 100 * scaleY),
      radius: Radius.circular(15 * scaleX),
      largeArc: false,
      clockwise: true,
    );
    
    // M 140,100 A 15,15 0 0 1 170,100
    path.moveTo(140 * scaleX, 100 * scaleY);
    path.arcToPoint(
      Offset(170 * scaleX, 100 * scaleY),
      radius: Radius.circular(15 * scaleX),
      largeArc: false,
      clockwise: true,
    );
    
    // Wheels (Circles)
    // cx="55" cy="100" r="14"
    path.addOval(Rect.fromCenter(center: Offset(55 * scaleX, 100 * scaleY), width: 28 * scaleX, height: 28 * scaleY));
    // cx="155" cy="100" r="14"
    path.addOval(Rect.fromCenter(center: Offset(155 * scaleX, 100 * scaleY), width: 28 * scaleX, height: 28 * scaleY));

    // Define Gradient Paint
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        colors: [Color(0xFF1A73E8), Color(0xFF4DAAFF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Draw Animated Path
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      final extractPath = metric.extractPath(0.0, metric.length * progress);
      canvas.drawPath(extractPath, paint);
    }
  }

  @override
  bool shouldRepaint(CarPainter oldDelegate) => oldDelegate.progress != progress;
}

class TrianglePatternPainter extends CustomPainter {
  final bool isBottom;
  TrianglePatternPainter({required this.isBottom});

  @override
  void paint(Canvas canvas, Size size) {
    // Colors
    const primary = Color(0xFF1A73E8);
    const triangleDark = Color(0xFF0C4A6E);
    const triangleMed = Color(0xFF0EA5E9);
    const triangleLight = Color(0xFFBAE6FD);
    const triangleAccent = Color(0xFF0369A1);

    final Paint paint = Paint()..style = PaintingStyle.fill;
    final Path path = Path();

    // Scale from SVG 200x200
    final sx = size.width / 200;
    final sy = size.height / 200;

    void drawPoly(List<Offset> points, Color color) {
      path.reset();
      path.addPolygon(points.map((p) => Offset(p.dx * sx, p.dy * sy)).toList(), true);
      paint.color = color;
      canvas.drawPath(path, paint);
    }

    if (!isBottom) {
      // Top Left SVG Pattern
      drawPoly([const Offset(0,0), const Offset(50,0), const Offset(25,43)], triangleDark);
      drawPoly([const Offset(50,0), const Offset(100,0), const Offset(75,43)], triangleLight);
      drawPoly([const Offset(100,0), const Offset(150,0), const Offset(125,43)], primary);
      drawPoly([const Offset(25,43), const Offset(75,43), const Offset(50,0)], triangleMed);
      drawPoly([const Offset(75,43), const Offset(125,43), const Offset(100,0)], triangleDark);
      drawPoly([const Offset(0,0), const Offset(0,86), const Offset(25,43)], triangleLight);
      drawPoly([const Offset(25,43), const Offset(75,43), const Offset(50,86)], primary);
      drawPoly([const Offset(75,43), const Offset(125,43), const Offset(100,86)], triangleLight);
      drawPoly([const Offset(50,86), const Offset(100,86), const Offset(75,43)], triangleAccent);
      drawPoly([const Offset(0,86), const Offset(50,86), const Offset(25,43)], triangleMed);
      drawPoly([const Offset(0,86), const Offset(0,172), const Offset(25,129)], primary);
      drawPoly([const Offset(0,86), const Offset(50,86), const Offset(25,129)], triangleDark);
      drawPoly([const Offset(25,129), const Offset(75,129), const Offset(50,86)], triangleLight);
      drawPoly([const Offset(0,172), const Offset(50,172), const Offset(25,129)], triangleMed);
    } else {
      // Bottom Right SVG Pattern (Colors differ slightly in the HTML source provided)
      drawPoly([const Offset(0,0), const Offset(50,0), const Offset(25,43)], primary);
      drawPoly([const Offset(50,0), const Offset(100,0), const Offset(75,43)], triangleLight);
      drawPoly([const Offset(100,0), const Offset(150,0), const Offset(125,43)], triangleDark);
      drawPoly([const Offset(25,43), const Offset(75,43), const Offset(50,0)], triangleMed);
      drawPoly([const Offset(75,43), const Offset(125,43), const Offset(100,0)], primary);
      drawPoly([const Offset(25,43), const Offset(75,43), const Offset(50,86)], triangleAccent);
      drawPoly([const Offset(75,43), const Offset(125,43), const Offset(100,86)], triangleLight);
      drawPoly([const Offset(50,86), const Offset(100,86), const Offset(75,43)], triangleDark);
      drawPoly([const Offset(0,86), const Offset(50,86), const Offset(25,43)], triangleMed);
      drawPoly([const Offset(0,86), const Offset(50,86), const Offset(25,129)], primary);
      drawPoly([const Offset(25,129), const Offset(75,129), const Offset(50,86)], triangleLight);
      drawPoly([const Offset(0,172), const Offset(50,172), const Offset(25,129)], triangleMed);
    }
  }

  @override
  bool shouldRepaint(TrianglePatternPainter oldDelegate) => oldDelegate.isBottom != isBottom;
}

// --------------------------------------------------------------------------
// Helpers
// --------------------------------------------------------------------------

extension WidgetEffects on Widget {
  Widget blur({double radius = 10}) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: radius, sigmaY: radius),
      child: this,
    );
  }
}