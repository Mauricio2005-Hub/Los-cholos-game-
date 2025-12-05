import 'package:flutter/material.dart';
import 'dart:ui'; // Para ImageFilter
import 'dart:math' as math;
import 'package:video_player/video_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/game_manager.dart';
import '../models/battle_pass_reward.dart';
import '../utils/asset_paths.dart';

// Enum para estados de los ítems de recompensa
enum ItemState {
  locked,      // Bloqueado
  unlockable,  // Disponible para reclamar
  claimed,     // Reclamado
}

// Clase para datos mock de niveles del Battle Pass
class BattlePassLevel {
  final int level;
  final bool isFreeRewardClaimed;
  final bool isEliteRewardClaimed;
  final String freeRewardImage;
  final String eliteRewardImage;
  final String? eliteRewardImagePath; // Ruta de imagen específica para Elite
  final int? eliteRewardAmount; // Cantidad específica para Elite
  final String? freeRewardImagePath; // Ruta de imagen específica para Free
  final int? freeRewardAmount; // Cantidad específica para Free

  BattlePassLevel({
    required this.level,
    required this.isFreeRewardClaimed,
    required this.isEliteRewardClaimed,
    required this.freeRewardImage,
    required this.eliteRewardImage,
    this.eliteRewardImagePath,
    this.eliteRewardAmount,
    this.freeRewardImagePath,
    this.freeRewardAmount,
  });
}

class BattlePassScreen extends StatefulWidget {
  const BattlePassScreen({super.key});

  @override
  State<BattlePassScreen> createState() => _BattlePassScreenState();
}

class _BattlePassScreenState extends State<BattlePassScreen> with SingleTickerProviderStateMixin {
  final GameManager _gameManager = GameManager();
  bool _isLoading = false;
  late AnimationController _pulseController;
  VideoPlayerController? _introVideoController;
  bool _isVideoInitialized = false;
  bool _hasVideoError = false;
  bool _showUI = false;
  static const double _videoStartTime = 2.0; // Segundo de inicio

  @override
  void initState() {
    super.initState();
    _gameManager.addListener(_onGameManagerChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _initializeIntroVideo();
  }

  @override
  void dispose() {
    _gameManager.removeListener(_onGameManagerChanged);
    _pulseController.dispose();
    _introVideoController?.removeListener(_onVideoPositionChanged);
    _introVideoController?.dispose();
    super.dispose();
  }

  void _onVideoPositionChanged() {
    if (_introVideoController != null) {
      final position = _introVideoController!.value.position;
      final duration = _introVideoController!.value.duration;
      
      // Verificar si el video ha terminado (con un pequeño margen para evitar problemas de precisión)
      if (duration.inMilliseconds > 0 && position.inMilliseconds >= duration.inMilliseconds - 100) {
        // El video ha terminado, mostrar la UI
        if (mounted && !_showUI) {
          setState(() {
            _showUI = true;
          });
        }
      }
    }
  }

  Future<void> _initializeIntroVideo() async {
    try {
      // Inicializar el controlador de video con el asset
      _introVideoController = VideoPlayerController.asset(AssetPaths.battlePassIntroVideo);
      
      // Configurar el video para que no tenga audio (volumen en 0)
      await _introVideoController!.setVolume(0.0);
      
      // Inicializar el video
      await _introVideoController!.initialize();
      
      // Agregar listener para detectar cuando termine el video
      _introVideoController!.addListener(_onVideoPositionChanged);
      
      // Configurar el video para que NO se repita (sin loop)
      _introVideoController!.setLooping(false);
      
      // Posicionar el video al segundo 2
      await _introVideoController!.seekTo(Duration(milliseconds: (_videoStartTime * 1000).toInt()));
      
      // Reproducir el video
      await _introVideoController!.play();
      
      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });
      }
      
