import 'package:flutter/material.dart';

// Paleta de Colores Chicano
class ChicanoColors {
  // Colores Base (El Entorno)
  static const Color concreteGrey = Color(0xFF7D7D7D); // Gris concreto
  static const Color darkConcrete = Color(0xFF5A5A5A);
  static const Color lightConcrete = Color(0xFF9E9E9E);
  
  // Azul Rey / Azul Marino (Color clave "Sur")
  static const Color royalBlue = Color(0xFF003366); // Azul rey oscuro
  static const Color surBlue = Color(0xFF004080); // Azul "Sur"
  static const Color brightBlue = Color(0xFF0066CC);
  
  // Negro y Blanco (Alto contraste)
  static const Color pureBlack = Color(0xFF000000);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offBlack = Color(0xFF1A1A1A);
  static const Color offWhite = Color(0xFFF5F5F5);
  
  // Colores de Acento
  static const Color darkRed = Color(0xFF8B0000); // Rojo oscuro (rosas del mural)
  static const Color bloodRed = Color(0xFFCC0000);
  static const Color gold = Color(0xFFD4AF37); // Dorado (halos religiosos)
  static const Color darkGold = Color(0xFFB8941A);
  static const Color darkGreen = Color(0xFF2D5016); // Verde botella
  static const Color bottleGreen = Color(0xFF3D6B1F);
  
  // Colores del Mural
  static const Color muralOrange = Color(0xFFFF6B35);
  static const Color muralYellow = Color(0xFFFFD23F);
  static const Color muralBrown = Color(0xFF8B4513);
  static const Color muralCrimson = Color(0xFFDC143C);
  
  // Colores de UI
  static const Color uiBackground = Color(0xFF2A2A2A);
  static const Color uiPanel = Color(0xFF3A3A3A);
  static const Color uiBorder = Color(0xFF5A5A5A);
}

// Tema Chicano
class ChicanoTheme {
  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: ChicanoColors.royalBlue,
      scaffoldBackgroundColor: ChicanoColors.offBlack,
      colorScheme: const ColorScheme.dark(
        primary: ChicanoColors.surBlue,
        secondary: ChicanoColors.gold,
        error: ChicanoColors.darkRed,
        surface: ChicanoColors.uiPanel,
        onPrimary: ChicanoColors.pureWhite,
        onSecondary: ChicanoColors.pureBlack,
        onError: ChicanoColors.pureWhite,
        onSurface: ChicanoColors.offWhite,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'OldEnglish',
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: ChicanoColors.pureWhite,
          letterSpacing: 2,
        ),
        displayMedium: TextStyle(
          fontFamily: 'OldEnglish',
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: ChicanoColors.pureWhite,
          letterSpacing: 1.5,
        ),
        displaySmall: TextStyle(
          fontFamily: 'OldEnglish',
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: ChicanoColors.pureWhite,
          letterSpacing: 1,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Impact',
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: ChicanoColors.pureWhite,
          letterSpacing: 1,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Arial',
          fontSize: 18,
          color: ChicanoColors.offWhite,
          letterSpacing: 0.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Arial',
          fontSize: 16,
          color: ChicanoColors.offWhite,
          letterSpacing: 0.5,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Impact',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: ChicanoColors.pureWhite,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

// Estilos de Texto Chicano
class ChicanoTextStyles {
  // Títulos estilo Old English / Blackletter
  static const TextStyle oldEnglishTitle = TextStyle(
    fontFamily: 'OldEnglish',
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: ChicanoColors.pureWhite,
    letterSpacing: 3,
    shadows: [
      Shadow(
        color: ChicanoColors.pureBlack,
        offset: Offset(2, 2),
        blurRadius: 4,
      ),
      Shadow(
        color: ChicanoColors.royalBlue,
        offset: Offset(0, 0),
        blurRadius: 8,
      ),
    ],
  );

  static const TextStyle oldEnglishSubtitle = TextStyle(
    fontFamily: 'OldEnglish',
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: ChicanoColors.gold,
    letterSpacing: 2,
    shadows: [
      Shadow(
        color: ChicanoColors.pureBlack,
        offset: Offset(2, 2),
        blurRadius: 4,
      ),
    ],
  );

  // Texto del cuerpo estilo Impact (mayúsculas)
  static const TextStyle impactBody = TextStyle(
    fontFamily: 'Impact',
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: ChicanoColors.pureWhite,
    letterSpacing: 1.5,
  );

  static const TextStyle impactLabel = TextStyle(
    fontFamily: 'Impact',
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: ChicanoColors.offWhite,
    letterSpacing: 1,
  );

  // Texto normal
  static const TextStyle normalText = TextStyle(
    fontFamily: 'Arial',
    fontSize: 16,
    color: ChicanoColors.offWhite,
    letterSpacing: 0.5,
  );
}

// Decoraciones de botones
class ChicanoButtonDecorations {
  // Botón principal (rectangular, nítido)
  static BoxDecoration primaryButton({
    Color? backgroundColor,
    Color? borderColor,
    bool hasTexture = true,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? ChicanoColors.surBlue,
      border: Border.all(
        color: borderColor ?? ChicanoColors.pureWhite,
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: ChicanoColors.pureBlack.withValues(alpha: 0.5),
          offset: const Offset(4, 4),
          blurRadius: 0,
        ),
        BoxShadow(
          color: (backgroundColor ?? ChicanoColors.surBlue).withValues(alpha: 0.3),
          offset: const Offset(0, 0),
          blurRadius: 8,
        ),
      ],
    );
  }

  // Botón de acento (dorado)
  static BoxDecoration accentButton({
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? ChicanoColors.gold,
      border: Border.all(
        color: borderColor ?? ChicanoColors.darkGold,
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: ChicanoColors.pureBlack.withValues(alpha: 0.5),
          offset: const Offset(4, 4),
          blurRadius: 0,
        ),
        BoxShadow(
          color: ChicanoColors.gold.withValues(alpha: 0.4),
          offset: const Offset(0, 0),
          blurRadius: 10,
        ),
      ],
    );
  }

