import 'package:flutter/material.dart';
import '../theme/chicano_theme.dart';
import 'dart:math' as math;

// Widget para fondo estilo Chicano con texturas
class ChicanoBackground extends StatelessWidget {
  final Widget child;
  final bool showBrickTexture;
  final bool showConcreteTexture;
  final bool showFilmGrain;

  const ChicanoBackground({
    super.key,
    required this.child,
    this.showBrickTexture = true,
    this.showConcreteTexture = true,
    this.showFilmGrain = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradiente base
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ChicanoColors.offBlack,
                ChicanoColors.uiBackground,
                ChicanoColors.offBlack,
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
        // Textura de ladrillo (si está habilitada)
        if (showBrickTexture)
          CustomPaint(
            painter: BrickWallPainter(),
            size: Size.infinite,
          ),
        // Textura de concreto (si está habilitada)
        if (showConcreteTexture)
          CustomPaint(
            painter: ConcreteWallPainter(),
            size: Size.infinite,
          ),
        // Elementos decorativos estilo mural
        CustomPaint(
          painter: MuralElementsPainter(),
          size: Size.infinite,
        ),
        // Contenido
        child,
        // Efecto de grano de película (si está habilitado)
        if (showFilmGrain)
          CustomPaint(
            painter: FilmGrainPainter(opacity: 0.15),
            size: Size.infinite,
          ),
      ],
    );
  }
}

// Pintor para textura de pared de ladrillo
class BrickWallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final brickWidth = 60.0;
    final brickHeight = 30.0;
    final mortarWidth = 2.0;

    final paint = Paint()
      ..color = ChicanoColors.darkConcrete
      ..style = PaintingStyle.stroke
      ..strokeWidth = mortarWidth;

    final fillPaint = Paint()
      ..color = ChicanoColors.concreteGrey.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Dibujar ladrillos
    for (double y = 0; y < size.height; y += brickHeight) {
      final offset = (y / brickHeight).floor() % 2 == 0 ? 0.0 : brickWidth / 2;
      for (double x = offset; x < size.width; x += brickWidth) {
        final rect = Rect.fromLTWH(
          x,
          y,
          brickWidth - mortarWidth,
          brickHeight - mortarWidth,
        );
        canvas.drawRect(rect, fillPaint);
        canvas.drawRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Pintor para textura de concreto
class ConcreteWallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint()
      ..color = ChicanoColors.concreteGrey.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    // Patrón de concreto con puntos aleatorios
    for (int i = 0; i < (size.width * size.height * 0.0001).toInt(); i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 3 + 1;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Pintor para elementos decorativos estilo mural
class MuralElementsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ChicanoColors.surBlue.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Líneas decorativas estilo graffiti
    final path = Path();
    
    // Línea curva superior
    path.moveTo(size.width * 0.1, size.height * 0.1);
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.05,
      size.width * 0.5,
      size.height * 0.1,
    );
    path.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.05,
      size.width * 0.9,
      size.height * 0.1,
    );
    canvas.drawPath(path, paint);

    // Línea curva inferior
    final path2 = Path();
    path2.moveTo(size.width * 0.1, size.height * 0.9);
    path2.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.95,
      size.width * 0.5,
      size.height * 0.9,
    );
    path2.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.95,
      size.width * 0.9,
      size.height * 0.9,
    );
    canvas.drawPath(path2, paint);

    // Símbolos decorativos
    final symbolPaint = Paint()
      ..color = ChicanoColors.gold.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Estrella decorativa
    _drawStar(canvas, Offset(size.width * 0.15, size.height * 0.2), 20, symbolPaint);
    _drawStar(canvas, Offset(size.width * 0.85, size.height * 0.8), 20, symbolPaint);
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 4 * math.pi / 5) - (math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Pintor para efecto de grano de película
class FilmGrainPainter extends CustomPainter {
  final double opacity;

  FilmGrainPainter({this.opacity = 0.15});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint()
      ..color = ChicanoColors.pureWhite.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    // Generar puntos aleatorios para simular grano
    for (int i = 0; i < (size.width * size.height * 0.01).toInt(); i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 0.8 + 0.2;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