      debugPrint('✅ Video de introducción del pase de batalla inicializado correctamente (desde segundo 2)');
    } catch (e) {
      debugPrint('⚠️ Error al inicializar el video de introducción: $e');
      if (mounted) {
        setState(() {
          _hasVideoError = true;
          _showUI = true; // Mostrar UI si hay error
        });
      }
    }
  }

  void _onGameManagerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final battlePass = _gameManager.battlePass;
    final currentLevel = battlePass.level;
    final currentExp = battlePass.experience;
    final expNeeded = _gameManager.getExperienceNeeded(currentLevel);
    final hasPremium = battlePass.premium;
    final maxLevel = battlePass.maxLevel;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video de introducción (si está inicializado y no se muestra la UI)
          if (_isVideoInitialized && !_hasVideoError && !_showUI && _introVideoController != null)
            Stack(
              fit: StackFit.expand,
              children: [
                // Video
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _introVideoController!.value.size.width,
                    height: _introVideoController!.value.size.height,
                    child: VideoPlayer(_introVideoController!),
                  ),
                ),
              ],
            ),
          
          // Fondo con textura urbana (solo se muestra cuando se muestra la UI)
          if (_showUI || _hasVideoError)
            Stack(
              fit: StackFit.expand,
              children: [
                // Capa inferior: Fondo oscuro con gradiente (textura de concreto removida)
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF2a2a2a), // Gris carbón claro
                        Color(0xFF1a1a1a), // Gris carbón medio
                        Color(0xFF0f0f0f), // Negro profundo
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                // Capa superior: SafeArea con contenido principal
                SafeArea(
                  child: Column(
                    children: [
                      // Botón de cerrar
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _MetalButton(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.close, color: Colors.white, size: 24),
                            size: 40,
                          ),
                        ),
                      ),
                      // Panel principal con estilo metal oxidado
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Título "WAR PASS"
                              _buildTitle(),
                              const SizedBox(height: 20),
                              // Panel principal con layout dividido (con animación de entrada)
                              _buildMainPanel(currentLevel, maxLevel, currentExp, expNeeded, hasPremium)
                                  .animate()
                                  .slideY(begin: 0.1, end: 0, duration: 600.ms, curve: Curves.easeOut)
                                  .fade(duration: 600.ms, curve: Curves.easeOut),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          
          // Indicador de carga mientras se inicializa el video
          if (!_isVideoInitialized && !_hasVideoError && !_showUI)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  // Fondo de muro de concreto con graffiti y iluminación dramática
  Widget _buildConcreteWallBackground() {
    return Container(
      decoration: BoxDecoration(
        // Base de concreto desgastado
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2a2a2a), // Gris carbón claro
            const Color(0xFF1a1a1a), // Gris carbón medio
            const Color(0xFF0f0f0f), // Negro profundo
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Textura de concreto con grietas (simulada con gradientes)
          CustomPaint(
            painter: ConcreteWallPainter(),
            size: Size.infinite,
          ),
          // Iluminación cenital dramática (farola de calle)
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.5, -0.8),
                radius: 1.5,
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.white.withOpacity(0.05),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.3, 1.0],
              ),
            ),
          ),
          // Sombras alargadas
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.6),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Título grande con estilo Old English/Gótico en placa de metal grabada
  Widget _buildTitle() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      decoration: BoxDecoration(
        // Gradiente vertical metálico (gris oscuro a carbón metálico)
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2a2a2a), // Gris oscuro
            Color(0xFF1a1a1a), // Carbón metálico oscuro
            Color(0xFF0f0f0f), // Negro profundo
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        // Borde grabado estilo hierro con BeveledRectangleBorder
        shape: BoxShape.rectangle,
        border: Border(
          top: BorderSide(
            color: const Color(0xFF5a5a5a), // Gris claro para efecto de luz superior
            width: 2,
          ),
          left: BorderSide(
            color: const Color(0xFF5a5a5a),
            width: 2,
          ),
          right: BorderSide(
            color: const Color(0xFF0a0a0a), // Negro para sombra
            width: 2,
          ),
          bottom: BorderSide(
            color: const Color(0xFF0a0a0a),
            width: 2,
          ),
        ),
        boxShadow: [
          // Sombra exterior profunda
          BoxShadow(
            color: Colors.black.withOpacity(0.9),
            blurRadius: 16,
            offset: const Offset(4, 6),
            spreadRadius: 3,
          ),
          // Sombra interior para efecto grabado
          BoxShadow(
            color: Colors.black.withOpacity(0.7),
            blurRadius: 8,
            offset: const Offset(-2, -2),
            spreadRadius: -3,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Tornillos oxidados de metal en las esquinas
          ..._buildRustyMetalBolts(),
          // Título con estilo Gótico/Old English y efecto Shimmer
          Center(
            child: Shimmer.fromColors(
              baseColor: const Color(0xFFD4AF37), // Color dorado base
              highlightColor: Colors.white, // Color blanco brillante para el efecto
              period: const Duration(milliseconds: 2000), // Duración del ciclo de shimmer
              child: ShaderMask(
                shaderCallback: (bounds) {
                  // Gradiente de oro deslustrado (tarnished gold)
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFD4AF37), // Dorado claro
                      Color(0xFFB8860B), // Dorado medio (deslustrado)
                      Color(0xFF8B6914), // Dorado oscuro (oxidado)
                      Color(0xFFD4AF37), // Dorado claro (resplandor)
                    ],
                    stops: [0.0, 0.3, 0.7, 1.0],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcIn,
                child: Text(
                  'WAR PASS',
                  style: GoogleFonts.pirataOne(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    height: 1.2,
                    shadows: [
                      // Sombra principal profunda
                      Shadow(
                        offset: const Offset(4, 4),
                        blurRadius: 0,
                        color: Colors.black.withOpacity(0.95),
                      ),
                      // Sombra difusa para profundidad
                      Shadow(
                        offset: const Offset(0, 0),
                        blurRadius: 12,
                        color: Colors.black.withOpacity(0.9),
                      ),
                      // Resplandor dorado sutil
                      Shadow(
                        offset: const Offset(-1, -1),
                        blurRadius: 6,
                        color: const Color(0xFFFFD700).withOpacity(0.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Panel principal con layout dividido (nivel a la izquierda, recompensas a la derecha)
  Widget _buildMainPanel(int currentLevel, int maxLevel, int currentExp, int expNeeded, bool hasPremium) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Metal oxidado/desgastado
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3a3a3a), // Gris carbón claro
            Color(0xFF2a2a2a), // Gris carbón medio
            Color(0xFF1a1a1a), // Negro profundo
            Color(0xFF2a2a2a), // Gris carbón medio
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color(0xFF4a4a4a), // Metal oxidado
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.9),
            blurRadius: 12,
            offset: const Offset(4, 6),
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 4,
            offset: const Offset(-2, -2),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Stack(
        children: [
          ..._buildRivets(12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sección izquierda: Indicador de nivel
              SizedBox(
                width: 180,
                child: _buildLevelSection(currentLevel, currentExp, expNeeded),
              ),
              const SizedBox(width: 20),
              // Sección derecha: Carriles de recompensas
              Expanded(
                child: _buildRewardsSection(currentLevel, hasPremium),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Sección de nivel con medidor circular estilo llanta de rayos
  Widget _buildLevelSection(int currentLevel, int currentExp, int expNeeded) {
    final progress = expNeeded > 0 ? (currentExp / expNeeded).clamp(0.0, 1.0) : 0.0;
    final percentage = (progress * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Textura de cuero oscuro o metal desgastado
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1a1a1a), // Negro profundo
            const Color(0xFF0f0f0f), // Casi negro
            const Color(0xFF1a1a1a), // Negro profundo
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        // Bordes ásperos e irregulares (simulados con borderRadius pequeño)
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF3a3a3a).withOpacity(0.6), // Borde desgastado
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.9),
            blurRadius: 8,
            offset: const Offset(3, 4),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LEVEL INDICATOR',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFE8E8E8).withOpacity(0.8), // Blanco hueso desgastado
              letterSpacing: 2.5,
              fontFamily: 'Arial',
            ),
          ),
          const SizedBox(height: 16),
          // Nivel actual con tipografía estilo jersey deportivo
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'LV.',
                style: GoogleFonts.rajdhani(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                currentLevel.toString().padLeft(2, '0'),
                style: GoogleFonts.rajdhani(
                  fontSize: 64, // Muy grande
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF8B0000), // Rojo sangre profundo
                  letterSpacing: 2,
                  shadows: [
                    // Contorno negro grueso
                    Shadow(
                      offset: const Offset(4, 4),
                      blurRadius: 0,
                      color: Colors.black.withOpacity(0.95),
                    ),
                    Shadow(
                      offset: const Offset(-2, -2),
                      blurRadius: 0,
                      color: Colors.black.withOpacity(0.95),
                    ),
                    Shadow(
                      offset: const Offset(2, -2),
                      blurRadius: 0,
                      color: Colors.black.withOpacity(0.95),
                    ),
                    Shadow(
                      offset: const Offset(-2, 2),
                      blurRadius: 0,
                      color: Colors.black.withOpacity(0.95),
                    ),
                    // Resplandor rojo sutil
                    Shadow(
                      offset: const Offset(0, 0),
                      blurRadius: 12,
                      color: const Color(0xFF8B0000).withOpacity(0.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Llanta de rayos (wire wheel) como medidor circular (con animación de rotación)
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Llanta de rayos con cadena envolviendo el rin
                CustomPaint(
                  size: const Size(160, 160),
                  painter: WireWheelPainter(
                    progress: progress,
                    backgroundColor: const Color(0xFF1a1a1a),
                    progressColor: const Color(0xFFD4AF37), // Dorado viejo
                    chainColor: const Color(0xFFC0C0C0), // Plateado cromo para la cadena
                  ),
                )
                    .animate()
                    .rotate(duration: 800.ms, begin: 0, end: 2 * math.pi, curve: Curves.easeOut),
                // Porcentaje en el centro
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: GoogleFonts.rajdhani(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD4AF37), // Dorado viejo
                        shadows: [
                          Shadow(
                            offset: const Offset(2, 2),
                            blurRadius: 4,
                            color: Colors.black.withOpacity(0.9),
                          ),
                          Shadow(
                            offset: const Offset(0, 0),
                            blurRadius: 6,
                            color: const Color(0xFFFFD700).withOpacity(0.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Botón de activar pase (si no tiene premium)
          if (!_gameManager.hasPremium) _buildCompactPremiumButton(),
        ],
      ),
    );
  }

  // Generar datos mock para visualización
  List<BattlePassLevel> _generateMockLevels() {
    final mockLevels = <BattlePassLevel>[];
    
    // Niveles específicos con recompensa de dinero (250)
    final specificMoneyLevels = [1, 2, 6, 7, 8, 11, 12, 16, 17];
    
    // Mapa de imágenes de objetos para niveles específicos (premium/elite)
    final eliteItemImages = {
      3: 'assets/images/ui/icons/glock.png',
      4: 'assets/images/ui/icons/uzi.png',
      5: 'assets/images/lobby/objects/cristalcoin.png',
      9: 'assets/images/ui/icons/mascara.png',
      10: 'assets/images/lobby/objects/cristalcoin.png',
      13: 'assets/images/lobby/objects/cristalcoin.png',
      14: 'assets/images/ui/icons/sombrero.png',
      15: 'assets/images/lobby/objects/cristalcoin.png',
      18: 'assets/images/ui/icons/escop_semi.png',
      19: 'assets/images/ui/icons/deagle-removebg-preview.png',
      20: 'assets/images/lobby/objects/cristalcoin.png',
    };
    
    // Mapa de cantidades para cristalcoin (25 para niveles específicos)
    final crystalCoinAmounts = {
      5: 25,
      10: 25,
      13: 25,
      15: 25,
      20: 25,
    };
    
    // Mapa de imágenes de objetos para niveles free
    final freeItemImages = {
      4: 'assets/images/ui/icons/lentestri.png',
    };
    
    for (int i = 1; i <= 20; i++) {
      final isMoneyLevel = specificMoneyLevels.contains(i);
      final hasEliteItem = eliteItemImages.containsKey(i);
      final hasFreeItem = freeItemImages.containsKey(i);
      final hasCrystalCoin = crystalCoinAmounts.containsKey(i);
      
      mockLevels.add(BattlePassLevel(
        level: i,
        isFreeRewardClaimed: i <= 5 && i % 5 == 0, // Recompensas free cada 5 niveles
        isEliteRewardClaimed: false, // Por ahora ninguna reclamada
        // Free reward: usar imagen de objeto si existe, sino usar diamante cada 5 niveles
        freeRewardImage: hasFreeItem 
            ? freeItemImages[i]!
            : (i % 5 == 0 ? AssetPaths.crystalCoin : ''),
        eliteRewardImage: AssetPaths.crystalCoin, // Todas tienen elite
        // Para niveles específicos, usar la imagen correspondiente
        eliteRewardImagePath: hasEliteItem
            ? eliteItemImages[i]!
            : (isMoneyLevel 
                ? 'assets/images/ui/icons/dinero_pasebatalla.png'
                : null),
        // Cantidad: dinero (250), cristalcoin (25), o null para objetos sin cantidad
        eliteRewardAmount: isMoneyLevel 
            ? 250 
            : (hasCrystalCoin ? crystalCoinAmounts[i] : null),
        // Free reward image path para objetos personalizados
        freeRewardImagePath: hasFreeItem ? freeItemImages[i]! : null,
        // Free reward amount (null para objetos no contables)
        freeRewardAmount: null,
      ));
    }
    
    return mockLevels;
  }

  // Sección de recompensas con timeline horizontal
  Widget _buildRewardsSection(int currentLevel, bool hasPremium) {
    // Usar recompensas reales del gameManager
    final rewards = _gameManager.battlePassRewards;
    // Usar datos mock para visualización (solo para el timeline)
    final mockLevels = _generateMockLevels();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiquetas de los carriles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ELITE PASS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontFamily: 'Arial',
                color: const Color(0xFFD4AF37), // Dorado viejo
                shadows: [
                  Shadow(
                    offset: const Offset(1, 1),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.8),
                  ),
                ],
              ),
            ),
            Text(
              'FREE PASS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontFamily: 'Arial',
                color: const Color(0xFFC0C0C0), // Plateado cromo
                shadows: [
                  Shadow(
                    offset: const Offset(1, 1),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.8),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Carriles de recompensas (Free y Premium) usando datos reales
        if (rewards.isNotEmpty) ...[
          _buildCompactRewardTrack(
            label: 'ELITE PASS',
            color: const Color(0xFFD4AF37), // Dorado
            rewards: rewards,
            currentLevel: currentLevel,
            isPremium: true,
            hasPremium: hasPremium,
          ),
          const SizedBox(height: 12),
          _buildCompactRewardTrack(
            label: 'FREE PASS',
            color: const Color(0xFFC0C0C0), // Plateado
            rewards: rewards,
            currentLevel: currentLevel,
            isPremium: false,
            hasPremium: hasPremium,
          ),
          const SizedBox(height: 12),
        ],
        // Timeline horizontal con ListView.builder y fondo de asfalto
        Container(
          height: 240, // Altura aumentada para dar más espacio
          decoration: BoxDecoration(
            // Fondo de asfalto/tarmac con gradiente oscuro (Gris a Negro)
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF1f1f1f), // Gris oscuro
                const Color(0xFF1a1a1a), // Gris muy oscuro
                const Color(0xFF0f0f0f), // Casi negro
                const Color(0xFF000000), // Negro puro
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF2a2a2a).withOpacity(0.6),
              width: 1.5,
            ),
          ),
          child: Stack(
            children: [
              // Textura de asfalto con efecto de ruido/grano
              Positioned.fill(
                child: CustomPaint(
                  painter: AsphaltTexturePainter(),
                ),
              ),
              // ListView con los nodos de nivel (la cadena ahora está dentro de cada nodo)
              ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: mockLevels.length,
                itemBuilder: (context, index) {
                  final mockLevel = mockLevels[index];
                  return BattlePassLevelNode(
                    level: mockLevel.level,
                    currentLevel: currentLevel,
                    hasPremium: hasPremium,
                    mockLevel: mockLevel, // Pasar el mock level
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.0, 1.0),
                        duration: 400.ms,
                        delay: (index * 50).ms, // Stagger: cada item se anima 50ms después del anterior
                        curve: Curves.easeOut,
                      );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Botón premium estilo manopla/hebilla de cinturón
  Widget _buildCompactPremiumButton() {
    final price = GameManager.battlePassPremiumPrice;
    final hasEnoughCristalcoin = _gameManager.cristalcoin >= price;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: !_isLoading
                ? () {
                    debugPrint('🔘 Botón ACTIVATE ELITE PASS presionado');
                    _showElitePassConfirmationDialog();
                  }
                : null,
            borderRadius: BorderRadius.circular(6),
            child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              // Estilo manopla/hebilla de latón
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: hasEnoughCristalcoin
                    ? [
                        const Color(0xFFCD853F), // Latón claro
                        const Color(0xFF8B6914), // Latón medio
                        const Color(0xFF654321), // Latón oscuro
                        const Color(0xFF8B6914), // Latón medio
                      ]
                    : [
                        const Color(0xFF2a2a2a),
                        const Color(0xFF1a1a1a),
                      ],
                stops: hasEnoughCristalcoin
                    ? const [0.0, 0.3, 0.7, 1.0]
                    : const [0.0, 1.0],
              ),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: hasEnoughCristalcoin
                    ? const Color(0xFFD4AF37).withOpacity(0.8 + _pulseController.value * 0.2)
                    : const Color(0xFF4a4a4a),
                width: 2.5,
              ),
              boxShadow: hasEnoughCristalcoin
                  ? [
                      BoxShadow(
                        color: const Color(0xFFD4AF37).withOpacity(0.4 + _pulseController.value * 0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.8),
                        blurRadius: 6,
                        offset: const Offset(3, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.8),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icono de diamante/cristalcoin
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    AssetPaths.crystalCoin,
                    width: 20,
                    height: 20,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.diamond,
                        color: Color(0xFFD4AF37),
                        size: 20,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'ACTIVATE\nELITE PASS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      fontFamily: 'Arial',
                      color: hasEnoughCristalcoin
                          ? const Color(0xFFE8E8E8) // Blanco hueso
                          : Colors.grey,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 2,
                          color: Colors.black.withOpacity(0.8),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }

  // Carril compacto de recompensas con hexágonos
  Widget _buildCompactRewardTrack({
    required String label,
    required Color color,
    required List<BattlePassReward> rewards,
    required int currentLevel,
    required bool isPremium,
    required bool hasPremium,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiqueta del carril
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                fontFamily: 'Arial',
                color: color,
                shadows: [
                  Shadow(
                    offset: const Offset(2, 2),
                    blurRadius: 4,
                    color: Colors.black.withOpacity(0.8),
                  ),
                ],
              ),
            ),
            if (isPremium && !hasPremium) ...[
              const SizedBox(width: 8),
              _buildThematicLock(), // Candado temático
            ],
          ],
        ),
        const SizedBox(height: 12),
        // Barra de progreso superior
        _buildProgressDots(rewards.length, currentLevel, color),
        const SizedBox(height: 8),
        // Recompensas en hexágonos
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: rewards.length,
            itemBuilder: (context, index) {
              final reward = rewards[index];
              final rewardData = isPremium ? reward.premium : reward.free;
              if (rewardData == null) return const SizedBox(width: 80);

              final isUnlocked = reward.level <= currentLevel;
              final isLocked = isPremium && !hasPremium;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildHexagonReward(
                  rewardData: rewardData,
                  level: reward.level,
                  isUnlocked: isUnlocked,
                  isLocked: isLocked,
                  color: color,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Barra de progreso inferior
        _buildProgressDots(rewards.length, currentLevel, color),
      ],
    );
  }

  // Cadena de metal como barra de progreso
  Widget _buildProgressDots(int total, int currentLevel, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (index) {
        final isFilled = index < currentLevel;
        final isPremium = color == const Color(0xFFD4AF37); // Dorado para premium
        
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: CustomPaint(
            size: const Size(8, 8),
            painter: ChainLinkPainter(
              isFilled: isFilled,
              isPremium: isPremium,
              color: isFilled 
                  ? (isPremium ? const Color(0xFFD4AF37) : const Color(0xFFC0C0C0)) // Dorado o plateado
                  : const Color(0xFF3a3a3a), // Metal oxidado
            ),
          ),
        );
      }),
    );
  }

  // Recompensa en forma de hexágono
  Widget _buildHexagonReward({
    required RewardData rewardData,
    required int level,
    required bool isUnlocked,
    required bool isLocked,
    required Color color,
  }) {
    return GestureDetector(
      onTap: isUnlocked && !isLocked ? () => _claimReward(level, false) : null,
      child: MouseRegion(
        cursor: isUnlocked && !isLocked ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 80,
          height: 80,
          child: CustomPaint(
            painter: HexagonPainter(
              color: isUnlocked && !isLocked ? color : Colors.grey.withOpacity(0.3),
              borderColor: isUnlocked && !isLocked ? color : Colors.grey,
              isLocked: isLocked,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildRewardIcon(rewardData, isLocked),
                  const SizedBox(height: 4),
                  Text(
                    _formatRewardShort(rewardData),
                    style: TextStyle(
                      fontSize: 9,
                      color: isUnlocked && !isLocked ? Colors.white : Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatRewardShort(RewardData reward) {
    if (reward.type == 'money') {
      return '💰${reward.amount}';
    } else if (reward.type == 'diamonds') {
      return '💎${reward.amount}';
    } else if (reward.item != null) {
      return reward.item!.name.length > 8
          ? '${reward.item!.name.substring(0, 8)}...'
          : reward.item!.name;
    }
    return 'Item';
  }

  // Indicador de nivel estilo contador de explosivos
  Widget _buildLevelIndicator(int currentLevel, int maxLevel) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1a2a1a),
            Color(0xFF0a0a0a),
            Color(0xFF1a1a1a),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF4a5a4a).withOpacity(0.8),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          ..._buildRivets(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  Text(
                    'NIVEL',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B0000),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentLevel.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Courier',
                      color: const Color(0xFF00FF00), // Verde neón
                      shadows: [
                        Shadow(
                          offset: const Offset(0, 0),
                          blurRadius: 8,
                          color: const Color(0xFF00FF00).withOpacity(0.8),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: 2,
                  height: 60,
                  color: const Color(0xFF4a5a4a),
                ),
              ),
              Column(
                children: [
                  Text(
                    'MÁX',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B0000),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    maxLevel.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Courier',
                      color: const Color(0xFF666666), // Gris
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Barra de progreso estilo manómetro industrial
  Widget _buildProgressGauge(int currentExp, int expNeeded, int currentLevel) {
    final progress = expNeeded > 0 ? (currentExp / expNeeded).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2d3e2d),
            Color(0xFF1a2a1a),
            Color(0xFF1a1a1a),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF4a5a4a).withOpacity(0.8),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          ..._buildRivets(12),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'XP',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B0000),
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    '$currentExp / $expNeeded',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00FF00), // Verde neón
                      fontFamily: 'Courier',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Barra de progreso con efecto digital defectuoso
              Container(
                height: 35,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF4a5a4a),
                    width: 2,
                  ),
                ),
                child: Stack(
                  children: [
                    // Fondo con líneas digitales
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: DigitalProgressPainter(
                            progress: progress,
                            pulseValue: _pulseController.value,
                          ),
                        );
                      },
                    ),
                    // Barra de progreso
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF00FF00), // Verde neón
                              const Color(0xFF008800), // Verde oscuro
                            ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00FF00).withOpacity(0.6),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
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

  // Botón premium estilo botón de emergencia
  Widget _buildPremiumButton() {
    final price = GameManager.battlePassPremiumPrice;
    final hasEnoughCristalcoin = _gameManager.cristalcoin >= price;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return GestureDetector(
          onTap: hasEnoughCristalcoin && !_isLoading
              ? () => _buyPremiumBattlePass(false)
              : null,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: hasEnoughCristalcoin
                    ? [
                        const Color(0xFF8B0000), // Rojo sangre
                        const Color(0xFF5a0000), // Rojo muy oscuro
                        const Color(0xFF3a0000), // Casi negro rojizo
                      ]
                    : [
                        const Color(0xFF2a2a2a),
                        const Color(0xFF1a1a1a),
                      ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasEnoughCristalcoin
                    ? const Color(0xFFFF0000).withOpacity(0.8 + _pulseController.value * 0.2)
                    : const Color(0xFF4a4a4a),
                width: 3,
              ),
              boxShadow: hasEnoughCristalcoin
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF0000).withOpacity(0.4 + _pulseController.value * 0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.8),
                        blurRadius: 6,
                        offset: const Offset(2, 3),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.8),
                        blurRadius: 6,
                        offset: const Offset(2, 3),
                      ),
                    ],
            ),
            child: Stack(
              children: [
                ..._buildRivets(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icono de cristalcoin
                    Image.asset(
                      AssetPaths.crystalCoin,
                      width: 40,
                      height: 40,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.diamond,
                          color: Color(0xFF00BFFF),
                          size: 40,
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ACTIVAR PASE ÉLITE',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            color: hasEnoughCristalcoin
                                ? const Color(0xFFFFD700) // Dorado
                                : Colors.grey,
                            shadows: [
                              Shadow(
                                offset: const Offset(2, 2),
                                blurRadius: 4,
                                color: Colors.black.withOpacity(0.9),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$price CRISTALCOIN',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: hasEnoughCristalcoin
                                ? const Color(0xFF00BFFF) // Cian neón
                                : Colors.grey,
                            fontFamily: 'Courier',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  // Carril individual de recompensas
  Widget _buildRewardTrack({
    required String label,
    required Color color,
    required List<BattlePassReward> rewards,
    required int currentLevel,
    required bool isPremium,
    required bool hasPremium,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2d3e2d),
            Color(0xFF1a2a1a),
            Color(0xFF1a1a1a),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF4a5a4a).withOpacity(0.8),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          ..._buildRivets(12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Etiqueta del carril
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: color,
                      ),
                    ),
                  ),
                  if (isPremium && !hasPremium) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.lock, color: Colors.grey, size: 20),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              // Recompensas en scroll horizontal
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: rewards.length,
                  itemBuilder: (context, index) {
                    final reward = rewards[index];
                    final rewardData = isPremium ? reward.premium : reward.free;
                    if (rewardData == null) return const SizedBox.shrink();

                    final isUnlocked = reward.level <= currentLevel;
                    final isLocked = isPremium && !hasPremium;

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _buildRewardBox(
                        rewardData: rewardData,
                        level: reward.level,
                        isUnlocked: isUnlocked,
                        isLocked: isLocked,
                        color: color,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Caja individual de recompensa
  Widget _buildRewardBox({
    required RewardData rewardData,
    required int level,
    required bool isUnlocked,
    required bool isLocked,
    required Color color,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: isUnlocked && !isLocked ? () => _claimReward(level, false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isUnlocked && !isLocked
                  ? [
                      color.withOpacity(0.3),
                      color.withOpacity(0.1),
                    ]
                  : [
                      const Color(0xFF2a2a2a),
                      const Color(0xFF1a1a1a),
                    ],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isUnlocked && !isLocked
                  ? color
                  : const Color(0xFF4a4a4a),
              width: 2,
            ),
            boxShadow: isUnlocked && !isLocked
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              // Remaches pequeños
              Positioned(top: 2, left: 2, child: _buildSmallRivet()),
              Positioned(top: 2, right: 2, child: _buildSmallRivet()),
              Positioned(bottom: 2, left: 2, child: _buildSmallRivet()),
              Positioned(bottom: 2, right: 2, child: _buildSmallRivet()),
              // Contenido
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Nv.$level',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked && !isLocked ? color : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildRewardIcon(rewardData, isLocked),
                    const SizedBox(height: 4),
                    Text(
                      _formatReward(rewardData),
                      style: TextStyle(
                        fontSize: 10,
                        color: isUnlocked && !isLocked ? Colors.white : Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isLocked)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(Icons.lock, color: Colors.grey, size: 30),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardIcon(RewardData reward, bool isLocked) {
    if (isLocked) {
      return const Icon(Icons.lock, color: Colors.grey, size: 24);
    }

    switch (reward.type) {
      case 'money':
        return Image.asset(
          AssetPaths.dineroPaseBatalla,
          width: 32,
          height: 32,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback al ícono si la imagen no se puede cargar
            print('Error cargando imagen dinero_pasebatalla: $error');
            return const Icon(Icons.attach_money, color: Color(0xFFFFEB3B), size: 24);
          },
        );
      case 'diamonds':
        return const Icon(Icons.diamond, color: Color(0xFF00BFFF), size: 24);
      default:
        return const Icon(Icons.inventory_2, color: Colors.white, size: 24);
    }
  }

  String _formatReward(RewardData reward) {
    if (reward.type == 'money') {
      return '💰 ${reward.amount}';
    } else if (reward.type == 'diamonds') {
      return '💎 ${reward.amount}';
    } else if (reward.item != null) {
      return reward.item!.name;
    }
    return 'Item';
  }

  // Tornillos oxidados de metal para placa grabada
  List<Widget> _buildRustyMetalBolts() {
    return [
      Positioned(top: 6, left: 6, child: _buildRustyMetalBolt()),
      Positioned(top: 6, right: 6, child: _buildRustyMetalBolt()),
      Positioned(bottom: 6, left: 6, child: _buildRustyMetalBolt()),
      Positioned(bottom: 6, right: 6, child: _buildRustyMetalBolt()),
    ];
  }

  Widget _buildRustyMetalBolt() {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        // Gradiente radial para efecto de tornillo metálico oxidado
        gradient: RadialGradient(
          colors: [
            const Color(0xFF8B6914), // Óxido claro (parte superior)
            const Color(0xFF654321), // Óxido medio
            const Color(0xFF4a2c1a), // Óxido oscuro
            const Color(0xFF2a1a0a), // Óxido muy oscuro (sombra)
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withOpacity(0.9),
          width: 1.5,
        ),
        boxShadow: [
          // Sombra exterior profunda
          BoxShadow(
            color: Colors.black.withOpacity(0.95),
            blurRadius: 4,
            offset: const Offset(2, 3),
            spreadRadius: 1,
          ),
          // Resplandor de óxido sutil
          BoxShadow(
            color: const Color(0xFF8B6914).withOpacity(0.3),
            blurRadius: 3,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Cabeza del tornillo (cruz/Phillips)
          CustomPaint(
            size: const Size(20, 20),
            painter: ScrewHeadPainter(),
          ),
          // Centro oscuro del tornillo
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  // Remaches estilo bala para placa de metal (mantener para otros usos)
  List<Widget> _buildBulletRivets() {
    return [
      Positioned(top: 4, left: 4, child: _buildBulletRivet()),
      Positioned(top: 4, right: 4, child: _buildBulletRivet()),
      Positioned(bottom: 4, left: 4, child: _buildBulletRivet()),
      Positioned(bottom: 4, right: 4, child: _buildBulletRivet()),
    ];
  }

  Widget _buildBulletRivet() {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            const Color(0xFF6a6a6a), // Metal claro
            const Color(0xFF3a3a3a), // Metal oscuro
            const Color(0xFF1a1a1a), // Sombra
          ],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withOpacity(0.8),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.9),
            blurRadius: 3,
            offset: const Offset(2, 2),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.1),
            blurRadius: 2,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  // Remaches para contenedores
  List<Widget> _buildRivets(double size) {
    return [
      Positioned(top: 2, left: 2, child: _buildRivet(size)),
      Positioned(top: 2, right: 2, child: _buildRivet(size)),
      Positioned(bottom: 2, left: 2, child: _buildRivet(size)),
      Positioned(bottom: 2, right: 2, child: _buildRivet(size)),
    ];
  }

  Widget _buildRivet(double size) {
    return Container(
      width: size,
      height: size,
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
    );
  }

  Widget _buildSmallRivet() {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0xFF6a6a6a),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withOpacity(0.5),
          width: 0.5,
        ),
      ),
    );
  }

  // Widget para separador de alambre de púas
  Widget _buildBarbedWireSeparator() {
    return CustomPaint(
      size: const Size(double.infinity, 20),
      painter: BarbedWirePainter(),
    );
  }

  // Widget para candado temático (candado de combinación o esposas)
  Widget _buildThematicLock() {
    return CustomPaint(
      size: const Size(16, 16),
      painter: ThematicLockPainter(),
    );
  }

  void _showElitePassConfirmationDialog() {
    final price = GameManager.battlePassPremiumPrice;
    final hasEnoughCristalcoin = _gameManager.cristalcoin >= price;
    final currentCristalcoin = _gameManager.cristalcoin;
    
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1a1a1a),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFC5A059),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mensaje de confirmación
              Text(
                '¿Estás seguro de querer activarlo?',
                style: GoogleFonts.pirataOne(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              // Mensaje de advertencia si no tiene suficientes diamantes
              if (!hasEnoughCristalcoin) ...[
                const SizedBox(height: 12),
                Text(
                  'Te faltan ${price - currentCristalcoin} diamantes',
                  style: GoogleFonts.pirataOne(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFFF6B6B), // Rojo claro
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              // Botones
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Botón No (rojo)
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B0000), // Rojo oscuro
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: Text(
                      'No',
                      style: GoogleFonts.pirataOne(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Botón Pagar (amarillo) - deshabilitado si no tiene suficientes diamantes
                  ElevatedButton(
                    onPressed: hasEnoughCristalcoin
                        ? () {
                            Navigator.of(context).pop();
                            _buyPremiumBattlePass(false);
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasEnoughCristalcoin
                          ? const Color(0xFFFFD700) // Amarillo
                          : const Color(0xFF4a4a4a), // Gris si está deshabilitado
                      foregroundColor: hasEnoughCristalcoin
                          ? Colors.black
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Pagar $price',
                          style: GoogleFonts.pirataOne(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: hasEnoughCristalcoin
                                ? Colors.black
                                : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset(
                          AssetPaths.crystalCoin,
                          width: 24,
                          height: 24,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.diamond,
                              color: hasEnoughCristalcoin
                                  ? Colors.black
                                  : Colors.grey,
                              size: 24,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _buyPremiumBattlePass(bool isPlus) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final result = isPlus
        ? await _gameManager.buyPremiumBattlePassPlus()
        : await _gameManager.buyPremiumBattlePass();

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? ''),
          backgroundColor: result['success'] == true ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _claimReward(int level, bool isPremium) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final result = await _gameManager.claimReward(level, isPremium);

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? ''),
          backgroundColor: result['success'] == true ? Colors.green : Colors.red,
        ),
      );
    }
  }
}

// Botón de metal genérico
class _MetalButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  final double size;

  const _MetalButton({
    required this.onTap,
    required this.child,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2d3e2d),
              Color(0xFF1a2a1a),
              Color(0xFF1a1a1a),
            ],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFF4a5a4a).withOpacity(0.8),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.8),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

// Painter para medidor circular de progreso
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  CircularProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Círculo de fondo
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Arco de progreso
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Comienza desde arriba
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Painter para hexágono
class HexagonPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  final bool isLocked;

  HexagonPainter({
    required this.color,
    required this.borderColor,
    this.isLocked = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi / 3) - (math.pi / 6);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Relleno
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Borde
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, borderPaint);

    // Efecto de bloqueo
    if (isLocked) {
      final lockPaint = Paint()
        ..color = Colors.black.withOpacity(0.6)
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, lockPaint);
    }
  }

  @override
  bool shouldRepaint(HexagonPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.isLocked != isLocked;
  }
}


// Painter para el efecto de barra de progreso digital defectuosa
class DigitalProgressPainter extends CustomPainter {
  final double progress;
  final double pulseValue;

  DigitalProgressPainter({
    required this.progress,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00FF00).withOpacity(0.3)
      ..strokeWidth = 1;

    // Líneas digitales intermitentes
    for (int i = 0; i < 10; i++) {
      if ((i + (pulseValue * 10).toInt()) % 3 == 0) {
        canvas.drawLine(
          Offset(i * size.width / 10, 0),
          Offset(i * size.width / 10, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DigitalProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.pulseValue != pulseValue;
  }
}

// Painter para muro de concreto con grietas y graffiti
class ConcreteWallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    // Simular grietas en el concreto
    paint.color = Colors.black.withOpacity(0.3);
    paint.strokeWidth = 1.5;
    paint.style = PaintingStyle.stroke;
    
    // Grietas verticales
    final crack1 = Path()
      ..moveTo(size.width * 0.2, 0)
      ..lineTo(size.width * 0.22, size.height * 0.3)
      ..lineTo(size.width * 0.18, size.height * 0.6)
      ..lineTo(size.width * 0.2, size.height);
    canvas.drawPath(crack1, paint);
    
    final crack2 = Path()
      ..moveTo(size.width * 0.7, 0)
      ..lineTo(size.width * 0.72, size.height * 0.4)
      ..lineTo(size.width * 0.68, size.height * 0.8)
      ..lineTo(size.width * 0.7, size.height);
    canvas.drawPath(crack2, paint);
    
    // Simular graffiti desaturado (tags en escala de grises)
    paint.color = Colors.grey.withOpacity(0.15);
    paint.strokeWidth = 2;
    
    // Tags de graffiti (simplificados)
    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.2),
      Offset(size.width * 0.15, size.height * 0.25),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.85, size.height * 0.3),
      Offset(size.width * 0.9, size.height * 0.35),
      paint,
    );
    
    // Manchas de humedad
    paint.color = Colors.black.withOpacity(0.2);
    paint.style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.3, size.height * 0.7),
        width: size.width * 0.1,
        height: size.height * 0.15,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(ConcreteWallPainter oldDelegate) => false;
}

// Painter para llanta de rayos (wire wheel) con cadena envolviendo el rin
class WireWheelPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;
  final Color chainColor;

  WireWheelPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    required this.chainColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 6;
    final innerRadius = size.width / 2 - 20;
    final hubRadius = 18.0;
    
    // Rin exterior (círculo exterior de la llanta)
    final rimPaint = Paint()
      ..color = const Color(0xFF2a2a2a) // Metal oscuro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, outerRadius, rimPaint);
    
    // Rin interior (círculo interior)
    final innerRimPaint = Paint()
      ..color = const Color(0xFF3a3a3a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, innerRadius, innerRimPaint);
    
    // Rayos de la llanta (muchos rayos estilo wire wheel)
    final spokePaint = Paint()
      ..color = const Color(0xFF4a4a4a) // Metal gris
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    
    // Dibujar muchos rayos (20-24 rayos para efecto realista)
    final numSpokes = 20;
    for (int i = 0; i < numSpokes; i++) {
      final angle = (i * 2 * math.pi / numSpokes) - (math.pi / 2);
      final startX = center.dx + hubRadius * math.cos(angle);
      final startY = center.dy + hubRadius * math.sin(angle);
      final endX = center.dx + innerRadius * math.cos(angle);
      final endY = center.dy + innerRadius * math.sin(angle);
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        spokePaint,
      );
    }
    
    // Cadena envolviendo el rin para mostrar progreso
    final chainPaint = Paint()
      ..color = chainColor // Plateado cromo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius - 2),
      -math.pi / 2, // Comienza desde arriba
      sweepAngle,
      false,
      chainPaint,
    );
    
    // Efecto de cadena: dibujar eslabones a lo largo del arco
    final numLinks = (sweepAngle / (math.pi / 8)).round();
    for (int i = 0; i < numLinks; i++) {
      final linkAngle = -math.pi / 2 + (i.toDouble() * sweepAngle / numLinks);
      final linkX = center.dx + (outerRadius - 2) * math.cos(linkAngle);
      final linkY = center.dy + (outerRadius - 2) * math.sin(linkAngle);
      
      // Dibujar pequeño círculo para simular eslabón
      final linkPaint = Paint()
        ..color = progressColor // Dorado para los eslabones
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(linkX, linkY), 3, linkPaint);
    }
    
    // Centro de la llanta (hub) con detalle
    final hubPaint = Paint()
      ..color = const Color(0xFF1a1a1a)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, hubRadius, hubPaint);
    
    final hubBorderPaint = Paint()
      ..color = progressColor // Dorado
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, hubRadius, hubBorderPaint);
    
    // Detalle del hub (círculo interior)
    final hubInnerPaint = Paint()
      ..color = const Color(0xFF2a2a2a)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, hubRadius - 4, hubInnerPaint);
  }

  @override
  bool shouldRepaint(WireWheelPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Painter para volante de lowrider (chain steering wheel) - mantener para otros usos
class LowriderWheelPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  LowriderWheelPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    
    // Círculo exterior (rin de la llanta)
    final rimPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawCircle(center, radius, rimPaint);
    
    // Rayos del volante (spokes) - estilo lowrider
    final spokePaint = Paint()
      ..color = const Color(0xFF3a3a3a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final startX = center.dx + (radius - 20) * math.cos(angle);
      final startY = center.dy + (radius - 20) * math.sin(angle);
      final endX = center.dx + (radius - 8) * math.cos(angle);
      final endY = center.dy + (radius - 8) * math.sin(angle);
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        spokePaint,
      );
    }
    
    // Barra de progreso alrededor del rin (cadena dorada)
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Comienza desde arriba
      sweepAngle,
      false,
      progressPaint,
    );
    
    // Centro del volante (hub)
    final hubPaint = Paint()
      ..color = const Color(0xFF2a2a2a)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 12, hubPaint);
    
    final hubBorderPaint = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, 12, hubBorderPaint);
  }

  @override
  bool shouldRepaint(LowriderWheelPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Painter para eslabón de cadena
class ChainLinkPainter extends CustomPainter {
  final bool isFilled;
  final bool isPremium;
  final Color color;

  ChainLinkPainter({
    required this.isFilled,
    required this.isPremium,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Dibujar eslabón de cadena (forma de "8")
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;
    
    // Círculo superior del eslabón
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius * 0.5),
      radius,
      paint,
    );
    
    // Círculo inferior del eslabón
    canvas.drawCircle(
      Offset(center.dx, center.dy + radius * 0.5),
      radius,
      paint,
    );
    
    // Si está lleno, rellenar
    if (isFilled) {
      final fillPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(center.dx, center.dy - radius * 0.5),
        radius,
        fillPaint,
      );
      canvas.drawCircle(
        Offset(center.dx, center.dy + radius * 0.5),
        radius,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ChainLinkPainter oldDelegate) {
    return oldDelegate.isFilled != isFilled || oldDelegate.color != color;
  }
}

// Painter para alambre de púas
class BarbedWirePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6a6a6a) // Metal oxidado
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    // Línea principal del alambre
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
    
    // Púas del alambre
    for (double x = 0; x < size.width; x += 30) {
      final path = Path()
        ..moveTo(x, size.height / 2)
        ..lineTo(x + 5, size.height / 2 - 8)
        ..lineTo(x + 10, size.height / 2)
        ..lineTo(x + 5, size.height / 2 + 8)
        ..close();
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(BarbedWirePainter oldDelegate) => false;
}