  // Botón de peligro (rojo)
  static BoxDecoration dangerButton({
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? ChicanoColors.darkRed,
      border: Border.all(
        color: borderColor ?? ChicanoColors.bloodRed,
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: ChicanoColors.pureBlack.withValues(alpha: 0.5),
          offset: const Offset(4, 4),
          blurRadius: 0,
        ),
        BoxShadow(
          color: ChicanoColors.darkRed.withValues(alpha: 0.3),
          offset: const Offset(0, 0),
          blurRadius: 8,
        ),
      ],
    );
  }

  // Panel de UI
  static BoxDecoration panel({
    Color? backgroundColor,
    bool hasBorder = true,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? ChicanoColors.uiPanel,
      border: hasBorder
          ? Border.all(
              color: ChicanoColors.uiBorder,
              width: 2,
            )
          : null,
      boxShadow: [
        BoxShadow(
          color: ChicanoColors.pureBlack.withValues(alpha: 0.7),
          offset: const Offset(4, 4),
          blurRadius: 0,
        ),
      ],
    );
  }
}

// Widget para efecto de grano de película
class FilmGrainOverlay extends StatelessWidget {
  final Widget child;
  final double opacity;

  const FilmGrainOverlay({
    super.key,
    required this.child,
    this.opacity = 0.15,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        // Capa de grano
        IgnorePointer(
          child: CustomPaint(
            painter: FilmGrainPainter(opacity: opacity),
            size: Size.infinite,
          ),
        ),
      ],
    );
  }
}

// Pintor para el efecto de grano
class FilmGrainPainter extends CustomPainter {
  final double opacity;

  FilmGrainPainter({this.opacity = 0.15});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ChicanoColors.pureWhite.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    final random = DateTime.now().millisecondsSinceEpoch;
    final rng = (random * 9301 + 49297) % 233280;

    // Generar puntos aleatorios para simular grano
    for (int i = 0; i < (size.width * size.height * 0.01).toInt(); i++) {
      final x = (rng + i * 7919) % size.width.toInt();
      final y = (rng + i * 6317) % size.height.toInt();
      canvas.drawCircle(
        Offset(x.toDouble(), y.toDouble()),
        0.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Widget para textura de concreto
class ConcreteTexture extends StatelessWidget {
  final Widget child;
  final Color baseColor;

  const ConcreteTexture({
    super.key,
    required this.child,
    this.baseColor = ChicanoColors.concreteGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: baseColor,
      ),
      child: CustomPaint(
        painter: ConcretePatternPainter(baseColor: baseColor),
        child: child,
      ),
    );
  }
}

// Pintor para patrón de concreto
class ConcretePatternPainter extends CustomPainter {
  final Color baseColor;

  ConcretePatternPainter({required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = baseColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Patrón simple de concreto con puntos
    for (int i = 0; i < (size.width * size.height * 0.001).toInt(); i++) {
      final x = (i * 7919) % size.width.toInt();
      final y = (i * 6317) % size.height.toInt();
      canvas.drawCircle(Offset(x.toDouble(), y.toDouble()), 1, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Widget para textura de ladrillo
class BrickTexture extends StatelessWidget {
  final Widget child;

  const BrickTexture({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BrickPainter(),
      child: child,
    );
  }
}

// Pintor para textura de ladrillo
class BrickPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final brickWidth = 40.0;
    final brickHeight = 20.0;
    final mortarWidth = 2.0;

    final paint = Paint()
      ..color = ChicanoColors.darkConcrete
      ..style = PaintingStyle.stroke
      ..strokeWidth = mortarWidth;

    // Dibujar ladrillos
    for (double y = 0; y < size.height; y += brickHeight) {
      final offset = (y / brickHeight).floor() % 2 == 0 ? 0.0 : brickWidth / 2;
      for (double x = offset; x < size.width; x += brickWidth) {
        canvas.drawRect(
          Rect.fromLTWH(
            x,
            y,
            brickWidth - mortarWidth,
            brickHeight - mortarWidth,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

