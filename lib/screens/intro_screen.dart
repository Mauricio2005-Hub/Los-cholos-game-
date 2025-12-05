import 'package:flutter/material.dart';
import 'lobby_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  int _currentLine = 0;
  bool _introFinished = false;

  final List<String> storyText = [
    'En un mundo devastado por la guerra,',
    'un guerrero legendario emerge...',
    '',
    'DON MATÓN, el luchador más temido',
    'de todos los tiempos.',
    '',
    'Equípate, prepárate y lucha por',
    'la gloria y la supervivencia.',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Animar líneas de texto
    _animateLines();
  }

  void _animateLines() {
    for (int i = 0; i < storyText.length; i++) {
      Future.delayed(Duration(milliseconds: i * 500), () {
        if (mounted) {
          setState(() {
            _currentLine = i + 1;
            // Cuando todas las líneas se hayan mostrado, marcar como terminada
            if (_currentLine >= storyText.length) {
              _introFinished = true;
            }
          });
        }
      });
    }
  }

  void _skipToLobby() {
    // Navegar al lobby
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LobbyScreen(),
      ),
    );
  }

  void _handleTap() {
    // Solo continuar si la intro ha terminado
    if (_introFinished) {
      _skipToLobby();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Contenido principal - toda la pantalla es táctil cuando la intro termine
          GestureDetector(
            onTap: _handleTap,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Título
                    const Text(
                      'DON MATÓN',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF6B6B),
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 4,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 60),
                    
                    // Texto de historia
                    ...List.generate(
                      _currentLine,
                      (index) => TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 1000),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                storyText[index],
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // Indicador de tap cuando termine la intro (solo visual)
                    if (_introFinished)
                      const SizedBox(height: 60),
                    if (_introFinished)
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 500),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: const Text(
                              'Toca la pantalla para continuar',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          
          // Botón SKIP en la parte superior derecha
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 16,
            child: SafeArea(
              child: ElevatedButton(
                onPressed: _skipToLobby,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(0.7),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                ),
                child: const Text(
                  'SKIP',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
