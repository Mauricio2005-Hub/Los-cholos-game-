import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../utils/asset_paths.dart';
import '../theme/chicano_theme.dart';
import 'chicano_lobby_painting.dart';

// Widget mejorado que usa assets de imágenes cuando están disponibles
class ChicanoLobbyPaintingWithAssets extends StatefulWidget {
  final Widget? overlay;
  final String gameTitle;
  final bool showMural;
  final bool useAssets; // Si usar assets o renderizado programático

  const ChicanoLobbyPaintingWithAssets({
    super.key,
    this.overlay,
    this.gameTitle = 'LOS CHOLOS',
    this.showMural = true,
    this.useAssets = true,
  });

  @override
  State<ChicanoLobbyPaintingWithAssets> createState() =>
      _ChicanoLobbyPaintingWithAssetsState();
}

class _ChicanoLobbyPaintingWithAssetsState
    extends State<ChicanoLobbyPaintingWithAssets> {
  Map<String, ui.Image> _images = {};
  bool _imagesLoaded = false;
  bool _loadingImages = false;

  @override
  void initState() {
    super.initState();
    if (widget.useAssets) {
      _loadImages();
    } else {
      _imagesLoaded = true;
    }
  }

  Future<void> _loadImages() async {
    if (_loadingImages) return;

    setState(() {
      _loadingImages = true;
    });

    try {
      // Cargar imágenes del lobby
      final imagesToLoad = [
        AssetPaths.lobbyBackground, // cronicas.png - imagen principal del lobby
        AssetPaths.buttons, // botones.png - imagen de botones UI
        AssetPaths.moneyDiamondsShop, // dinero_diamantes_shop.png - dinero, diamantes y shop
        AssetPaths.battlePass, // pase_batalla.png - pase de batalla
      ];

      for (final path in imagesToLoad) {
        try {
          final byteData = await rootBundle.load(path);
          // Cargar imagen en alta calidad HD
          final codec = await ui.instantiateImageCodec(
            byteData.buffer.asUint8List(),
            targetWidth: null, // Mantener resolución original
            targetHeight: null, // Mantener resolución original
            allowUpscaling: true, // Permitir escalado para mantener calidad
          );
          final frame = await codec.getNextFrame();
          _images[path] = frame.image;
          debugPrint('✅ Imagen HD cargada: $path (${frame.image.width}x${frame.image.height}px)');
        } catch (e) {
          // Si la imagen no existe, mostrar error
          debugPrint('⚠️ No se pudo cargar la imagen: $path - $e');
        }
      }
      
      if (_images.isNotEmpty) {
        debugPrint('📦 Imágenes HD cargadas: ${_images.length}/${imagesToLoad.length}');
        _images.forEach((path, image) {
          debugPrint('   ✅ HD: $path - ${image.width}x${image.height}px');
        });
      } else {
        debugPrint('⚠️ No se pudieron cargar las imágenes. Usando fondo negro.');
      }
    } catch (e) {
      debugPrint('Error al cargar imágenes: $e');
    } finally {
      if (mounted) {
        setState(() {
          _imagesLoaded = true;
          _loadingImages = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar loading mientras se cargan las imágenes
    if (!_imagesLoaded && widget.useAssets) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: ChicanoColors.surBlue,
          ),
        ),
      );
    }

    // Siempre usar el renderizado con assets si useAssets es true
    // Las imágenes que no existan se omitirán y se usarán fallbacks
    if (widget.useAssets) {
      // Usar el renderizado con assets (incluso si hay pocas imágenes)
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            key: ValueKey('lobby_painter_${_images.length}'), // Key única para forzar reconstrucción
            painter: ChicanoLobbyPainterWithAssets(
              images: _images,
              gameTitle: widget.gameTitle,
              showMural: widget.showMural,
            ),
            size: Size.infinite,
          ),
          if (widget.overlay != null)
            Positioned.fill(
              child: widget.overlay!,
            ),
        ],
      );
    }

    // Si useAssets es false, usar renderizado programático
    return ChicanoLobbyPainting(
      overlay: widget.overlay,
      gameTitle: widget.gameTitle,
      showMural: widget.showMural,
    );
  }
}

// Pintor que usa imágenes de assets
class ChicanoLobbyPainterWithAssets extends CustomPainter {
  final Map<String, ui.Image> images;
  final String gameTitle;
  final bool showMural;

