import 'package:flutter/material.dart';
import '../theme/chicano_theme.dart';

// Widget para renderizar el título del juego en estilo Old English sobre el mural
class ChicanoTitleText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color? color;
  final bool withGlow;

  const ChicanoTitleText({
    super.key,
    required this.text,
    this.fontSize = 48,
    this.color,
    this.withGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? ChicanoColors.surBlue;

    return Stack(
      children: [
        // Sombra
        if (withGlow)
          Text(
            text,
            style: TextStyle(
              fontFamily: 'OldEnglish',
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: ChicanoColors.pureBlack,
              letterSpacing: 3,
              shadows: [
                Shadow(
                  color: ChicanoColors.pureBlack,
                  offset: const Offset(3, 3),
                  blurRadius: 8,
                ),
                Shadow(
                  color: ChicanoColors.pureBlack,
                  offset: const Offset(-3, -3),
                  blurRadius: 8,
                ),
                Shadow(
                  color: ChicanoColors.pureBlack,
                  offset: const Offset(3, -3),
                  blurRadius: 8,
                ),
                Shadow(
                  color: ChicanoColors.pureBlack,
                  offset: const Offset(-3, 3),
                  blurRadius: 8,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        // Texto principal con contorno
        Text(
          text,
          style: TextStyle(
            fontFamily: 'OldEnglish',
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: textColor,
            letterSpacing: 3,
            shadows: [
              // Contorno blanco
              Shadow(
                color: ChicanoColors.pureWhite,
                offset: const Offset(-2, -2),
                blurRadius: 0,
              ),
              Shadow(
                color: ChicanoColors.pureWhite,
                offset: const Offset(2, -2),
                blurRadius: 0,
              ),
              Shadow(
                color: ChicanoColors.pureWhite,
                offset: const Offset(-2, 2),
                blurRadius: 0,
              ),
              Shadow(
                color: ChicanoColors.pureWhite,
                offset: const Offset(2, 2),
                blurRadius: 0,
              ),
              // Brillo sutil
              if (withGlow)
                Shadow(
                  color: textColor.withValues(alpha: 0.5),
                  offset: const Offset(0, 0),
                  blurRadius: 12,
                ),
              // Brillo dorado adicional
              if (withGlow)
                Shadow(
                  color: ChicanoColors.gold.withValues(alpha: 0.3),
                  offset: const Offset(0, 0),
                  blurRadius: 20,
                ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

