import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/chicano_theme.dart';

// Widget para mostrar el personaje con estilo Chicano
class ChicanoCharacterDisplay extends StatelessWidget {
  final String characterName;
  final String? equippedWeapon;
  final String? equippedClothes;
  final double size;
  final bool showName;

  const ChicanoCharacterDisplay({
    super.key,
    this.characterName = 'DON MATÓN',
    this.equippedWeapon,
    this.equippedClothes,
    this.size = 150,
    this.showName = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Personaje
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ChicanoColors.surBlue.withValues(alpha: 0.3),
            border: Border.all(
              color: ChicanoColors.surBlue,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: ChicanoColors.surBlue.withValues(alpha: 0.5),
                blurRadius: 20,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: ChicanoColors.pureBlack.withValues(alpha: 0.7),
                offset: const Offset(4, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Fondo con textura
              CustomPaint(
                painter: CharacterBackgroundPainter(),
                size: Size(size, size),
              ),
              // Iniciales del personaje
              Center(
                child: Text(
                  _getInitials(characterName),
                  style: TextStyle(
                    fontFamily: 'OldEnglish',
                    fontSize: size * 0.4,
                    fontWeight: FontWeight.bold,
                    color: ChicanoColors.gold,
                    shadows: [
                      Shadow(
                        color: ChicanoColors.pureBlack,
                        offset: const Offset(2, 2),
                        blurRadius: 4,
                      ),
                      Shadow(
                        color: ChicanoColors.surBlue,
                        offset: const Offset(0, 0),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              // Indicador de arma equipada
              if (equippedWeapon != null)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ChicanoColors.darkRed.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ChicanoColors.pureWhite,
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: ChicanoColors.pureWhite,
                      size: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Nombre del personaje
        if (showName) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: ChicanoColors.uiPanel,
              border: Border.all(
                color: ChicanoColors.surBlue,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: ChicanoColors.pureBlack.withValues(alpha: 0.5),
                  offset: const Offset(3, 3),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Text(
              characterName,
              style: ChicanoTextStyles.impactBody.copyWith(
                fontSize: 20,
                color: ChicanoColors.gold,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}';
    }
    return name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase();
  }
}

// Pintor para el fondo del personaje con textura
class CharacterBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dibujar patrón decorativo
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Líneas decorativas
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final startX = center.dx + (radius * 0.7) * math.cos(angle);
      final startY = center.dy + (radius * 0.7) * math.sin(angle);
      final endX = center.dx + (radius * 0.9) * math.cos(angle);
      final endY = center.dy + (radius * 0.9) * math.sin(angle);

      final linePaint = Paint()
        ..color = ChicanoColors.gold.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