  ChicanoLobbyPainterWithAssets({
    required this.images,
    required this.gameTitle,
    this.showMural = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    debugPrint('🎨 MÉTODO PAINT LLAMADO - Tamaño: ${size.width.toInt()}x${size.height.toInt()}px');
    
    // 1. Ya no dibujar la imagen de fondo (cronicas.png) porque ahora es video
    // _drawLobbyBackground(canvas, size); // Comentado - ahora se usa video de fondo
    
    // 2. UI de billetes y diamantes ELIMINADA
    // _drawMoneyDiamondsShop(canvas, size); // Comentado - UI eliminada
    
    // 3. Dibujar botones UI PRIMERO (30% más grandes, centrados)
    _drawButtons(canvas, size);
    
    // 4. Dibujar pase de batalla DESPUÉS (debajo de los botones, al borde)
    _drawBattlePass(canvas, size);
    
    debugPrint('✅ MÉTODO PAINT COMPLETADO');
  }
  
  void _drawLobbyBackground(Canvas canvas, Size size) {
    final lobbyImage = images[AssetPaths.lobbyBackground];
    if (lobbyImage != null) {
      // Configurar paint para renderizado de alta calidad HD
      final paint = Paint()
        ..filterQuality = FilterQuality.high // Alta calidad de filtrado
        ..isAntiAlias = true; // Anti-aliasing para bordes suaves
      
      // Dibujar la imagen del lobby cubriendo toda la pantalla
      final imageAspect = lobbyImage.width / lobbyImage.height;
      final screenAspect = size.width / size.height;
      
      Rect srcRect;
      Rect dstRect = Rect.fromLTWH(0, 0, size.width, size.height);
      
      if (imageAspect > screenAspect) {
        // La imagen es más ancha que la pantalla, recortar los lados
        final scaledHeight = lobbyImage.width / screenAspect;
        final cropY = (lobbyImage.height - scaledHeight) / 2;
        srcRect = Rect.fromLTWH(0, cropY, lobbyImage.width.toDouble(), scaledHeight);
      } else {
        // La imagen es más alta que la pantalla, recortar arriba/abajo
        final scaledWidth = lobbyImage.height * screenAspect;
        final cropX = (lobbyImage.width - scaledWidth) / 2;
        srcRect = Rect.fromLTWH(cropX, 0, scaledWidth, lobbyImage.height.toDouble());
      }
      
      canvas.drawImageRect(lobbyImage, srcRect, dstRect, paint);
    } else {
      // Fallback: dibujar fondo negro si no hay imagen
      final paint = Paint()..color = Colors.black;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        paint,
      );
    }
  }
  
