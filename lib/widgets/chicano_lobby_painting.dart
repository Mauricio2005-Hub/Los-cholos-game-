import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/chicano_theme.dart';

// Widget principal que renderiza la escena completa del lobby estilo Chicano
class ChicanoLobbyPainting extends StatelessWidget {
  final Widget? overlay; // Widget para superponer UI interactiva
  final String gameTitle;
  final bool showMural;

  const ChicanoLobbyPainting({
    super.key,
    this.overlay,
    this.gameTitle = 'LOS CHOLOS',
    this.showMural = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Escena completa del lobby
        CustomPaint(
          painter: ChicanoLobbyPainter(
            gameTitle: gameTitle,
            showMural: showMural,
          ),
          size: Size.infinite,
        ),
        // Overlay para UI interactiva
        if (overlay != null)
          Positioned.fill(
            child: overlay!,
          ),
      ],
    );
  }
}

// Pintor principal que renderiza toda la escena
class ChicanoLobbyPainter extends CustomPainter {
  final String gameTitle;
  final bool showMural;

  ChicanoLobbyPainter({
    required this.gameTitle,
    this.showMural = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Dibujar cielo con atardecer/anochecer
    _drawSunsetSky(canvas, size);

    // 2. Dibujar edificios urbanos a los lados
    _drawUrbanBuildings(canvas, size);

    // 3. Dibujar suelo (asfalto y acera)
    _drawStreet(canvas, size);

    // 4. Dibujar pared principal con mural
    if (showMural) {
      _drawMuralWall(canvas, size);
    }

    // 5. Dibujar objetos urbanos (bote de basura, poste de luz, etc.)
    _drawUrbanObjects(canvas, size);

    // 6. Dibujar lowrider en el fondo
    _drawLowrider(canvas, size);

    // 7. Dibujar grafitis en las paredes
    _drawGraffiti(canvas, size);

    // 8. Aplicar iluminación y sombras
    _applyLighting(canvas, size);
  }

  // Dibujar cielo con atardecer/anochecer
  void _drawSunsetSky(Canvas canvas, Size size) {
    final skyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFFFF6B35), // Naranja cálido
        const Color(0xFFFF8C42), // Naranja medio
        const Color(0xFFD63384), // Rosa/púrpura
        const Color(0xFF6C3483), // Púrpura oscuro
        const Color(0xFF2C1810), // Marrón muy oscuro
      ],
      stops: const [0.0, 0.2, 0.4, 0.6, 1.0],
    );

    final skyPaint = Paint()
      ..shader = skyGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.6),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.6),
      skyPaint,
    );

    // Dibujar nubes
    _drawClouds(canvas, size);
  }

  // Dibujar nubes
  void _drawClouds(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final random = math.Random(42);
    for (int i = 0; i < 5; i++) {
      final x = random.nextDouble() * size.width;
      final y = size.height * (0.1 + random.nextDouble() * 0.3);
      final radius = 30 + random.nextDouble() * 40;

      // Nube con múltiples círculos
      for (int j = 0; j < 3; j++) {
        canvas.drawCircle(
          Offset(x + j * 20, y),
          radius * (1 - j * 0.2),
          cloudPaint,
        );
      }
    }
  }

  // Dibujar edificios urbanos
  void _drawUrbanBuildings(Canvas canvas, Size size) {
    final buildingPaint = Paint()
      ..color = ChicanoColors.offBlack
      ..style = PaintingStyle.fill;

    final windowPaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Edificio izquierdo
    final leftBuilding = Path()
      ..moveTo(size.width * 0.1, size.height * 0.6)
      ..lineTo(size.width * 0.1, size.height * 0.2)
      ..lineTo(size.width * 0.25, size.height * 0.15)
      ..lineTo(size.width * 0.25, size.height * 0.6)
      ..close();

    canvas.drawPath(leftBuilding, buildingPaint);

    // Ventanas del edificio izquierdo
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 4; j++) {
        final windowRect = Rect.fromLTWH(
          size.width * 0.12 + i * 35,
          size.height * 0.25 + j * 50,
          25,
          35,
        );
        canvas.drawRect(windowRect, windowPaint);
      }
    }

    // Escalera de incendios
    final fireEscapePaint = Paint()
      ..color = ChicanoColors.concreteGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(size.width * 0.25, size.height * 0.3),
      Offset(size.width * 0.25, size.height * 0.6),
      fireEscapePaint,
    );

    // Edificio derecho
    final rightBuilding = Path()
      ..moveTo(size.width * 0.75, size.height * 0.6)
      ..lineTo(size.width * 0.75, size.height * 0.18)
      ..lineTo(size.width * 0.9, size.height * 0.2)
      ..lineTo(size.width * 0.9, size.height * 0.6)
      ..close();

    canvas.drawPath(rightBuilding, buildingPaint);

    // Ventanas del edificio derecho
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 4; j++) {
        final windowRect = Rect.fromLTWH(
          size.width * 0.77 + i * 35,
          size.height * 0.25 + j * 50,
          25,
          35,
        );
        canvas.drawRect(windowRect, windowPaint);
      }
    }
  }

  // Dibujar calle (asfalto y acera)
  void _drawStreet(Canvas canvas, Size size) {
    // Asfalto
    final asphaltPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.6, size.width, size.height * 0.4),
      asphaltPaint,
    );

    // Textura de asfalto (grietas)
    final crackPaint = Paint()
      ..color = ChicanoColors.darkConcrete.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final random = math.Random(123);
    for (int i = 0; i < 10; i++) {
      final startX = random.nextDouble() * size.width;
      final startY = size.height * 0.65 + random.nextDouble() * (size.height * 0.3);
      final endX = startX + (random.nextDouble() - 0.5) * 50;
      final endY = startY + random.nextDouble() * 20;

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), crackPaint);
    }

    // Acera
    final sidewalkPaint = Paint()
      ..color = ChicanoColors.concreteGrey
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.95, size.width, size.height * 0.05),
      sidewalkPaint,
    );

    // Líneas de la calle
    final linePaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 3; i++) {
      final y = size.height * 0.7 + i * 60;
      canvas.drawRect(
        Rect.fromLTWH(size.width * 0.35, y, size.width * 0.3, 3),
        linePaint,
      );
    }
  }

  // Dibujar pared principal con mural
  void _drawMuralWall(Canvas canvas, Size size) {
    final wallX = size.width * 0.3;
    final wallY = size.height * 0.25;
    final wallWidth = size.width * 0.4;
    final wallHeight = size.height * 0.5;

    // Fondo de la pared (concreto agrietado)
    _drawCrackedConcrete(canvas, wallX, wallY, wallWidth, wallHeight);

    // Dibujar mural
    _drawMural(canvas, wallX, wallY, wallWidth, wallHeight);
  }

  // Dibujar concreto agrietado
  void _drawCrackedConcrete(Canvas canvas, double x, double y, double width, double height) {
    final concretePaint = Paint()
      ..color = ChicanoColors.concreteGrey
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(x, y, width, height), concretePaint);

    // Grietas
    final crackPaint = Paint()
      ..color = ChicanoColors.darkConcrete
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(x + width * 0.2, y + height * 0.1);
    path.lineTo(x + width * 0.5, y + height * 0.3);
    path.lineTo(x + width * 0.8, y + height * 0.15);
    path.lineTo(x + width * 0.7, y + height * 0.6);
    path.lineTo(x + width * 0.3, y + height * 0.8);

    canvas.drawPath(path, crackPaint);

    // Textura de concreto (puntos)
    final texturePaint = Paint()
      ..color = ChicanoColors.darkConcrete.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final random = math.Random(456);
    for (int i = 0; i < 50; i++) {
      final pointX = x + random.nextDouble() * width;
      final pointY = y + random.nextDouble() * height;
      canvas.drawCircle(Offset(pointX, pointY), 1, texturePaint);
    }
  }

  // Dibujar mural estilo Chicano
  void _drawMural(Canvas canvas, double x, double y, double width, double height) {
    final centerX = x + width / 2;
    final centerY = y + height / 2;

    // Virgen de Guadalupe (centro)
    _drawVirginMary(canvas, centerX, centerY - height * 0.1, width * 0.25);

    // Águilas a los lados
    _drawEagle(canvas, centerX - width * 0.25, centerY, width * 0.15);
    _drawEagle(canvas, centerX + width * 0.25, centerY, width * 0.15);

    // Rosas con cadenas
    _drawRosesWithChains(canvas, x, y, width, height);

    // Calavera de azúcar (izquierda)
    _drawSugarSkull(canvas, centerX - width * 0.3, centerY + height * 0.25, width * 0.12);

    // Dados (derecha)
    _drawDice(canvas, centerX + width * 0.3, centerY + height * 0.25, width * 0.1);

    // Título del juego (Old English style)
    _drawGameTitle(canvas, centerX, y + height * 0.1, width * 0.8);
  }

  // Dibujar Virgen de Guadalupe
  void _drawVirginMary(Canvas canvas, double x, double y, double size) {
    // Halo dorado
    final haloPaint = Paint()
      ..color = ChicanoColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(Offset(x, y - size * 0.3), size * 0.4, haloPaint);

    // Rayos de luz
    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      final startX = x + (size * 0.35) * math.cos(angle);
      final startY = (y - size * 0.3) + (size * 0.35) * math.sin(angle);
      final endX = x + (size * 0.45) * math.cos(angle);
      final endY = (y - size * 0.3) + (size * 0.45) * math.sin(angle);

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), haloPaint);
    }

    // Manto azul
    final mantlePaint = Paint()
      ..color = ChicanoColors.royalBlue
      ..style = PaintingStyle.fill;

    final mantlePath = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x - size * 0.2, y + size * 0.1, x - size * 0.15, y + size * 0.3)
      ..quadraticBezierTo(x, y + size * 0.4, x + size * 0.15, y + size * 0.3)
      ..quadraticBezierTo(x + size * 0.2, y + size * 0.1, x, y)
      ..close();

    canvas.drawPath(mantlePath, mantlePaint);

    // Rostro (simplificado)
    final facePaint = Paint()
      ..color = const Color(0xFFFFDBAC)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(x, y + size * 0.05), size * 0.15, facePaint);

    // Manos en oración
    final handPaint = Paint()
      ..color = const Color(0xFFFFDBAC)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y + size * 0.25),
        width: size * 0.2,
        height: size * 0.15,
      ),
      handPaint,
    );
  }

  // Dibujar águila
  void _drawEagle(Canvas canvas, double x, double y, double size) {
    final eaglePaint = Paint()
      ..color = ChicanoColors.muralBrown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Cuerpo
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y),
        width: size * 0.4,
        height: size * 0.6,
      ),
      eaglePaint,
    );

    // Alas extendidas
    final wingPath = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x - size * 0.4, y - size * 0.3, x - size * 0.6, y - size * 0.5)
      ..quadraticBezierTo(x - size * 0.5, y - size * 0.4, x - size * 0.3, y - size * 0.2)
      ..close();

    canvas.drawPath(wingPath, eaglePaint);

    final wingPath2 = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + size * 0.4, y - size * 0.3, x + size * 0.6, y - size * 0.5)
      ..quadraticBezierTo(x + size * 0.5, y - size * 0.4, x + size * 0.3, y - size * 0.2)
      ..close();

    canvas.drawPath(wingPath2, eaglePaint);

    // Cabeza
    canvas.drawCircle(Offset(x, y - size * 0.2), size * 0.1, eaglePaint);
  }

  // Dibujar rosas con cadenas
  void _drawRosesWithChains(Canvas canvas, double x, double y, double width, double height) {
    final rosePaint = Paint()
      ..color = ChicanoColors.darkRed
      ..style = PaintingStyle.fill;

    final chainPaint = Paint()
      ..color = ChicanoColors.offBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Cadenas
    for (int i = 0; i < 8; i++) {
      final chainY = y + height * (0.2 + i * 0.1);
      for (double chainX = x + width * 0.1; chainX < x + width * 0.9; chainX += 20) {
        canvas.drawCircle(Offset(chainX, chainY), 5, chainPaint);
        if (chainX < x + width * 0.9 - 20) {
          canvas.drawLine(
            Offset(chainX + 5, chainY),
            Offset(chainX + 15, chainY),
            chainPaint,
          );
        }
      }
    }

    // Rosas
    final random = math.Random(789);
    for (int i = 0; i < 12; i++) {
      final roseX = x + width * (0.15 + random.nextDouble() * 0.7);
      final roseY = y + height * (0.25 + random.nextDouble() * 0.5);
      final roseSize = 15 + random.nextDouble() * 10;

      // Pétalos
      for (int j = 0; j < 5; j++) {
        final angle = (j * math.pi * 2) / 5;
        final petalX = roseX + (roseSize * 0.3) * math.cos(angle);
        final petalY = roseY + (roseSize * 0.3) * math.sin(angle);
        canvas.drawCircle(Offset(petalX, petalY), roseSize * 0.2, rosePaint);
      }

      // Centro
      canvas.drawCircle(Offset(roseX, roseY), roseSize * 0.15, Paint()..color = ChicanoColors.muralCrimson);

      // Tallo y hojas
      final stemPaint = Paint()
        ..color = ChicanoColors.darkGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawLine(
        Offset(roseX, roseY + roseSize * 0.2),
        Offset(roseX, roseY + roseSize * 0.6),
        stemPaint,
      );
    }
  }

  // Dibujar calavera de azúcar
  void _drawSugarSkull(Canvas canvas, double x, double y, double size) {
    final skullPaint = Paint()
      ..color = ChicanoColors.pureWhite
      ..style = PaintingStyle.fill;

    final decorationPaint = Paint()
      ..color = ChicanoColors.muralOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Cabeza
    canvas.drawCircle(Offset(x, y), size * 0.5, skullPaint);

    // Cuencas de ojos
    canvas.drawCircle(Offset(x - size * 0.2, y - size * 0.1), size * 0.15, decorationPaint);
    canvas.drawCircle(Offset(x + size * 0.2, y - size * 0.1), size * 0.15, decorationPaint);

    // Nariz
    final nosePath = Path()
      ..moveTo(x, y)
      ..lineTo(x - size * 0.1, y + size * 0.1)
      ..lineTo(x + size * 0.1, y + size * 0.1)
      ..close();

    canvas.drawPath(nosePath, decorationPaint);

    // Boca (dientes)
    final mouthRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(x, y + size * 0.2),
        width: size * 0.4,
        height: size * 0.2,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(mouthRect, decorationPaint);

    // Decoraciones florales
    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi * 2) / 4;
      final decorX = x + (size * 0.35) * math.cos(angle);
      final decorY = y + (size * 0.35) * math.sin(angle);
      _drawFlowerDecoration(canvas, decorX, decorY, size * 0.1, decorationPaint);
    }
  }

  // Decoración floral
  void _drawFlowerDecoration(Canvas canvas, double x, double y, double size, Paint paint) {
    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi * 2) / 4;
      final petalX = x + size * math.cos(angle);
      final petalY = y + size * math.sin(angle);
      canvas.drawCircle(Offset(petalX, petalY), size * 0.3, paint);
    }
  }

  // Dibujar dados
  void _drawDice(Canvas canvas, double x, double y, double size) {
    final dicePaint = Paint()
      ..color = ChicanoColors.pureWhite
      ..style = PaintingStyle.fill;

    final dotPaint = Paint()
      ..color = ChicanoColors.pureBlack
      ..style = PaintingStyle.fill;

    // Dado 1 (mostrando 6)
    final dice1Rect = Rect.fromCenter(center: Offset(x - size * 0.3, y), width: size, height: size);
    canvas.drawRRect(RRect.fromRectAndRadius(dice1Rect, const Radius.circular(4)), dicePaint);
    canvas.drawRect(dice1Rect, Paint()..color = ChicanoColors.offBlack..style = PaintingStyle.stroke..strokeWidth = 2);

    // Puntos del dado 1
    final dotSize = size * 0.15;
    final dotOffset = size * 0.25;
    canvas.drawCircle(Offset(x - size * 0.3 - dotOffset, y - dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x - size * 0.3, y - dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x - size * 0.3 + dotOffset, y - dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x - size * 0.3 - dotOffset, y + dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x - size * 0.3, y + dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x - size * 0.3 + dotOffset, y + dotOffset), dotSize, dotPaint);

    // Dado 2 (mostrando 5)
    final dice2Rect = Rect.fromCenter(center: Offset(x + size * 0.3, y), width: size, height: size);
    canvas.drawRRect(RRect.fromRectAndRadius(dice2Rect, const Radius.circular(4)), dicePaint);
    canvas.drawRect(dice2Rect, Paint()..color = ChicanoColors.offBlack..style = PaintingStyle.stroke..strokeWidth = 2);

    // Puntos del dado 2
    canvas.drawCircle(Offset(x + size * 0.3 - dotOffset, y - dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x + size * 0.3 + dotOffset, y - dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x + size * 0.3, y), dotSize, dotPaint);
    canvas.drawCircle(Offset(x + size * 0.3 - dotOffset, y + dotOffset), dotSize, dotPaint);
    canvas.drawCircle(Offset(x + size * 0.3 + dotOffset, y + dotOffset), dotSize, dotPaint);
  }

  // Dibujar título del juego (Old English style)
  void _drawGameTitle(Canvas canvas, double x, double y, double width) {
    // Fondo con sombra
    final shadowPaint = Paint()
      ..color = ChicanoColors.pureBlack.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final titleRect = Rect.fromCenter(center: Offset(x, y + 3), width: width, height: 60);
    canvas.drawRRect(RRect.fromRectAndRadius(titleRect, const Radius.circular(4)), shadowPaint);

    // Contorno del texto (simulado con rectángulos)
    final outlinePaint = Paint()
      ..color = ChicanoColors.surBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final textRect = Rect.fromCenter(center: Offset(x, y), width: width, height: 60);
    canvas.drawRRect(RRect.fromRectAndRadius(textRect, const Radius.circular(4)), outlinePaint);

    // Nota: El texto real se renderizará con un widget Text encima
    // Esto es solo el fondo decorativo
  }

  // Dibujar lowrider
  void _drawLowrider(Canvas canvas, Size size) {
    final lowriderX = size.width * 0.5;
    final lowriderY = size.height * 0.15;

    final carPaint = Paint()
      ..color = ChicanoColors.offBlack
      ..style = PaintingStyle.fill;

    // Cuerpo del auto (silueta simplificada)
    final carPath = Path()
      ..moveTo(lowriderX - 40, lowriderY)
      ..lineTo(lowriderX - 60, lowriderY + 15)
      ..lineTo(lowriderX - 50, lowriderY + 25)
      ..lineTo(lowriderX + 50, lowriderY + 25)
      ..lineTo(lowriderX + 60, lowriderY + 15)
      ..lineTo(lowriderX + 40, lowriderY)
      ..close();

    canvas.drawPath(carPath, carPaint);

    // Ruedas cromadas
    final chromePaint = Paint()
      ..color = ChicanoColors.lightConcrete
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(lowriderX - 30, lowriderY + 25), 12, chromePaint);
    canvas.drawCircle(Offset(lowriderX + 30, lowriderY + 25), 12, chromePaint);

    // Detalles cromados
    final chromeDetailPaint = Paint()
      ..color = ChicanoColors.pureWhite.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(lowriderX - 40, lowriderY + 5),
      Offset(lowriderX + 40, lowriderY + 5),
      chromeDetailPaint,
    );
  }

  // Dibujar objetos urbanos
  void _drawUrbanObjects(Canvas canvas, Size size) {
    // Bote de basura
    final trashPaint = Paint()
      ..color = ChicanoColors.darkConcrete
      ..style = PaintingStyle.fill;

    final trashX = size.width * 0.15;
    final trashY = size.height * 0.85;

    canvas.drawRect(
      Rect.fromCenter(center: Offset(trashX, trashY), width: 30, height: 40),
      trashPaint,
    );

    // Tapa
    canvas.drawOval(
      Rect.fromCenter(center: Offset(trashX, trashY - 20), width: 35, height: 8),
      trashPaint,
    );

    // Poste de luz
    final polePaint = Paint()
      ..color = ChicanoColors.concreteGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final poleX = size.width * 0.85;
    final poleY = size.height * 0.7;

    canvas.drawLine(
      Offset(poleX, poleY),
      Offset(poleX, size.height * 0.95),
      polePaint,
    );

    // Lámpara
    final lampPaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(poleX, poleY), 15, lampPaint);

    // Cables
    final cablePaint = Paint()
      ..color = ChicanoColors.offBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(poleX, poleY),
      Offset(size.width * 0.9, size.height * 0.25),
      cablePaint,
    );
  }

  // Dibujar grafitis
  void _drawGraffiti(Canvas canvas, Size size) {
    // Tag "JANS" (izquierda)
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'JANS',
        style: TextStyle(
          color: Color(0xFFFF6B35),
          fontSize: 24,
          fontWeight: FontWeight.bold,
          fontFamily: 'Impact',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width * 0.12, size.height * 0.55));

    // Tag "HAMACA" (derecha)
    final textPainter2 = TextPainter(
      text: const TextSpan(
        text: 'HAMACA',
        style: TextStyle(
          color: Color(0xFFFF6B35),
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'Impact',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter2.layout();
    textPainter2.paint(canvas, Offset(size.width * 0.78, size.height * 0.58));

    // Líneas de aerosol
    final aerosolPaint = Paint()
      ..color = ChicanoColors.muralYellow.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.5),
      Offset(size.width * 0.2, size.height * 0.52),
      aerosolPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.8, size.height * 0.48),
      Offset(size.width * 0.88, size.height * 0.5),
      aerosolPaint,
    );
  }

  // Aplicar iluminación y sombras
  void _applyLighting(Canvas canvas, Size size) {
    // Gradiente de iluminación (más cálido en el centro)
    final lightingGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.5,
      colors: [
        Colors.transparent,
        Colors.orange.withValues(alpha: 0.1),
        Colors.transparent,
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final lightingPaint = Paint()
      ..shader = lightingGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      lightingPaint,
    );

    // Sombras de los edificios
    final shadowPaint = Paint()
      ..color = ChicanoColors.pureBlack.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final shadowPath = Path()
      ..moveTo(size.width * 0.25, size.height * 0.6)
      ..lineTo(size.width * 0.3, size.height * 0.65)
      ..lineTo(size.width * 0.7, size.height * 0.65)
      ..lineTo(size.width * 0.75, size.height * 0.6)
      ..close();

    canvas.drawPath(shadowPath, shadowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