// Painter para candado temático
class ThematicLockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6a6a6a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final center = Offset(size.width / 2, size.height / 2);
    
    // Cuerpo del candado (rectángulo redondeado)
    final lockRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.7,
        height: size.height * 0.7,
      ),
      const Radius.circular(2),
    );
    canvas.drawRRect(lockRect, paint);
    
    // Arco del candado (parte superior)
    final arcRect = Rect.fromLTWH(
      center.dx - size.width * 0.35,
      center.dy - size.height * 0.5,
      size.width * 0.7,
      size.height * 0.4,
    );
    canvas.drawArc(arcRect, 0, math.pi, false, paint);
    
    // Ojo de la cerradura (círculo pequeño)
    paint.style = PaintingStyle.fill;
    paint.color = Colors.black.withOpacity(0.6);
    canvas.drawCircle(center, 2, paint);
  }

  @override
  bool shouldRepaint(ThematicLockPainter oldDelegate) => false;
}

// Painter para cabeza de tornillo (cruz Phillips)
class ScrewHeadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    
    final center = Offset(size.width / 2, size.height / 2);
    final length = size.width * 0.3;
    
    // Cruz Phillips (dos líneas perpendiculares)
    // Línea vertical
    canvas.drawLine(
      Offset(center.dx, center.dy - length),
      Offset(center.dx, center.dy + length),
      paint,
    );
    // Línea horizontal
    canvas.drawLine(
      Offset(center.dx - length, center.dy),
      Offset(center.dx + length, center.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(ScrewHeadPainter oldDelegate) => false;
}

// Widget para nodo de nivel en el timeline del pase de batalla
class BattlePassLevelNode extends StatelessWidget {
  final int level;
  final int currentLevel;
  final bool hasPremium;
  final RewardData? eliteReward;
  final RewardData? freeReward;
  final BattlePassLevel? mockLevel; // Datos mock opcionales

  const BattlePassLevelNode({
    super.key,
    required this.level,
    required this.currentLevel,
    required this.hasPremium,
    this.eliteReward,
    this.freeReward,
    this.mockLevel,
  });

  ItemState _getItemState(bool isElite, bool isUnlocked) {
    if (!isUnlocked) {
      return ItemState.locked;
    }
    if (isElite && !hasPremium) {
      return ItemState.locked;
    }
    
    // Usar datos mock si están disponibles
    if (mockLevel != null) {
      if (isElite && mockLevel!.isEliteRewardClaimed) {
        return ItemState.claimed;
      }
      if (!isElite && mockLevel!.isFreeRewardClaimed) {
        return ItemState.claimed;
      }
    }
    
    // TODO: Verificar si ya fue reclamado usando datos reales
    // Por ahora asumimos que si está desbloqueado, está disponible para reclamar
    return ItemState.unlockable;
  }
  
  bool _hasEliteReward() {
    if (mockLevel != null) {
      return mockLevel!.eliteRewardImage.isNotEmpty;
    }
    return eliteReward != null;
  }
  
  bool _hasFreeReward() {
    if (mockLevel != null) {
      return mockLevel!.freeRewardImage.isNotEmpty;
    }
    return freeReward != null;
  }

  // Slot Elite (Top) con borde dorado
  Widget _buildEliteSlot(bool isUnlocked, {double? height}) {
    final isLocked = !isUnlocked || !hasPremium;
    final state = _getItemState(true, isUnlocked);

    // Si hay RewardItemCard, renderizarlo fuera del Shimmer para preservar colores
    if (mockLevel?.eliteRewardImagePath != null && mockLevel!.eliteRewardImagePath!.isNotEmpty) {
      return Container(
        width: 100,
        height: height ?? 100,
        decoration: BoxDecoration(
          color: Colors.transparent, // Transparente para que RewardItemCard sea visible
          borderRadius: BorderRadius.circular(6),
          // Borde de oro (gradiente)
          border: Border.all(
            width: 3,
            color: isLocked
                ? const Color(0xFF4a4a4a)
                : const Color(0xFFD4AF37), // Dorado
          ),
          boxShadow: [
            // Sombra externa
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: RewardItemCard(
          state: state,
          isElite: true,
          showBorder: false,
          imagePath: mockLevel!.eliteRewardImagePath,
          amount: mockLevel!.eliteRewardAmount,
          level: level,
        ),
      );
    }

    // Si no hay RewardItemCard, usar el diseño por defecto con Shimmer
    return Shimmer.fromColors(
      baseColor: isLocked
          ? const Color(0xFF4a4a4a)
          : const Color(0xFFD4AF37), // Color dorado base
      highlightColor: Colors.white, // Color blanco brillante para el efecto
      period: const Duration(milliseconds: 2000), // Duración del ciclo de shimmer
      enabled: !isLocked, // Solo activar shimmer si no está bloqueado
      child: Container(
        width: 100,
        height: height ?? 100,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLocked
                ? [
                    const Color(0xFF1a1a1a),
                    const Color(0xFF0f0f0f),
                  ]
                : [
                    const Color(0xFF2a2a2a),
                    const Color(0xFF1a1a1a),
                  ],
          ),
          borderRadius: BorderRadius.circular(6),
          // Borde de oro (gradiente)
          border: Border.all(
            width: 3,
            color: isLocked
                ? const Color(0xFF4a4a4a)
                : const Color(0xFFD4AF37), // Dorado
          ),
        boxShadow: [
          // Glow interno sutil
          if (!isLocked)
            BoxShadow(
              color: const Color(0xFFD4AF37).withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: -2,
            ),
          // Sombra externa
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
              child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      // Columna izquierda: Diamante con contador 20
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Imagen de cristal (cristalcoin)
                            Image.asset(
                              AssetPaths.crystalCoin,
                              width: 50,
                              height: 50,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.diamond,
                                  color: Color(0xFF00BFFF),
                                  size: 36,
                                );
                              },
                            ),
                            const SizedBox(height: 2),
                            // Contador: 20 para Elite
                            Text(
                              '20',
                              style: GoogleFonts.rajdhani(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(1, 1),
                                    blurRadius: 2,
                                    color: Colors.black.withOpacity(0.8),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Columna derecha: Dinero con contador 200
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Imagen de dinero (dinero)
                            Image.asset(
                              AssetPaths.moneyIcon,
                              width: 50,
                              height: 50,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.attach_money,
                                  color: Color(0xFFFFEB3B),
                                  size: 36,
                                );
                              },
                            ),
                            const SizedBox(height: 2),
                            // Contador: 200 para Elite
                            Text(
                              '200',
                              style: GoogleFonts.rajdhani(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(1, 1),
                                    blurRadius: 2,
                                    color: Colors.black.withOpacity(0.8),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
            ),
          // Gradiente de borde dorado (simulado con overlay) - SOLO si NO hay RewardItemCard
          if (!isLocked && (mockLevel?.eliteRewardImagePath == null || mockLevel!.eliteRewardImagePath!.isEmpty))
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFFFD700).withOpacity(0.2), // Amarillo brillante
                    const Color(0xFFD4AF37).withOpacity(0.1), // Dorado
                    const Color(0xFF8B6914).withOpacity(0.2), // Dorado oscuro
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          // Candado solo si no hay imagen específica (RewardItemCard maneja su propio candado)
          if (state != ItemState.claimed && 
              (mockLevel?.eliteRewardImagePath == null || mockLevel!.eliteRewardImagePath!.isEmpty))
            Positioned(
              bottom: 4,
              right: 4,
              child: Image.asset(
                AssetPaths.lockIcon,
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Si la imagen no carga, mostrar el painter como fallback
                  return CustomPaint(
                    size: const Size(32, 32),
                    painter: BrassPadlockPainter(),
                  );
                },
              ),
            ),
        ],
      ),
      ),
    );
  }

  // Slot Free (Bottom) con borde de hierro oxidado
  Widget _buildFreeSlot(bool isUnlocked, {double? height}) {
    final isLocked = !isUnlocked;
    final state = _getItemState(false, isUnlocked);

    // Si hay RewardItemCard para free reward, renderizarlo fuera del diseño por defecto
    if (mockLevel?.freeRewardImagePath != null && mockLevel!.freeRewardImagePath!.isNotEmpty) {
      return Container(
        width: 100,
        height: height ?? 100,
        decoration: BoxDecoration(
          color: Colors.transparent, // Transparente para que RewardItemCard sea visible
          borderRadius: BorderRadius.circular(6),
          // Borde de hierro oxidado o plata opaca
          border: Border.all(
            width: 2.5,
            color: isLocked
                ? const Color(0xFF4a4a4a)
                : const Color(0xFF6a6a6a), // Hierro oxidado / plata opaca
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: RewardItemCard(
          state: state,
          isElite: false,
          showBorder: false,
          imagePath: mockLevel!.freeRewardImagePath,
          amount: mockLevel!.freeRewardAmount,
          level: level,
        ),
      );
    }

    // Si no hay RewardItemCard, usar el diseño por defecto con diamante
    return Container(
      width: 100,
      height: height ?? 100,
      decoration: BoxDecoration(
        // Fondo oscuro
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLocked
              ? [
                  const Color(0xFF1a1a1a),
                  const Color(0xFF0f0f0f),
                ]
              : [
                  const Color(0xFF3a3a3a), // Hierro oxidado claro
                  const Color(0xFF2a2a2a), // Hierro oxidado medio
                  const Color(0xFF1a1a1a), // Hierro oxidado oscuro
                ],
        ),
        borderRadius: BorderRadius.circular(6),
        // Borde de hierro oxidado o plata opaca
        border: Border.all(
          width: 2.5,
          color: isLocked
              ? const Color(0xFF4a4a4a)
              : const Color(0xFF6a6a6a), // Hierro oxidado / plata opaca
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Textura de óxido (opcional, sutil)
          if (!isLocked)
            LayoutBuilder(
              builder: (context, constraints) {
                return CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: RustTexturePainter(),
                );
              },
            ),
          // Contenido: Imagen de cristal con contador
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Imagen de cristal (cristalcoin)
                Image.asset(
                  AssetPaths.crystalCoin,
                  width: 60,
                  height: 60,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.diamond,
                      color: Color(0xFF00BFFF),
                      size: 44,
                    );
                  },
                ),
                const SizedBox(height: 3),
                // Contador: 10 para Free
                Text(
                  '10',
                  style: GoogleFonts.rajdhani(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: const Offset(1, 1),
                        blurRadius: 2,
                        color: Colors.black.withOpacity(0.8),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Candado en el borde inferior derecho si no está reclamado
          if (state != ItemState.claimed)
            Positioned(
              bottom: 4,
              right: 4,
              child: Image.asset(
                AssetPaths.lockIcon,
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Si la imagen no carga, mostrar el painter como fallback
                  return CustomPaint(
                    size: const Size(32, 32),
                    painter: BrassPadlockPainter(),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUnlocked = level <= currentLevel;

    return Container(
      width: 180.0, // Ancho fijo para cada nodo (50% más de espacio: 120 * 1.5 = 180)
      margin: const EdgeInsets.symmetric(horizontal: 0), // Sin padding horizontal para conexión continua
      height: 300, // Altura fija aumentada para casillas más grandes (240 * 1.25 = 300)
      child: Stack(
        children: [
          // Layer 1 (Back): Segmento de cadena horizontal que se conecta con los nodos adyacentes
          Positioned.fill(
            child: CustomPaint(
              painter: HorizontalChainSegmentPainter(
                isUnlocked: isUnlocked,
                nodeWidth: 180.0,
                containerHeight: 300,
              ),
            ),
          ),
          // Layer 2 (Front): Contenido del nodo con estructura "Mirror Grid" estricta
          Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // Part A (Top/Elite): Expanded(flex: 2) - SIEMPRE presente
              Expanded(
                flex: 2,
                child: _hasEliteReward()
                    ? Center(
                        child: SizedBox(
                          width: 100,
                          height: 100,
                          child: _buildEliteSlot(isUnlocked, height: 100),
                        ),
                      )
                    : const SizedBox(), // Placeholder invisible si no hay recompensa
              ),
              
              // Part B (Center/Chain): Container con altura fija para la cadena
              Container(
                height: 40,
                width: double.infinity,
                alignment: Alignment.center,
                child: Stack(
                  children: [
                    // Línea horizontal continua gris oscura en el centro
                    Positioned.fill(
                      child: CustomPaint(
                        painter: HorizontalChainLinePainter(),
                      ),
                    ),
                    
                    // Remache/nodo metálico en el centro (24x24)
                    Center(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          // Gradiente gris metálico oscuro
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isUnlocked
                                ? [
                                    const Color(0xFF4a4a4a), // Gris metálico medio
                                    const Color(0xFF2a2a2a), // Gris metálico oscuro
                                    const Color(0xFF1a1a1a), // Casi negro
                                  ]
                                : [
                                    const Color(0xFF3a3a3a), // Gris oscuro
                                    const Color(0xFF1a1a1a), // Muy oscuro
                                    const Color(0xFF0f0f0f), // Casi negro
                                  ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isUnlocked
                                ? const Color(0xFF6a6a6a).withOpacity(0.8) // Borde más claro
                                : const Color(0xFF4a4a4a).withOpacity(0.6), // Borde oscuro
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 4,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          // Pequeño punto oscuro en el centro (cabeza de tornillo)
                          child: Container(
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    // Línea vertical de conexión superior (SOLO si hay recompensa Elite)
                    if (_hasEliteReward())
                      Positioned(
                        top: 0,
                        left: 89, // Centrado en el ancho del nodo (180/2 - 1)
                        child: Container(
                          width: 2,
                          height: 20, // Altura suficiente para conectar desde el slot hasta el remache
                          color: isUnlocked
                              ? const Color(0xFFD4AF37).withOpacity(0.6) // Dorado
                              : const Color(0xFF4a4a4a), // Gris oscuro
                        ),
                      ),
                    
                    // Línea vertical de conexión inferior (SOLO si hay recompensa Free)
                    if (_hasFreeReward())
                      Positioned(
                        bottom: 0,
                        left: 89, // Centrado en el ancho del nodo (180/2 - 1)
                        child: Container(
                          width: 2,
                          height: 20, // Altura suficiente para conectar desde el slot hasta el remache
                          color: isUnlocked
                              ? const Color(0xFFC0C0C0).withOpacity(0.6) // Plateado
                              : const Color(0xFF4a4a4a), // Gris oscuro
                        ),
                      ),
                  ],
                ),
              ),
              
              // Part C (Bottom/Free): Expanded(flex: 2) - SIEMPRE presente
              Expanded(
                flex: 2,
                child: _hasFreeReward()
                    ? Center(
                        child: SizedBox(
                          width: 100,
                          height: 100,
                          child: _buildFreeSlot(isUnlocked, height: 100),
                        ),
                      )
                    : const SizedBox(), // Placeholder invisible si no hay recompensa
              ),
              
              const SizedBox(height: 4),
              
              // Número de nivel
              Text(
                'Lvl $level',
                style: GoogleFonts.rajdhani(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: isUnlocked
                      ? const Color(0xFFE8E8E8) // Blanco hueso
                      : const Color(0xFF6a6a6a), // Gris
                  shadows: [
                    Shadow(
                      offset: const Offset(1, 1),
                      blurRadius: 2,
                      color: Colors.black.withOpacity(0.8),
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
}

// Painter para línea horizontal continua en el centro del nodo
class HorizontalChainLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    
    // Línea horizontal continua gris oscura
    final linePaint = Paint()
      ..color = const Color(0xFF3a3a3a) // Gris oscuro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Línea de borde a borde
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(HorizontalChainLinePainter oldDelegate) => false;
}

// Widget para tarjeta de ítem de recompensa
class RewardItemCard extends StatefulWidget {
  final RewardData? rewardData;
  final ItemState state;
  final bool isElite;
  final String? mockImagePath; // Ruta de imagen mock opcional
  final bool showBorder; // Si debe mostrar su propio borde
  final String? imagePath; // Ruta de imagen de recompensa
  final int? amount; // Cantidad de la recompensa
  final int? level; // Nivel para debug

  const RewardItemCard({
    super.key,
    this.rewardData,
    required this.state,
    required this.isElite,
    this.mockImagePath,
    this.showBorder = true,
    this.imagePath,
    this.amount,
    this.level,
  });

  @override
  State<RewardItemCard> createState() => _RewardItemCardState();
}

class _RewardItemCardState extends State<RewardItemCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.state == ItemState.unlockable) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(RewardItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == ItemState.unlockable && !_glowController.isAnimating) {
      _glowController.repeat(reverse: true);
    } else if (widget.state != ItemState.unlockable &&
        _glowController.isAnimating) {
      _glowController.stop();
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Debug print
    print('Building Card Level ${widget.level ?? "?"} - Image: ${widget.imagePath} - Amount: ${widget.amount} - State: ${widget.state}');
    
    // IMPORTANT: Cuando showBorder es false, necesitamos definir tamaño explícito
    final containerSize = widget.showBorder ? null : const Size(100, 100);
    final containerWidth = containerSize?.width ?? 80;
    final containerHeight = containerSize?.height ?? 70;
    
    // Imágenes que necesitan ser 10% más grandes
    final largerImages = [
      'mascara.png',
      'lentestri.png',
      'escop_semi.png',
      'uzi.png',
    ];
    
    // Determinar si esta imagen necesita ser más grande
    final needsLargerSize = widget.imagePath != null && 
        largerImages.any((img) => widget.imagePath!.contains(img));
    
    // Padding ajustado: menos padding = imagen más grande
    final imagePadding = needsLargerSize ? 3.0 : 8.0;
    
    return SizedBox(
      width: containerWidth,
      height: containerHeight,
      child: Stack(
        children: [
          // LAYER 1 (Bottom - The Reward): Full-color reward image - NO filters, NO darkening
          if (widget.imagePath != null && widget.imagePath!.isNotEmpty)
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(imagePadding), // Padding ajustado para imágenes más grandes
                child: Image.asset(
                  widget.imagePath!,
                  fit: BoxFit.contain,
                  // CRITICAL: Only imagePath and fit parameters
                  // NO color property
                  // NO colorBlendMode property
                  // Must render exactly as in PNG file, without any tinting
                  errorBuilder: (context, error, stackTrace) {
                    print("ERROR LOADING ASSET: ${widget.imagePath} -> $error");
                    return Container(
                      color: Colors.red,
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error, color: Colors.white, size: 30),
                            Text("NOT FOUND", style: TextStyle(color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          else
            // Fallback if no image path
            Container(
              color: const Color(0xFF1a1a1a),
              child: const Center(
                child: Text("NULL PATH", style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          
          // LAYER 2 (Top - The Lock Overlay): Lock PNG image if locked
          if (widget.state == ItemState.locked)
            Positioned(
              bottom: 4,
              right: 4,
              child: Image.asset(
                AssetPaths.lockIcon, // Use existing lock icon (candado-removebg-preview.png)
                width: 24, // Small size so it doesn't cover the reward
                height: 24,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Final fallback to icon if image fails to load
                  print("ERROR loading lock icon, using fallback: $error");
                  return Icon(
                    Icons.lock,
                    size: 20,
                    color: Colors.white,
                  );
                },
              ),
            ),
          
          // LAYER 3 (The Quantity): Amount text at bottom center
          if (widget.amount != null && widget.amount! > 0)
            Positioned(
              bottom: 4.0,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '${widget.amount}',
                  style: GoogleFonts.rajdhani(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: const Offset(1, 1),
                        blurRadius: 2,
                        color: Colors.black.withOpacity(0.8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getBorderColor() {
    switch (widget.state) {
      case ItemState.locked:
        return const Color(0xFF4a4a4a);
      case ItemState.unlockable:
        return widget.isElite
            ? const Color(0xFFD4AF37) // Dorado para Elite
            : const Color(0xFFC0C0C0); // Plateado para Free
      case ItemState.claimed:
        return const Color(0xFF3a3a3a);
    }
  }

  List<BoxShadow> _getBoxShadows() {
    switch (widget.state) {
      case ItemState.locked:
        return [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 2,
            offset: const Offset(1, 1),
          ),
        ];
      case ItemState.unlockable:
        final glowColor = widget.isElite
            ? const Color(0xFFD4AF37) // Dorado
            : Colors.white; // Blanco
        final glowOpacity = 0.4 + (_glowController.value * 0.4);
        return [
          BoxShadow(
            color: glowColor.withOpacity(glowOpacity),
            blurRadius: 12 + (_glowController.value * 8),
            spreadRadius: 2 + (_glowController.value * 2),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ];
      case ItemState.claimed:
        return [
          BoxShadow(
            color: Colors.black.withOpacity(0.7),
            blurRadius: 3,
            offset: const Offset(1, 1),
          ),
        ];
    }
  }

  // Imagen como fondo - SIEMPRE visible si imagePath no es null
  Widget _buildImageBackground() {
    return Positioned.fill(
      child: Center(
        child: Image.asset(
          widget.imagePath!,
          width: 40,
          height: 40,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            print('ERROR loading image: ${widget.imagePath} - $error');
            return Icon(
              widget.isElite ? Icons.star : Icons.circle,
              color: widget.state == ItemState.locked
                  ? const Color(0xFF4a4a4a)
                  : (widget.isElite
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFFC0C0C0)),
              size: 24,
            );
          },
        ),
      ),
    );
  }

  Widget _buildItemContent() {
    
    // Si hay imagen mock, mostrarla
    if (widget.mockImagePath != null && widget.mockImagePath!.isNotEmpty) {
      return Image.asset(
        widget.mockImagePath!,
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            widget.isElite ? Icons.star : Icons.circle,
            color: widget.state == ItemState.locked
                ? const Color(0xFF4a4a4a)
                : (widget.isElite
                    ? const Color(0xFFD4AF37)
                    : const Color(0xFFC0C0C0)),
            size: 24,
          );
        },
      );
    }
    
    if (widget.rewardData == null) {
      // Placeholder
      return Icon(
        widget.isElite ? Icons.star : Icons.circle,
        color: widget.state == ItemState.locked
            ? const Color(0xFF4a4a4a)
            : (widget.isElite
                ? const Color(0xFFD4AF37)
                : const Color(0xFFC0C0C0)),
        size: 24,
      );
    }

    // Icono según el tipo de recompensa
    return _buildRewardIcon(widget.rewardData!);
  }

  Widget _buildRewardIcon(RewardData reward) {
    switch (reward.type) {
      case 'money':
        return Image.asset(
          AssetPaths.dineroPaseBatalla,
          width: 32,
          height: 32,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback al ícono si la imagen no se puede cargar
            print('Error cargando imagen dinero_pasebatalla: $error');
            return const Icon(
              Icons.attach_money,
              color: Color(0xFFFFEB3B),
              size: 24,
            );
          },
        );
      case 'diamonds':
        return const Icon(
          Icons.diamond,
          color: Color(0xFF00BFFF),
          size: 24,
        );
      default:
        return const Icon(
          Icons.inventory_2,
          color: Colors.white,
          size: 24,
        );
    }
  }

  Widget _buildLockedOverlay() {
    // Si hay imagePath, mostrar overlay oscuro con candado pequeño en el centro
    if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      return Stack(
        children: [
          // Overlay oscuro encima de la imagen
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          // Candado pequeño en el centro
          Center(
            child: CustomPaint(
              size: const Size(20, 20),
              painter: BrassPadlockPainter(),
            ),
          ),
        ],
      );
    }
    
    // Si no hay imagen, mostrar candado grande centrado
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(40, 40),
          painter: BrassPadlockPainter(),
        ),
      ),
    );
  }

  Widget _buildClaimedOverlay() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(50, 50),
          painter: SprayPaintCheckmarkPainter(),
        ),
      ),
    );
  }
}

// Painter para patrón de bandana (textura diagonal)
class BandanaPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Líneas diagonales para simular patrón de bandana
    for (int i = -2; i < 10; i++) {
      final offset = i * 8.0;
      canvas.drawLine(
        Offset(offset, 0),
        Offset(offset + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BandanaPatternPainter oldDelegate) => false;
}

// Painter para candado de latón pesado
class BrassPadlockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Cuerpo del candado (rectángulo con esquinas redondeadas)
    final lockBodyPaint = Paint()
      ..color = const Color(0xFFCD853F) // Latón
      ..style = PaintingStyle.fill;
    
    final lockBodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.6,
        height: size.height * 0.5,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(lockBodyRect, lockBodyPaint);

    // Borde del cuerpo
    final lockBorderPaint = Paint()
      ..color = const Color(0xFF8B6914) // Latón oscuro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(lockBodyRect, lockBorderPaint);

    // Arco del candado (parte superior)
    final arcRect = Rect.fromLTWH(
      center.dx - size.width * 0.3,
      center.dy - size.height * 0.4,
      size.width * 0.6,
      size.height * 0.5,
    );
    final arcPaint = Paint()
      ..color = const Color(0xFFCD853F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, math.pi, false, arcPaint);

    // Ojo de la cerradura (círculo)
    final keyholePaint = Paint()
      ..color = Colors.black.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 4, keyholePaint);

    // Resaltado de latón (brillo)
    final highlightPaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.4)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromLTWH(
        center.dx - size.width * 0.15,
        center.dy - size.height * 0.2,
        size.width * 0.3,
        size.height * 0.15,
      ),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(BrassPadlockPainter oldDelegate) => false;
}

// Painter para checkmark estilo spray-paint
class SprayPaintCheckmarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Checkmark estilo spray-paint (grueso y con goteo)
    final checkmarkPaint = Paint()
      ..color = const Color(0xFF00FF00) // Verde neón estilo spray
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    // Línea vertical del checkmark
    path.moveTo(center.dx - size.width * 0.2, center.dy);
    path.lineTo(center.dx, center.dy + size.height * 0.25);
    // Línea horizontal del checkmark
    path.lineTo(center.dx + size.width * 0.3, center.dy - size.height * 0.2);

    canvas.drawPath(path, checkmarkPaint);

    // Efecto de goteo de spray-paint (pequeños puntos)
    final dripPaint = Paint()
      ..color = const Color(0xFF00FF00).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Gotas debajo del checkmark
    canvas.drawCircle(
      Offset(center.dx - size.width * 0.1, center.dy + size.height * 0.3),
      2,
      dripPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.15, center.dy - size.height * 0.15),
      1.5,
      dripPaint,
    );

    // Resplandor verde neón
    final glowPaint = Paint()
      ..color = const Color(0xFF00FF00).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glowPaint);
  }

  @override
  bool shouldRepaint(SprayPaintCheckmarkPainter oldDelegate) => false;
}

// Painter para textura de óxido en slots Free
class RustTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    
    // Manchas de óxido
    final rustPaint = Paint()
      ..color = const Color(0xFF5a3a2a).withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < 5; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 8 + 3;
      
      canvas.drawCircle(Offset(x, y), radius, rustPaint);
    }
    
    // Líneas de óxido (grietas)
    final crackPaint = Paint()
      ..color = const Color(0xFF4a3a2a).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    for (int i = 0; i < 3; i++) {
      final startX = random.nextDouble() * size.width;
      final startY = random.nextDouble() * size.height;
      final endX = startX + (random.nextDouble() * 20 - 10);
      final endY = startY + (random.nextDouble() * 20 - 10);
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        crackPaint,
      );
    }
  }

  @override
  bool shouldRepaint(RustTexturePainter oldDelegate) => false;
}

// Painter para textura de asfalto/tarmac con efecto de ruido/grano
class AsphaltTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    
    // Efecto de ruido/grano (puntos aleatorios para simular textura granular)
    final noisePaint = Paint()
      ..style = PaintingStyle.fill;
    
    // Generar muchos puntos pequeños para crear efecto de grano
    for (int i = 0; i < 800; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final brightness = random.nextDouble();
      
      // Puntos más claros y oscuros para crear textura
      if (brightness > 0.7) {
        // Puntos claros (grises)
        noisePaint.color = const Color(0xFF3a3a3a).withOpacity(0.15);
      } else if (brightness < 0.3) {
        // Puntos oscuros (negros)
        noisePaint.color = Colors.black.withOpacity(0.25);
      } else {
        // Puntos medios
        noisePaint.color = const Color(0xFF2a2a2a).withOpacity(0.1);
      }
      
      final pointSize = random.nextDouble() * 1.5 + 0.5;
      canvas.drawCircle(Offset(x, y), pointSize, noisePaint);
    }

    // Líneas horizontales sutiles para simular textura de asfalto
    final linePaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (double y = 0; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        linePaint,
      );
    }

    // Grietas y fisuras aleatorias (más sutiles)
    final crackPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    
    for (int i = 0; i < 12; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final length = random.nextDouble() * 25 + 8;
      final angle = random.nextDouble() * math.pi * 0.3; // Ángulo aleatorio pero limitado
      
      canvas.drawLine(
        Offset(x, y),
        Offset(x + length * math.cos(angle), y + length * math.sin(angle)),
        crackPaint,
      );
    }

    // Manchas de aceite/agua (más sutiles y variadas)
    final stainPaint = Paint()
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < 6; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 20 + 8;
      final opacity = random.nextDouble() * 0.2 + 0.1;
      
      // Gradiente radial para manchas más realistas
      final stainGradient = RadialGradient(
        center: Alignment.center,
        colors: [
          Colors.black.withOpacity(opacity),
          Colors.black.withOpacity(opacity * 0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      );
      
      stainPaint.shader = stainGradient.createShader(
        Rect.fromCircle(center: Offset(x, y), radius: radius),
      );
      
      canvas.drawCircle(Offset(x, y), radius, stainPaint);
    }
    
    // Patrón de grano adicional (puntos más pequeños y densos)
    final grainPaint = Paint()
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < 400; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final grainBrightness = random.nextDouble();
      
      grainPaint.color = grainBrightness > 0.5
          ? const Color(0xFF4a4a4a).withOpacity(0.08)
          : Colors.black.withOpacity(0.12);
      
      canvas.drawCircle(Offset(x, y), 0.5, grainPaint);
    }
  }

  @override
  bool shouldRepaint(AsphaltTexturePainter oldDelegate) => false;
}