  void _drawButtons(Canvas canvas, Size size) {
    final buttonsImage = images[AssetPaths.buttons];
    if (buttonsImage != null) {
      // Configurar paint para renderizado de alta calidad HD
      final paint = Paint()
        ..filterQuality = FilterQuality.high // Alta calidad de filtrado
        ..isAntiAlias = true; // Anti-aliasing para bordes suaves
      
      final screenWidth = size.width;
      final screenHeight = size.height;
      
      // Obtener dimensiones originales de la imagen
      final imageWidth = buttonsImage.width.toDouble();
      final imageHeight = buttonsImage.height.toDouble();
      final imageAspect = imageWidth / imageHeight;
      
      // Calcular área disponible (parte inferior de la pantalla)
      // Botones 30% más grandes y perfectamente centrados
      // Aumentar 30%: si antes era 60%, ahora será 60% * 1.3 = 78%
      final availableWidth = screenWidth * 0.78; // 78% del ancho disponible (30% más grande)
      final availableHeight = screenHeight * 0.455; // 45.5% de la altura disponible (30% más grande)
      
      // Calcular tamaño responsivo manteniendo la relación de aspecto
      // Usar el método BoxFit.contain para asegurar que toda la imagen sea visible
      double finalWidth;
      double finalHeight;
      
      // Calcular dimensiones basadas en el área disponible
      final widthBasedOnHeight = availableHeight * imageAspect;
      final heightBasedOnWidth = availableWidth / imageAspect;
      
      if (widthBasedOnHeight <= availableWidth) {
        // La altura limita el tamaño
        finalHeight = availableHeight;
        finalWidth = widthBasedOnHeight;
      } else {
        // El ancho limita el tamaño
        finalWidth = availableWidth;
        finalHeight = heightBasedOnWidth;
      }
      
      // Asegurar que no exceda los límites máximos - 30% MÁS GRANDE Y CENTRADO
      final maxWidth = screenWidth * 0.975; // Máximo 97.5% del ancho (30% más grande, se centrará)
      final maxHeight = screenHeight * 0.52; // Máximo 52% de la altura (30% más grande)
      
      if (finalWidth > maxWidth) {
        finalWidth = maxWidth;
        finalHeight = finalWidth / imageAspect;
      }
      
      if (finalHeight > maxHeight) {
        finalHeight = maxHeight;
        finalWidth = finalHeight * imageAspect;
      }
      
      // Centrar perfectamente en la pantalla (horizontalmente)
      final buttonsX = (screenWidth - finalWidth) / 2;
      
      // Posicionar en la parte inferior - dejar espacio para el pase de batalla debajo
      // El pase de batalla estará más abajo, así que los botones suben un poco
      final bottomPadding = screenHeight * 0.18; // 18% de padding desde el fondo (espacio para pase de batalla)
      final buttonsY = screenHeight - finalHeight - bottomPadding;
      
      // Rectángulo fuente (imagen completa - usar toda la imagen)
      final srcRect = Rect.fromLTWH(
        0, 
        0, 
        imageWidth, 
        imageHeight
      );
      
      // Rectángulo destino (perfectamente centrado y proporcional)
      final dstRect = Rect.fromLTWH(
        buttonsX, 
        buttonsY, 
        finalWidth, 
        finalHeight
      );
      
      // Dibujar imagen con alta calidad HD
      canvas.drawImageRect(buttonsImage, srcRect, dstRect, paint);
      
      debugPrint('🎨 Botones HD renderizados:');
      debugPrint('   📐 Tamaño original: ${imageWidth.toInt()}x${imageHeight.toInt()}px (aspecto: ${imageAspect.toStringAsFixed(2)})');
      debugPrint('   📱 Tamaño renderizado: ${finalWidth.toInt()}x${finalHeight.toInt()}px');
      debugPrint('   📊 Porcentaje: ${(finalWidth / screenWidth * 100).toStringAsFixed(1)}% ancho, ${(finalHeight / screenHeight * 100).toStringAsFixed(1)}% alto');
      debugPrint('   🎯 Posición: X=${buttonsX.toInt()}, Y=${buttonsY.toInt()} (centrado: ${(buttonsX / screenWidth * 100).toStringAsFixed(1)}%)');
    } else {
      debugPrint('⚠️ Imagen de botones no encontrada');
    }
  }

  void _drawMoneyDiamondsShop(Canvas canvas, Size size) {
    final moneyDiamondsShopImage = images[AssetPaths.moneyDiamondsShop];
    if (moneyDiamondsShopImage != null) {
      // Configurar paint para renderizado de alta calidad HD
      final paint = Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true;
      
      final screenWidth = size.width;
      final screenHeight = size.height;
      
      // Obtener dimensiones originales de la imagen
      final imageWidth = moneyDiamondsShopImage.width.toDouble();
      final imageHeight = moneyDiamondsShopImage.height.toDouble();
      final imageAspect = imageWidth / imageHeight;
      
      // Hacer el elemento 5 veces más grande - URGENTE
      // Usar área mucho más grande (5x el tamaño anterior)
      final availableWidth = screenWidth * 1.5; // 150% del ancho (5x más grande)
      final availableHeight = screenHeight * 1.0; // 100% de la altura (5x más grande)
      
      double finalWidth;
      double finalHeight;
      
      // Calcular dimensiones basadas en el área disponible
      final widthBasedOnHeight = availableHeight * imageAspect;
      final heightBasedOnWidth = availableWidth / imageAspect;
      
      if (widthBasedOnHeight <= availableWidth) {
        // La altura limita el tamaño
        finalHeight = availableHeight;
        finalWidth = widthBasedOnHeight;
      } else {
        // El ancho limita el tamaño
        finalWidth = availableWidth;
        finalHeight = heightBasedOnWidth;
      }
      
      // Asegurar que no exceda los límites máximos - MUCHO MÁS GRANDE
      final maxWidth = screenWidth * 1.8; // Máximo 180% del ancho (5x más grande)
      final maxHeight = screenHeight * 1.2; // Máximo 120% de la altura (5x más grande)
      
      if (finalWidth > maxWidth) {
        finalWidth = maxWidth;
        finalHeight = finalWidth / imageAspect;
      }
      
      if (finalHeight > maxHeight) {
        finalHeight = maxHeight;
        finalWidth = finalHeight * imageAspect;
      }
      
      // Posicionar arriba a la izquierda, casi al borde
      final leftPadding = screenWidth * 0.02; // 2% de padding desde la izquierda (casi al borde)
      final moneyDiamondsShopX = leftPadding;
      
      // Posicionar en la parte superior con padding mínimo
      final topPadding = screenHeight * 0.02; // 2% de padding desde arriba
      final moneyDiamondsShopY = topPadding;
      
      // Rectángulo fuente (imagen completa)
      final srcRect = Rect.fromLTWH(
        0,
        0,
        imageWidth,
        imageHeight
      );
      
      // Rectángulo destino (arriba a la izquierda, casi al borde)
      final dstRect = Rect.fromLTWH(
        moneyDiamondsShopX,
        moneyDiamondsShopY,
        finalWidth,
        finalHeight
      );
      
      // Dibujar imagen con alta calidad HD
      canvas.drawImageRect(moneyDiamondsShopImage, srcRect, dstRect, paint);
      
      debugPrint('💰 Dinero/Diamantes/Shop HD renderizados:');
      debugPrint('   📐 Tamaño original: ${imageWidth.toInt()}x${imageHeight.toInt()}px (aspecto: ${imageAspect.toStringAsFixed(2)})');
      debugPrint('   📱 Tamaño renderizado: ${finalWidth.toInt()}x${finalHeight.toInt()}px');
      debugPrint('   📊 Porcentaje: ${(finalWidth / screenWidth * 100).toStringAsFixed(1)}% ancho, ${(finalHeight / screenHeight * 100).toStringAsFixed(1)}% alto');
      debugPrint('   🎯 Posición: X=${moneyDiamondsShopX.toInt()}, Y=${moneyDiamondsShopY.toInt()} (arriba izquierda)');
    } else {
      debugPrint('⚠️ Imagen de dinero/diamantes/shop no encontrada');
    }
  }

