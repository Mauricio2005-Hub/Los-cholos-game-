import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../utils/asset_paths.dart';

// Widget para mostrar video de fondo en el lobby
class LobbyVideoBackground extends StatefulWidget {
  final Widget? child; // Widget hijo que se mostrará sobre el video

  const LobbyVideoBackground({
    super.key,
    this.child,
  });

  @override
  State<LobbyVideoBackground> createState() => _LobbyVideoBackgroundState();
}

class _LobbyVideoBackgroundState extends State<LobbyVideoBackground> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // Inicializar el controlador de video con el asset
      _controller = VideoPlayerController.asset(AssetPaths.lobbyVideoBackground);
      
      // Configurar el video para que no tenga audio (volumen en 0)
      await _controller.setVolume(0.0);
      
      // Inicializar el video
      await _controller.initialize();
      
      // Configurar el video para que se repita (loop)
      _controller.setLooping(true);
      
      // Configurar velocidad de reproducción a 0.75x (más lento)
      await _controller.setPlaybackSpeed(0.75);
      
      // Reproducir el video
      await _controller.play();
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
      
      debugPrint('✅ Video de fondo del lobby inicializado correctamente');
    } catch (e) {
      debugPrint('⚠️ Error al inicializar el video de fondo: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Video de fondo
        if (_isInitialized && !_hasError)
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.cover, // Cubrir toda la pantalla
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          ),
        
        // Fallback: fondo negro si hay error o mientras carga
        if (!_isInitialized || _hasError)
          Container(
            color: Colors.black,
            child: _hasError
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
        
        // Widget hijo (UI del lobby)
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

