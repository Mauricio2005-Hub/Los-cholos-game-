import 'package:flutter/material.dart';
import '../theme/chicano_theme.dart';

// Iconos estilo Chicano personalizados

// Icono de máscara de payaso (perfil)
class ClownMaskIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const ClownMaskIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: ClownMaskPainter(color: color ?? ChicanoColors.pureWhite),
    );
  }
}

class ClownMaskPainter extends CustomPainter {
  final Color color;

  ClownMaskPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    // Cara (círculo)
    canvas.drawCircle(center, radius, paint);

    // Ojos
    final eyeOffset = radius * 0.4;
    canvas.drawCircle(
      Offset(center.dx - eyeOffset, center.dy - eyeOffset * 0.3),
      radius * 0.15,
      strokePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + eyeOffset, center.dy - eyeOffset * 0.3),
      radius * 0.15,
      strokePaint,
    );

    // Sonrisa (línea curva)
    final path = Path();
    path.moveTo(center.dx - eyeOffset, center.dy + eyeOffset * 0.5);
    path.quadraticBezierTo(
      center.dx,
      center.dy + eyeOffset,
      center.dx + eyeOffset,
      center.dy + eyeOffset * 0.5,
    );
    canvas.drawPath(path, strokePaint);

    // Lágrimas (doble simbolismo: ríe ahora, llora después)
    canvas.drawCircle(
      Offset(center.dx - eyeOffset * 0.8, center.dy + eyeOffset * 0.2),
      radius * 0.1,
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + eyeOffset * 0.8, center.dy + eyeOffset * 0.2),
      radius * 0.1,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Icono de calavera de azúcar estilizada
class SugarSkullIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const SugarSkullIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: SugarSkullPainter(color: color ?? ChicanoColors.pureWhite),
    );
  }
}

class SugarSkullPainter extends CustomPainter {
  final Color color;

  SugarSkullPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeWidth = 1.5;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;

    // Cabeza (círculo)
    canvas.drawCircle(center, radius, strokePaint);

    // Cuencas de ojos
    final eyeOffset = radius * 0.35;
    canvas.drawCircle(
      Offset(center.dx - eyeOffset, center.dy - eyeOffset * 0.2),
      radius * 0.2,
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + eyeOffset, center.dy - eyeOffset * 0.2),
      radius * 0.2,
      paint,
    );

    // Nariz (triángulo)
    final nosePath = Path();
    nosePath.moveTo(center.dx, center.dy - eyeOffset * 0.3);
    nosePath.lineTo(center.dx - radius * 0.15, center.dy + radius * 0.1);
    nosePath.lineTo(center.dx + radius * 0.15, center.dy + radius * 0.1);
    nosePath.close();
    canvas.drawPath(nosePath, paint);

    // Boca (dientes)
    final mouthWidth = radius * 0.6;
    final mouthHeight = radius * 0.3;
    final mouthRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.3),
        width: mouthWidth,
        height: mouthHeight,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(mouthRect, strokePaint);

    // Líneas decorativas (flores)
    final decorationPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Líneas alrededor de los ojos
    for (int i = 0; i < 3; i++) {
      final angle = (i - 1) * 0.3;
      final startX = center.dx - eyeOffset + (radius * 0.3) * angle;
      final startY = center.dy - eyeOffset * 0.2 - radius * 0.1;
      final endX = startX;
      final endY = startY - radius * 0.2;
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), decorationPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Icono de llave inglesa (configuración)
class WrenchIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const WrenchIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.build,
      size: size,
      color: color ?? ChicanoColors.pureWhite,
    );
  }
}

// Icono de puerta de valla metálica (salir)
class GateIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const GateIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: GatePainter(color: color ?? ChicanoColors.pureWhite),
    );
  }
}

class GatePainter extends CustomPainter {
  final Color color;

  GatePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final width = size.width * 0.6;
    final height = size.height * 0.8;

    // Marco de la puerta
    final gateRect = Rect.fromCenter(
      center: center,
      width: width,
      height: height,
    );
    canvas.drawRect(gateRect, paint);

    // Barrotes verticales
    final barWidth = width / 4;
    for (int i = 1; i < 4; i++) {
      final x = center.dx - width / 2 + barWidth * i;
      canvas.drawLine(
        Offset(x, center.dy - height / 2),
        Offset(x, center.dy + height / 2),
        paint,
      );
    }

    // Barrotes horizontales
    final barHeight = height / 3;
    for (int i = 1; i < 3; i++) {
      final y = center.dy - height / 2 + barHeight * i;
      canvas.drawLine(
        Offset(center.dx - width / 2, y),
        Offset(center.dx + width / 2, y),
        paint,
      );
    }

    // Cerradura (círculo en el centro)
    canvas.drawCircle(
      Offset(center.dx, center.dy),
      size.width * 0.08,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Icono de estrella (premium)
class StarIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const StarIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.star,
      size: size,
      color: color ?? ChicanoColors.gold,
    );
  }
}