  void _drawBattlePass(Canvas canvas, Size size) {
    debugPrint('🔍 _drawBattlePass LLAMADO');
    final battlePassImage = images[AssetPaths.battlePass];
    debugPrint('   🖼️ Imagen encontrada: ${battlePassImage != null}');
    if (battlePassImage != null) {
      // Configurar paint para renderizado de alta calidad HD
      final paint = Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true;
      
      final screenWidth = size.width;
      final screenHeight = size.height;
      
      // Obtener dimensiones originales de la imagen
      final imageWidth = battlePassImage.width.toDouble();
      final imageHeight = battlePassImage.height.toDouble();
      final imageAspect = imageWidth / imageHeight;
      
      // Hacer el elemento 20% más pequeño - abajo centrado hasta abajo
      // Reducir 20%: si antes era 120%, ahora será 120% * 0.8 = 96%
      // Reducir 20%: si antes era 60%, ahora será 60% * 0.8 = 48%
      final availableWidth = screenWidth * 0.96; // 96% del ancho disponible (20% más pequeño)
      final availableHeight = screenHeight * 0.48; // 48% de la altura disponible (20% más pequeño)
      
      double finalWidth;
      double finalHeight;
      
      // Calcular dimensiones basadas en el área disponible
      final widthBasedOnHeight = availableHeight * imageAspect;
      final heightBasedOnWidth = availableWidth / imageAspect;
      
      if (widthBasedOnHeight <= availableWidth) {
        // La altura limita el tamaño
        finalHeight = availableHeight;
        finalWidth = widthBasedOnHeight;
      } else {
        // El ancho limita el tamaño
        finalWidth = availableWidth;
        finalHeight = heightBasedOnWidth;
      }
      
      // Asegurar que no exceda los límites máximos - 20% MÁS PEQUEÑO
      // Reducir 20%: si antes era 150%, ahora será 150% * 0.8 = 120%
      // Reducir 20%: si antes era 70%, ahora será 70% * 0.8 = 56%
      final maxWidth = screenWidth * 1.2; // Máximo 120% del ancho (20% más pequeño)
      final maxHeight = screenHeight * 0.56; // Máximo 56% de la altura (20% más pequeño)
      
      if (finalWidth > maxWidth) {
        finalWidth = maxWidth;
        finalHeight = finalWidth / imageAspect;
      }
      
      if (finalHeight > maxHeight) {
        finalHeight = maxHeight;
        finalWidth = finalHeight * imageAspect;
      }
      
      // Posicionar en la esquina superior derecha
      // Ahora estamos dentro de un SafeArea, así que top: 0 y right: 0 son seguros
      // Dejar espacio para un icono de cámaras futuro (izquierda)
      final topPadding = 0.0; // top: 0 (esquina superior dentro del SafeArea)
      final rightPadding = screenWidth * 0.02; // 2% de padding desde la derecha
      final cameraIconSpace = screenWidth * 0.15; // 15% de espacio a la izquierda para el icono de cámaras
      
      // Calcular posición X: alineado a la derecha (right: 0 relativo)
      // right: 0 significa screenWidth - finalWidth - rightPadding
      double battlePassX = screenWidth - finalWidth - rightPadding;
      
      // Calcular posición Y: top: 0 (esquina superior)
      double battlePassY = topPadding;
      
      // Asegurar que no se salga de la pantalla por la izquierda (respetar espacio del icono)
      if (battlePassX < cameraIconSpace) {
        // Si se solapa con el espacio del icono, ajustarlo
        final oldX = battlePassX;
        battlePassX = cameraIconSpace + (screenWidth * 0.02); // Espacio del icono + margen
        debugPrint('   ⚠️ AJUSTE: Se solapaba con icono de cámaras, X cambió de ${oldX.toStringAsFixed(2)}px a ${battlePassX.toStringAsFixed(2)}px');
      }
      
      // Asegurar que no se salga de la pantalla por la derecha
      if (battlePassX + finalWidth > screenWidth) {
        battlePassX = screenWidth - finalWidth - rightPadding;
        debugPrint('   ⚠️ AJUSTE: Se salía por la derecha, X ajustado a ${battlePassX.toStringAsFixed(2)}px');
      }
      
      // Asegurar que no se salga de la pantalla por arriba
      if (battlePassY < 0) {
        battlePassY = 0;
        debugPrint('   ⚠️ AJUSTE: Y era negativo, ajustado a 0px');
      }
      
      // Asegurar que no se salga de la pantalla por abajo (por seguridad)
      if (battlePassY + finalHeight > screenHeight) {
        battlePassY = screenHeight - finalHeight - topPadding;
        debugPrint('   ⚠️ AJUSTE: Se salía por abajo, Y ajustado a ${battlePassY.toStringAsFixed(2)}px');
      }
      
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('🎯 POSICIÓN DEL PASE DE BATALLA (ESQUINA SUPERIOR DERECHA)');
      debugPrint('   📱 Tamaño pantalla: ${screenWidth.toInt()}x${screenHeight.toInt()}px');
      debugPrint('   📐 Tamaño imagen: ${finalWidth.toInt()}x${finalHeight.toInt()}px');
      debugPrint('   📍 Posición: X=${battlePassX.toInt()}px, Y=${battlePassY.toInt()}px');
      debugPrint('   📏 Padding arriba: ${topPadding.toStringAsFixed(1)}px (top: 0 dentro del SafeArea)');
      debugPrint('   📏 Padding derecha: ${rightPadding.toStringAsFixed(1)}px');
      debugPrint('   🎥 Espacio icono cámaras: ${cameraIconSpace.toInt()}px (izquierda)');
      debugPrint('═══════════════════════════════════════════════════════');
      
      // Rectángulo fuente (imagen completa)
      final srcRect = Rect.fromLTWH(
        0,
        0,
        imageWidth,
        imageHeight
      );
      
      // Rectángulo destino (esquina superior derecha)
      final dstRect = Rect.fromLTWH(
        battlePassX,
        battlePassY,
        finalWidth,
        finalHeight
      );
      
      // Dibujar imagen con alta calidad HD
      canvas.drawImageRect(battlePassImage, srcRect, dstRect, paint);
      
      debugPrint('🎮 Pase de Batalla HD renderizado:');
      debugPrint('   📐 Tamaño original: ${imageWidth.toInt()}x${imageHeight.toInt()}px (aspecto: ${imageAspect.toStringAsFixed(2)})');
      debugPrint('   📱 Tamaño renderizado: ${finalWidth.toInt()}x${finalHeight.toInt()}px');
      debugPrint('   📊 Porcentaje: ${(finalWidth / screenWidth * 100).toStringAsFixed(1)}% ancho, ${(finalHeight / screenHeight * 100).toStringAsFixed(1)}% alto');
      debugPrint('   🎯 Posición: X=${battlePassX.toInt()}, Y=${battlePassY.toInt()} (esquina superior derecha)');
    } else {
      debugPrint('⚠️ Imagen de pase de batalla no encontrada');
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // Siempre repintar para asegurar que los cambios se reflejen
    // Esto es necesario para que los cambios de posición sean visibles
    return true;
  }
}

