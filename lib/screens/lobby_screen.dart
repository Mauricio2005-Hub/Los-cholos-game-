import 'package:flutter/material.dart';
import 'dart:ui'; // Para ImageFilter (BackdropFilter)
import 'package:video_player/video_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../services/game_manager.dart';
import '../services/payment_service.dart';
import '../utils/asset_paths.dart';
import 'battle_pass_screen.dart';
import 'shop_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;
  bool _hasVideoError = false;
  final GameManager _gameManager = GameManager();
  static const double _videoStartTime = 0.0; // Segundo de inicio
  static const double _videoEndTime = 3.0; // Segundo de fin (3 segundos)

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _gameManager.addListener(_onGameManagerChanged);
  }

  @override
  void dispose() {
    _gameManager.removeListener(_onGameManagerChanged);
    _controller?.removeListener(_onVideoPositionChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _onGameManagerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  // Listener para controlar el rango de reproducción (0-5 segundos)
  void _onVideoPositionChanged() {
    if (_controller != null && _controller!.value.isPlaying) {
      final currentPosition = _controller!.value.position.inMilliseconds / 1000.0;
      
      // Si el video pasa de los 5 segundos, volver al inicio
      if (currentPosition >= _videoEndTime) {
        _controller!.seekTo(Duration(milliseconds: (_videoStartTime * 1000).toInt()));
      }
    }
  }

  Future<void> _initializeVideo() async {
    try {
      // Inicializar el controlador de video con el asset
      _controller = VideoPlayerController.asset(AssetPaths.lobbyVideoBackground);
      
      // Configurar el video para que no tenga audio (volumen en 0)
      await _controller!.setVolume(0.0);
      
      // Inicializar el video
      await _controller!.initialize();
      
      // Agregar listener para controlar el rango de reproducción
      _controller!.addListener(_onVideoPositionChanged);
      
      // Configurar el video para que se repita (loop)
      _controller!.setLooping(true);
      
      // Configurar velocidad de reproducción a 0.75x (más lento)
      await _controller!.setPlaybackSpeed(0.75);
      
      // Posicionar el video al inicio (segundo 0)
      await _controller!.seekTo(Duration(milliseconds: (_videoStartTime * 1000).toInt()));
      
      // Reproducir el video
      await _controller!.play();
      
      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });
      }
      
      debugPrint('✅ Video de fondo del lobby inicializado correctamente (0-5 segundos)');
    } catch (e) {
      debugPrint('⚠️ Error al inicializar el video de fondo: $e');
      if (mounted) {
        setState(() {
          _hasVideoError = true;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand, // Expandir para llenar toda la pantalla
        children: [
          // CAPA 1: Video de fondo (SIN SafeArea - ocupa 100% incluyendo notch)
          if (_isVideoInitialized && !_hasVideoError && _controller != null)
            Stack(
              fit: StackFit.expand,
              children: [
                // Video con efectos de suavizado
                FittedBox(
                  fit: BoxFit.cover, // Cubrir toda la pantalla
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                ),
                // Overlay oscuro para reducir el brillo y alejar el foco
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.4), // Oscurecimiento superior
                        Colors.black.withOpacity(0.5), // Oscurecimiento medio
                        Colors.black.withOpacity(0.6), // Oscurecimiento inferior
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                // Efecto de desenfoque sutil usando BackdropFilter
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0), // Desenfoque suave
                  child: Container(
                    color: Colors.transparent,
                  ),
                ),
                // Overlay adicional para reducir saturación y suavizar
                Container(
                  color: Colors.white.withOpacity(0.05), // Capa blanca sutil para reducir saturación
                ),
              ],
            ),
          
          // Fallback: fondo negro si hay error o mientras carga
          if (!_isVideoInitialized || _hasVideoError)
            Container(
              color: Colors.black,
              child: _hasVideoError
                  ? const Center(
                      child: Text(
                        'Error al cargar el video',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
            ),
          
          // CAPA 2: SafeArea para la UI
          SafeArea(
            child: Stack(
              // Stack interno para posicionamiento absoluto de la UI
              children: [
                // Top-Izquierda: Indicadores de divisas (dinero y cristalcoin) - Horizontal
                Positioned(
                  top: 16,
                  left: 16,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Indicador de Dinero
                      _CurrencyIndicator(
                        iconPath: 'assets/images/lobby/objects/dinero.png',
                        value: _gameManager.money,
                        width: 104, // 80 * 1.3 = 104
                        height: 52, // 40 * 1.3 = 52
                      ),
                      const SizedBox(width: 12), // Espacio de 10-15 píxeles entre ambos
                      // Indicador de Crystal Coin
                      _CurrencyIndicator(
                        iconPath: 'assets/images/lobby/objects/cristalcoin.png',
                        value: _gameManager.cristalcoin,
                        width: 104, // 80 * 1.3 = 104
                        height: 52, // 40 * 1.3 = 52
                      ),
                      const SizedBox(width: 8),
                      // Botón Plus para abrir Mercado Negro
                      GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierColor: Colors.black.withOpacity(0.8),
                            builder: (context) => const BlackMarketDialog(),
                          );
                        },
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF2d3e2d),
                                const Color(0xFF1a2a1a),
                                const Color(0xFF2d3e2d),
                                const Color(0xFF1a1a1a),
                              ],
                              stops: const [0.0, 0.3, 0.7, 1.0],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF4a5a4a).withOpacity(0.8),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.8),
                                blurRadius: 6,
                                offset: const Offset(2, 3),
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Color(0xFFFFEB3B),
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Top-Derecha: Botón de tienda (interactivo)
                Positioned(
                  top: 16,
                  right: 16,
                  child: _ShopButton(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ShopScreen(),
                        ),
                      );
                    },
                  ),
                ),
                
                // Centro: Botón JUGAR central
                Align(
                  alignment: Alignment.center,
                  child: GestureDetector(
                    onTap: () {
                      // TODO: Implementar navegación a la pantalla de juego
                      debugPrint('Botón JUGAR presionado');
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30), // Bordes muy redondeados para suavizar los bordes cuadrados
                      child: Image.asset(
                        AssetPaths.jugarButton,
                        fit: BoxFit.contain,
                        width: 259, // Aumentado 20% (216 * 1.2 = 259)
                        height: 259, // Aumentado 20% (216 * 1.2 = 259)
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback si la imagen no existe
                          return Container(
                            width: 259,
                            height: 259,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(30), // Bordes muy redondeados
                              border: Border.all(
                                color: const Color(0xFFC5A059),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'JUGAR',
                                style: GoogleFonts.pirataOne(
                                  fontSize: 29, // Aumentado proporcionalmente (24 * 1.2 = 29)
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 4,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                
                // Abajo-Centro: Botón de Pase de Batalla (clickeable) - Centrado horizontalmente
                Positioned(
                  bottom: 20, // 20 píxeles del borde inferior
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BattlePassScreen(),
                          ),
                        );
                      },
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Paso 1: Calcular tamaño base (25% del ancho de la pantalla)
                          final baseWidth = constraints.maxWidth * 0.25;
                          final baseHeight = baseWidth * 0.3;
                          
                          // Paso 2: Aumentar tamaño general en 30%
                          final scaledWidth = baseWidth * 1.3;
                          final scaledHeight = baseHeight * 1.3;
                          
                          // Paso 3: Aumentar ancho adicional 25% (solo el ancho)
                          final previousWidth = scaledWidth * 1.25;
                          final previousHeight = scaledHeight; // Altura se mantiene igual
                          
                          // Paso 4: Aumentar ancho adicional 70% (respecto al ancho actual) - ESCALADO NO UNIFORME
                          final elongatedWidth = previousWidth * 1.70;
                          final elongatedHeight = previousHeight; // Altura se mantiene EXACTAMENTE IGUAL (0% cambio)
                          
                          // Paso 5: Reducir tamaño general en 30% (70% del tamaño actual) - PROPORCIONAL
                          final reducedWidth = elongatedWidth * 0.70; // 70% del ancho actual
                          final reducedHeight = elongatedHeight * 0.70; // 70% de la altura actual
                          
                          // Paso 6: Aumentar altura adicional 15% (respecto a la nueva altura reducida)
                          final step6Width = reducedWidth; // Ancho se mantiene sin cambios
                          final step6Height = reducedHeight * 1.15; // Altura aumenta 15% adicional
                          
                          // Paso 7: Reducir ancho en 50% (hacer 50% menos largo de los laterales)
                          final step7Width = step6Width * 0.50; // 50% menos ancho
                          final step7Height = step6Height; // Altura se mantiene sin cambios
                          
                          // Paso 8: Aumentar altura en 20%
                          final finalWidth = step7Width; // Ancho se mantiene sin cambios
                          final finalHeight = step7Height * 1.20; // Altura aumenta 20%
                          
                          // Aplicar límites razonables
                          final buttonWidth = finalWidth.clamp(150.0, 500.0);
                          final buttonHeight = finalHeight.clamp(70.0, 170.0);
                          
                          return Container(
                            width: buttonWidth,
                            height: buttonHeight,
                            // IGNORAR PROPORCIÓN DE ASPECTO - Escalado no uniforme
                            child: Image.asset(
                              'assets/images/lobby/objects/pase_batalla.png',
                              fit: BoxFit.fill, // Estira para llenar el espacio, ignorando proporción de aspecto
                              alignment: Alignment.center, // Centra la imagen
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback si la imagen no existe - con texto e icono centrados
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.7),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFF4a5a4a).withOpacity(0.8),
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center, // Centra horizontalmente
                                      crossAxisAlignment: CrossAxisAlignment.center, // Centra verticalmente
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Icono de diamante (si existe) - escala con el botón pero mantiene proporción
                                        Image.asset(
                                          'assets/images/lobby/objects/cristalcoin.png',
                                          width: 30, // Reducido proporcionalmente
                                          height: 30, // Reducido proporcionalmente
                                          fit: BoxFit.contain, // Mantiene proporción original, NO se estira
                                          errorBuilder: (context, error, stackTrace) {
                                            return const SizedBox.shrink();
                                          },
                                        ),
                                        const SizedBox(width: 14),
                                        // Texto centrado - escala con el botón pero mantiene legibilidad
                                        const Text(
                                          'PASE DE BATALLA',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 19, // Reducido proporcionalmente pero legible
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.8, // Espaciado natural entre letras
                                            height: 1.2, // Altura de línea para mejor centrado vertical
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget personalizado para indicador de divisa
class _CurrencyIndicator extends StatelessWidget {
  final String iconPath;
  final int value;
  final double width;
  final double height;

  const _CurrencyIndicator({
    required this.iconPath,
    required this.value,
    required this.width,
    required this.height,
  });

  // Obtener tamaño de fuente dinámico según el valor
  double _getFontSize(int val) {
    final formatted = _formatValue(val);
    // Ajustar tamaño según la longitud del texto formateado
    if (formatted.length <= 3) {
      return 20.0; // Tamaño normal para números pequeños
    } else if (formatted.length <= 5) {
      return 18.0; // Ligeramente más pequeño para 4-5 caracteres
    } else if (formatted.length <= 6) {
      return 16.0; // Más pequeño para 6 caracteres
    } else {
      return 14.0; // Más pequeño para valores muy grandes
    }
  }

  // Formatear número de manera inteligente para evitar saturación
  String _formatValue(int val) {
    // Valores pequeños: mostrar completos
    if (val < 1000) {
      return val.toString();
    }
    // Valores de 4 dígitos (1,000 - 9,999): mostrar completos
    if (val < 10000) {
      return val.toString();
    }
    // Valores de 5 dígitos (10,000 - 99,999): usar formato K con 1 decimal
    if (val < 100000) {
      final kValue = val / 1000;
      // Si es un número redondo, mostrar sin decimales
      if (val % 1000 == 0) {
        return '${kValue.toInt()}K';
      }
      return '${kValue.toStringAsFixed(1)}K';
    }
    // Valores de 6 dígitos (100,000 - 999,999): usar formato K sin decimales
    if (val < 1000000) {
      return '${(val / 1000).toInt()}K';
    }
    // Valores de 7 dígitos (1,000,000 - 9,999,999): usar formato M con 1 decimal
    if (val < 10000000) {
      final mValue = val / 1000000;
      // Si es un número redondo, mostrar sin decimales
      if (val % 1000000 == 0) {
        return '${mValue.toInt()}M';
      }
      return '${mValue.toStringAsFixed(1)}M';
    }
    // Valores muy grandes: usar formato M sin decimales
    return '${(val / 1000000).toInt()}M';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        // Gradiente de metal oxidado/desgastado
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2d3e2d), // Verde oscuro mate
            const Color(0xFF1a2a1a), // Verde muy oscuro
            const Color(0xFF2d3e2d), // Verde oscuro mate
            const Color(0xFF1a1a1a), // Gris muy oscuro
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
        borderRadius: BorderRadius.circular(8),
        // Borde grueso de metal
        border: Border.all(
          color: const Color(0xFF4a5a4a).withOpacity(0.8), // Metal oxidado
          width: 3,
        ),
        boxShadow: [
          // Sombra exterior para profundidad
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 6,
            offset: const Offset(2, 3),
            spreadRadius: 1,
          ),
          // Sombra interior para efecto de profundidad
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 4,
            offset: const Offset(-1, -1),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Capa base con textura
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              // Efecto de textura rugosa con múltiples gradientes
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black.withOpacity(0.2),
                  Colors.transparent,
                  Colors.black.withOpacity(0.15),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.3, 0.6, 1.0],
              ),
            ),
          ),
          // Remaches en las esquinas
          Positioned(
            top: 2,
            left: 2,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF6a6a6a),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.black.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 2,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF6a6a6a),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.black.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 2,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 2,
            left: 2,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF6a6a6a),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.black.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 2,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF6a6a6a),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.black.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 2,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
          // Grietas/rayones decorativos
          Positioned(
            top: height * 0.3,
            left: width * 0.2,
            child: Container(
              width: 15,
              height: 1,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            bottom: height * 0.4,
            right: width * 0.15,
            child: Container(
              width: 12,
              height: 1,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          // Contenido principal (icono y texto)
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icono de la divisa
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: SizedBox(
                  width: 42, // Aumentado para mejor visibilidad
                  height: 42, // Aumentado para mejor visibilidad
                  child: Image.asset(
                    iconPath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.attach_money, color: Colors.white, size: 38);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 3),
              // Contador numérico con tamaño dinámico
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _formatValue(value),
                      style: TextStyle(
                        fontSize: _getFontSize(value), // Tamaño dinámico según el valor
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFFFEB3B), // Amarillo claro para mejor contraste
                        fontFamily: 'Arial',
                        letterSpacing: 0.5,
                        height: 1.0, // Altura de línea compacta
                        shadows: const [
                          Shadow(
                            offset: Offset(1, 1),
                            blurRadius: 3,
                            color: Colors.black,
                          ),
                          Shadow(
                            offset: Offset(-1, -1),
                            blurRadius: 2,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.left,
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget personalizado para el botón de tienda
class _ShopButton extends StatefulWidget {
  final VoidCallback onTap;

  const _ShopButton({
    required this.onTap,
  });

  @override
  State<_ShopButton> createState() => _ShopButtonState();
}

class _ShopButtonState extends State<_ShopButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
        widget.onTap();
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 65, // 50 * 1.3 = 65
        height: 65, // 50 * 1.3 = 65
        transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
        decoration: BoxDecoration(
          // Gradiente de metal oxidado/desgastado (igual que las divisas)
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF2d3e2d), // Verde oscuro mate
              const Color(0xFF1a2a1a), // Verde muy oscuro
              const Color(0xFF2d3e2d), // Verde oscuro mate
              const Color(0xFF1a1a1a), // Gris muy oscuro
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
          borderRadius: BorderRadius.circular(12),
          // Borde grueso de metal (igual que las divisas)
          border: Border.all(
            color: const Color(0xFF4a5a4a).withOpacity(0.8), // Metal oxidado
            width: 3,
          ),
          boxShadow: [
            // Sombra exterior para profundidad
            BoxShadow(
              color: Colors.black.withOpacity(0.8),
              blurRadius: 6,
              offset: const Offset(2, 3),
              spreadRadius: 1,
            ),
            // Sombra interior para efecto de profundidad
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 4,
              offset: const Offset(-1, -1),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Capa base con textura
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                // Efecto de textura rugosa con múltiples gradientes
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    Colors.transparent,
                    Colors.black.withOpacity(0.15),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.3, 0.6, 1.0],
                ),
              ),
            ),
            // Remaches en las esquinas
            Positioned(
              top: 2,
              left: 2,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF6a6a6a),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.5),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 2,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF6a6a6a),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.5),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 2,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 2,
              left: 2,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF6a6a6a),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.5),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 2,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF6a6a6a),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.5),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.8),
                      blurRadius: 2,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
              ),
            ),
            // Grietas/rayones decorativos
            Positioned(
              top: 20,
              left: 15,
              child: Container(
                width: 12,
                height: 1,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            Positioned(
              bottom: 18,
              right: 12,
              child: Container(
                width: 10,
                height: 1,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            // Icono de tienda centrado
            Center(
              child: Image.asset(
                'assets/images/lobby/objects/tienda.png',
                fit: BoxFit.contain,
                width: 58, // Aumentado para mejor visibilidad
                height: 58, // Aumentado para mejor visibilidad
                errorBuilder: (context, error, stackTrace) {
                  // Fallback si la imagen no existe
                  return const Icon(
                    Icons.shopping_cart,
                    color: Color(0xFFFFD700),
                    size: 50, // Aumentado para mejor visibilidad
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Diálogo del Mercado Negro
class BlackMarketDialog extends StatefulWidget {
  const BlackMarketDialog({super.key});

  @override
  State<BlackMarketDialog> createState() => _BlackMarketDialogState();
}

class _BlackMarketDialogState extends State<BlackMarketDialog> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: DefaultTabController(
        length: 2,
        child: Container(
          width: screenWidth * 0.9,
          height: 600,
          decoration: BoxDecoration(
            color: const Color(0xFF1a1a1a), // Fondo gris oscuro tipo asfalto
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: const Color(0xFFC5A059), // Borde dorado metálico
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.9),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              // Header con título y botón cerrar
              Stack(
                children: [
                  // Título "MERCADO NEGRO" en la parte superior
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Center(
                      child: Text(
                        'MERCADO NEGRO',
                        style: GoogleFonts.pirataOne(
                          fontSize: 32,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          letterSpacing: 3.0,
                          shadows: [
                            Shadow(
                              offset: const Offset(2, 2),
                              blurRadius: 4,
                              color: Colors.black.withOpacity(0.8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Botón de cerrar (X) en la esquina superior derecha
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2a2a2a),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFFC5A059).withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // TabBar debajo del título
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: TabBar(
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(
                      color: Color(0xFFC5A059), // Dorado para el indicador
                      width: 3,
                    ),
                  ),
                  labelColor: const Color(0xFFC5A059), // Dorado para tab seleccionado
                  unselectedLabelColor: const Color(0xFF555555), // Gris oscuro para tab no seleccionado
                  labelStyle: GoogleFonts.pirataOne(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.5,
                  ),
                  unselectedLabelStyle: GoogleFonts.pirataOne(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.5,
                  ),
                  tabs: const [
                    Tab(text: 'LAVADO'),
                    Tab(text: 'BANCO'),
                  ],
                ),
              ),
              // TabBarView con el contenido de cada tab
              const Expanded(
                child: TabBarView(
                  children: [
                    ExchangeCashView(), // Tab 1: LAVADO
                    RealMoneyShopView(), // Tab 2: BANCO
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Vista para intercambiar diamantes por dinero (LAVADO)
class ExchangeCashView extends StatelessWidget {
  const ExchangeCashView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        // Small: 1,000 Cash for 10 Diamonds
        ExchangeOfferCard(
          cashAmount: 1000,
          diamondCost: 10,
          badge: null,
        ),
        SizedBox(height: 12),
        // Medium: 5,000 Cash for 45 Diamonds (Popular)
        ExchangeOfferCard(
          cashAmount: 5000,
          diamondCost: 45,
          badge: 'Popular',
        ),
        SizedBox(height: 12),
        // Large: 10,000 Cash for 95 Diamonds (Best Value)
        ExchangeOfferCard(
          cashAmount: 10000,
          diamondCost: 95,
          badge: 'Best Value',
        ),
      ],
    );
  }
}

// Vista para comprar diamantes con dinero real (BANCO)
class RealMoneyShopView extends StatefulWidget {
  const RealMoneyShopView({super.key});

  @override
  State<RealMoneyShopView> createState() => _RealMoneyShopViewState();
}

class _RealMoneyShopViewState extends State<RealMoneyShopView> {
  final PaymentService _paymentService = PaymentService();

  @override
  void initState() {
    super.initState();
    _initializePaymentService();
  }

  Future<void> _initializePaymentService() async {
    await _paymentService.initialize();
    await _paymentService.loadProducts();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Handful: 50 Diamonds
        RealMoneyOfferCard(
          diamondAmount: 50,
          productId: 'diamonds_50',
          productName: 'Handful',
          fallbackPrice: 75.00,
          paymentService: _paymentService,
          productDetails: _paymentService.getProductById('diamonds_50'),
        ),
        const SizedBox(height: 12),
        // Sack: 100 Diamonds
        RealMoneyOfferCard(
          diamondAmount: 100,
          productId: 'diamonds_100',
          productName: 'Sack',
          fallbackPrice: 149.00,
          paymentService: _paymentService,
          productDetails: _paymentService.getProductById('diamonds_100'),
        ),
        const SizedBox(height: 12),
        // Chest: 300 Diamonds
        RealMoneyOfferCard(
          diamondAmount: 300,
          productId: 'diamonds_300',
          productName: 'Chest',
          fallbackPrice: 420.00,
          paymentService: _paymentService,
          productDetails: _paymentService.getProductById('diamonds_300'),
        ),
      ],
    );
  }
}

// Tarjeta de oferta para intercambio (Diamantes -> Dinero)
class ExchangeOfferCard extends StatelessWidget {
  final int cashAmount;
  final int diamondCost;
  final String? badge;

  const ExchangeOfferCard({
    super.key,
    required this.cashAmount,
    required this.diamondCost,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color(0xFFC5A059).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          // Badge si existe
          if (badge != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badge == 'Popular'
                      ? const Color(0xFF8B0000) // Rojo para Popular
                      : const Color(0xFFC5A059), // Dorado para Best Value
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  badge!,
                  style: GoogleFonts.pirataOne(
                    fontSize: 10,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          // Contenido horizontal
          Row(
            children: [
              // Izquierda: Imagen de pila de dinero
              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a1a1a),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: const Color(0xFFC5A059).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 63, // 10% más pequeño (70 * 0.9 = 63)
                      height: 63, // 10% más pequeño (70 * 0.9 = 63)
                      child: Image.asset(
                        AssetPaths.dineroMercado,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback si la imagen no existe
                          return const Icon(
                            Icons.money,
                            color: Color(0xFF4CAF50),
                            size: 36, // También reducido 10% (40 * 0.9 = 36)
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              // Centro: Cantidad de dinero en texto grande
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatNumber(cashAmount),
                      style: GoogleFonts.pirataOne(
                        fontSize: 28,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cash',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              // Derecha: Botón de intercambio
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        debugPrint('Exchanged!');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$diamondCost',
                            style: GoogleFonts.pirataOne(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Icon(
                            Icons.diamond,
                            size: 16,
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(0)}K';
    }
    return number.toString();
  }
}

// Tarjeta de oferta para compra con dinero real (MXN -> Diamantes)
class RealMoneyOfferCard extends StatefulWidget {
  final int diamondAmount;
  final String productId;
  final String productName;
  final double fallbackPrice; // Precio por defecto si no se carga desde la tienda
  final PaymentService paymentService;
  final ProductDetails? productDetails;

  const RealMoneyOfferCard({
    super.key,
    required this.diamondAmount,
    required this.productId,
    required this.productName,
    required this.fallbackPrice,
    required this.paymentService,
    this.productDetails,
  });

  @override
  State<RealMoneyOfferCard> createState() => _RealMoneyOfferCardState();
}

class _RealMoneyOfferCardState extends State<RealMoneyOfferCard> {
  bool _isProcessing = false;

  String get _displayPrice {
    // Usar precio de la tienda si está disponible, sino usar fallback
    if (widget.productDetails != null) {
      return widget.productDetails!.price;
    }
    return '\$${widget.fallbackPrice.toStringAsFixed(2)}';
  }

  String get _displayCurrency {
    // Usar código de moneda de la tienda si está disponible
    if (widget.productDetails != null) {
      return widget.productDetails!.currencyCode;
    }
    return 'MXN';
  }

  Future<void> _handlePurchase() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final success = await widget.paymentService.buyProductById(widget.productId);
      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al iniciar la compra. Por favor, intenta de nuevo.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error en compra: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al procesar la compra. Por favor, intenta de nuevo.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // El estado de processing se mantendrá mientras el diálogo de la tienda esté abierto
      // Se reseteará cuando la compra se complete o cancele
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color(0xFFC5A059).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Izquierda: Imagen de bolsa de diamantes
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a1a),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: const Color(0xFFC5A059).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.diamond,
                color: Color(0xFF00BFFF),
                size: 40,
              ),
            ),
          ),
          // Centro: Cantidad de diamantes en texto grande
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.diamondAmount}',
                  style: GoogleFonts.pirataOne(
                    fontSize: 28,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.productName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          // Derecha: Botón de compra con precio
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _isProcessing ? null : _handlePurchase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isProcessing
                        ? const Color(0xFF1a3a1a) // Verde más oscuro cuando está procesando
                        : const Color(0xFF2E4D2E), // Verde oscuro (dinero)
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    disabledBackgroundColor: const Color(0xFF1a3a1a),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _displayPrice,
                              style: GoogleFonts.pirataOne(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _displayCurrency,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