// Painter para cadena horizontal que conecta todos los niveles
class HorizontalChainConnectorPainter extends CustomPainter {
  final int numLevels;
  final double nodeWidth;
  final double containerHeight;
  final bool isUnlocked; // Estado de desbloqueo para colorear la cadena

  HorizontalChainConnectorPainter({
    required this.numLevels,
    required this.nodeWidth,
    required this.containerHeight,
    required this.isUnlocked,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = containerHeight / 2;
    final totalWidth = numLevels * nodeWidth;
    
    // Línea continua gruesa y oscura de izquierda a derecha
    final chainLinePaint = Paint()
      ..color = const Color(0xFF3a3a3a) // Gris oscuro para la línea base
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    // Línea principal continua de la cadena
    canvas.drawLine(
      Offset(0, centerY),
      Offset(totalWidth, centerY),
      chainLinePaint,
    );

    // Dibujar eslabones de cadena a lo largo de toda la línea
    final linkSpacing = nodeWidth * 0.4; // Espaciado entre eslabones
    final numLinks = (totalWidth / linkSpacing).ceil();
    
    for (int i = 0; i <= numLinks; i++) {
      final x = i * linkSpacing;
      
      // Eslabón de cadena (forma ovalada/elíptica para simular eslabón real)
      final linkPaint = Paint()
        ..color = isUnlocked
            ? const Color(0xFF5a5a5a) // Metal gris cuando desbloqueado
            : const Color(0xFF3a3a3a) // Metal oscuro cuando bloqueado
        ..style = PaintingStyle.fill;
      
      // Eslabón ovalado (más ancho que alto)
      final linkRect = Rect.fromCenter(
        center: Offset(x, centerY),
        width: 8,
        height: 5,
      );
      canvas.drawOval(linkRect, linkPaint);
      
      // Borde del eslabón
      final linkBorderPaint = Paint()
        ..color = Colors.black.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawOval(linkRect, linkBorderPaint);
      
      // Resaltado metálico en el eslabón (brillo superior)
      final highlightPaint = Paint()
        ..color = isUnlocked
            ? const Color(0xFF8a8a8a).withOpacity(0.5)
            : const Color(0xFF5a5a5a).withOpacity(0.3)
        ..style = PaintingStyle.fill;
      
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x - 1, centerY - 1.5),
          width: 4,
          height: 2,
        ),
        highlightPaint,
      );
    }

    // Dibujar remaches/nodos en el centro de cada columna (donde se conectan las líneas verticales)
    final rivetPaint = Paint()
      ..color = isUnlocked
          ? const Color(0xFF6a6a6a) // Metal gris
          : const Color(0xFF4a4a4a) // Metal oxidado
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < numLevels; i++) {
      final x = (i * nodeWidth) + (nodeWidth / 2);
      
      // Remache circular más grande en el centro de cada columna
      canvas.drawCircle(
        Offset(x, centerY),
        10,
        rivetPaint,
      );
      
      // Borde del remache
      final rivetBorderPaint = Paint()
        ..color = Colors.black.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(
        Offset(x, centerY),
        10,
        rivetBorderPaint,
      );
      
      // Resaltado metálico en el remache
      final rivetHighlightPaint = Paint()
        ..color = isUnlocked
            ? const Color(0xFF9a9a9a).withOpacity(0.6)
            : const Color(0xFF6a6a6a).withOpacity(0.4)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(x - 3, centerY - 3),
        3,
        rivetHighlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(HorizontalChainConnectorPainter oldDelegate) {
    return oldDelegate.numLevels != numLevels || 
           oldDelegate.nodeWidth != nodeWidth ||
           oldDelegate.containerHeight != containerHeight ||
           oldDelegate.isUnlocked != isUnlocked;
  }
}

// Painter para segmento de cadena horizontal dentro de cada nodo
class HorizontalChainSegmentPainter extends CustomPainter {
  final bool isUnlocked;
  final double nodeWidth;
  final double containerHeight;

  HorizontalChainSegmentPainter({
    required this.isUnlocked,
    required this.nodeWidth,
    required this.containerHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = containerHeight / 2;
    
    // Línea continua gris oscura de borde a borde (sin padding)
    final chainLinePaint = Paint()
      ..color = const Color(0xFF3a3a3a) // Gris oscuro para la línea base
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Línea principal continua del segmento (de borde izquierdo a borde derecho)
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      chainLinePaint,
    );
  }

  @override
  bool shouldRepaint(HorizontalChainSegmentPainter oldDelegate) {
    return oldDelegate.isUnlocked != isUnlocked ||
           oldDelegate.nodeWidth != nodeWidth ||
           oldDelegate.containerHeight != containerHeight;
  }
}
