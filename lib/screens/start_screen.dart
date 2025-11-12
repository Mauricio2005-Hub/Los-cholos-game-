import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/device_detector.dart';
import 'intro_screen.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    print('🎨 StartScreen initState');
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    print('📱 Build StartScreen - Tamaño: ${size.width} x ${size.height}');
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: Stack(
          children: [
            // Fondo de calle con pared
            _buildStreetBackground(size),
            
            // Título "LOS CHOLOS" con estilo pandillero
            _buildTitle(size),
            
            // Botón grande "INICIAR"
            _buildStartButton(size),
            
            // Información del dispositivo (debug)
            _buildDeviceInfo(size),
          ],
        ),
      ),
    );
  }

  Widget _buildStreetBackground(Size size) {
    final wallHeight = size.height * 0.5;
    final wallY = size.height * 0.5;
    
    return Positioned.fill(
      child: Stack(
        children: [
          // Cielo nocturno
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: wallY,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1a1a2e),
                    Color(0xFF0f0f1e),
                  ],
                ),
              ),
              child: CustomPaint(
                painter: StarsPainter(),
              ),
            ),
          ),
          
          // Pared de fondo (ladrillos)
          Positioned(
            top: wallY,
            left: 0,
            right: 0,
            height: wallHeight,
            child: CustomPaint(
              painter: WallPainter(),
            ),
          ),
          
          // Grafiti en la pared
          Positioned(
            top: wallY + 30,
            left: size.width * 0.15,
            child: Transform.rotate(
              angle: -0.26,
              child: const Text(
                'X3',
                style: TextStyle(
                  fontSize: 50,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 5,
                      offset: Offset(3, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Positioned(
            top: wallY + 40,
            right: size.width * 0.15,
            child: Transform.rotate(
              angle: 0.17,
              child: const Text(
                '13',
                style: TextStyle(
                  fontSize: 45,
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.white,
                      blurRadius: 3,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Calle (asfalto)
          Positioned(
            top: wallY + wallHeight,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: const Color(0xFF1a1a1a),
              child: CustomPaint(
                painter: StreetPainter(),
              ),
            ),
          ),
          
          // Borde de acera
          Positioned(
            top: wallY + wallHeight,
            left: 0,
            right: 0,
            height: 5,
            child: Container(color: const Color(0xFF666666)),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(Size size) {
    const titleText = 'LOS CHOLOS';
    final letters = titleText.split('');
    final titleSize = size.width > size.height ? 48.0 : 64.0;

    return Positioned(
      top: size.height * 0.1,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(letters.length, (index) {
          final rotation = (math.Random(index).nextDouble() - 0.5) * 0.3;
          final yOffset = (math.Random(index + 100).nextDouble() - 0.5) * 8;
          final color = index % 2 == 0 ? Colors.red : Colors.blue;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1.0),
            duration: Duration(milliseconds: 1000 + (index * 100)),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Transform.rotate(
                angle: rotation,
                child: Transform.translate(
                  offset: Offset(0, yOffset),
                  child: Opacity(
                    opacity: value,
                    child: Text(
                      letters[index],
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: color,
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 5,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildStartButton(Size size) {
    final buttonWidth = size.width > size.height ? size.width * 0.4 : size.width * 0.6;
    final buttonBottom = size.width > size.height ? size.height * 0.1 : size.height * 0.15;
    
    return Positioned(
      bottom: buttonBottom,
      left: (size.width - buttonWidth) / 2,
      width: buttonWidth,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (_pulseController.value * 0.02),
            child: GestureDetector(
              onTap: () {
                print('🎮 Botón INICIAR presionado');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const IntroScreen(),
                  ),
                );
              },
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(5, 5),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'INICIAR',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 4,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeviceInfo(Size size) {
    return Positioned(
      top: 30,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.7),
          border: Border.all(color: Colors.green, width: 2),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Builder(
          builder: (context) {
            try {
              final deviceInfo = DeviceDetector.detectWithContext(context);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'DISPOSITIVO',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Tipo: ${deviceInfo.deviceType}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                  Text(
                    '${deviceInfo.screenWidth.toInt()}x${deviceInfo.screenHeight.toInt()}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                  Text(
                    'Touch: ${deviceInfo.touchSupport ? "Sí" : "No"}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                  Text(
                    'Móvil: ${deviceInfo.isMobile ? "Sí" : "No"}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              );
            } catch (e) {
              return Text(
                'Error: $e',
                style: const TextStyle(color: Colors.red, fontSize: 10),
              );
            }
          },
        ),
      ),
    );
  }
}

// Pintor para las estrellas
class StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    final random = math.Random(42);
    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 2 + 1;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Pintor para la pared de ladrillos
class WallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wallPaint = Paint()..color = const Color(0xFF3a3a3a);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), wallPaint);

    const brickWidth = 40.0;
    const brickHeight = 20.0;
    final brickColor1 = Paint()..color = const Color(0xFF4a4a4a);
    final brickColor2 = Paint()..color = const Color(0xFF2a2a2a);

    for (double y = 0; y < size.height; y += brickHeight) {
      final offset = (y / brickHeight).floor() % 2 == 0 ? 0.0 : brickWidth / 2;
      for (double x = offset; x < size.width; x += brickWidth) {
        final color = ((x / brickWidth).floor() + (y / brickHeight).floor()) % 2 == 0
            ? brickColor1
            : brickColor2;
        canvas.drawRect(
          Rect.fromLTWH(x, y, brickWidth - 2, brickHeight - 2),
          color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Pintor para las líneas de la calle
class StreetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    const lineSpacing = 60.0;
    for (double y = 20; y < size.height; y += lineSpacing) {
      canvas.drawRect(
        Rect.fromLTWH(
          size.width * 0.35,
          y,
          size.width * 0.3,
          3,
        ),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
