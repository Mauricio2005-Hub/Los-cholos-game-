import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../models/shop_item.dart';

// Función para generar datos mock de la tienda
List<ShopItem> generateMockShopItems() {
  return [
    const ShopItem(
      id: '1',
      name: 'UZI Tricolor',
      imagePath: 'assets/images/lobby/objects/uzitri-removebg-preview.png',
      priceCurrency1: 150,
      priceCurrency2: 0,
      type: 'ASPECTO',
    ),
    const ShopItem(
      id: '2',
      name: 'Cuerno de chivo',
      imagePath: 'assets/images/lobby/objects/ak47-removebg-preview.png',
      priceCurrency1: 200,
      priceCurrency2: 50,
      type: 'ASPECTO',
    ),
    const ShopItem(
      id: '6',
      name: 'K.J',
      imagePath: 'assets/images/lobby/objects/karljhonson.png',
      priceCurrency1: 300,
      priceCurrency2: 100,
      type: 'ASPECTO',
    ),
    const ShopItem(
      id: '7',
      name: 'Gran Humo',
      imagePath: 'assets/images/lobby/objects/bigsmoke.png',
      priceCurrency1: 160,
      priceCurrency2: 0,
      type: 'ASPECTO',
    ),
  ];
}

// Pantalla completa de tienda
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a0a1a), // Fondo oscuro
      appBar: AppBar(
        title: const Text(
          'TIENDA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        backgroundColor: const Color(0xFF1a1a2e),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: HorizontalShopSection(),
    );
  }
}

// Widget principal para la sección horizontal de tienda
class HorizontalShopSection extends StatelessWidget {
  final List<ShopItem> shopItems;

  HorizontalShopSection({
    super.key,
    List<ShopItem>? shopItems,
  }) : shopItems = shopItems ?? generateMockShopItems();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemCount: shopItems.length,
      itemBuilder: (context, index) {
        final item = shopItems[index];
        return ShopItemCard(item: item);
      },
    );
  }
}

// Widget para la tarjeta individual de ítem de tienda
class ShopItemCard extends StatelessWidget {
  final ShopItem item;

  const ShopItemCard({
    super.key,
    required this.item,
  });

  // Método helper para construir la imagen con escalado condicional
  Widget _buildCharacterImage(ShopItem item) {
    // Detectar imágenes que necesitan scale especial
    final isBigSmoke = item.imagePath.contains('bigsmoke');
    final isUziTricolor = item.imagePath.contains('uzitri-removebg-preview');
    final isAk47 = item.imagePath.contains('ak47-removebg-preview');
    final needsLargeScale = item.imagePath.contains('karljhonson');
    
    // karljhonson: aumentado 15% (1.17 * 1.15 = 1.3455)
    // ak47: aumentado 30% (0.63 * 1.3 = 0.819)
    // bigsmoke: reducido 15% (1.75104 * 0.85 = 1.488384)
    // uzitri: reducido 20% (1.92 * 0.8 = 1.536)
    // Resto: tamaño normal (1.0)
    final imageScale = isBigSmoke 
        ? 1.488384  // Reducido 15% (1.75104 * 0.85)
        : (isUziTricolor 
            ? 1.536  // Reducido 20% (1.92 * 0.8)
            : (isAk47 
                ? 0.819  // Aumentado 30% (0.63 * 1.3)
                : (needsLargeScale ? 1.3455 : 1.0)));  // karljhonson: aumentado 15% (1.17 * 1.15)

    final imageWidget = item.imagePath.startsWith('assets/')
        ? Image.asset(
            item.imagePath,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // Placeholder si la imagen falla al cargar - marca de agua temática
              return Container(
                color: const Color(0xFF1A1A1A), // Match con el fondo principal
                child: Center(
                  child: Icon(
                    Icons.person, // Silueta de persona, más temático
                    color: Colors.grey.withOpacity(0.2), // Semi-transparente, opacidad 0.2
                    size: 120, // Icono grande como marca de agua
                  ),
                ),
              );
            },
          )
        : Image.network(
            item.imagePath,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // Placeholder si la imagen falla al cargar - marca de agua temática
              return Container(
                color: const Color(0xFF1A1A1A), // Match con el fondo principal
                child: Center(
                  child: Icon(
                    Icons.person, // Silueta de persona, más temático
                    color: Colors.grey.withOpacity(0.2), // Semi-transparente, opacidad 0.2
                    size: 120, // Icono grande como marca de agua
                  ),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: const Color(0xFF1A1A1A), // Match con el fondo principal
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                    color: Colors.white,
                  ),
                ),
              );
            },
          );

    // Aplicar scale a las imágenes que lo necesitan (karljhonson, bigsmoke, ak47, uzitri)
    if (needsLargeScale || isBigSmoke || isUziTricolor || isAk47) {
      Widget transformedWidget = Transform.scale(
        scale: imageScale,
        child: imageWidget,
      );
      
      // Rotar AK-47 90 grados en sentido contrario a las agujas del reloj (vertical)
      // La culata queda abajo, la boquilla apunta hacia arriba
      if (isAk47) {
        transformedWidget = Transform.rotate(
          angle: -math.pi / 2, // -90 grados en radianes (counter-clockwise)
          child: transformedWidget,
        );
      }
      
      return Container(
        color: const Color(0xFF1A1A1A), // Fondo para el espacio extra
        alignment: Alignment.center, // Centrar la imagen escalada y rotada
        child: transformedWidget,
      );
    }

    return imageWidget;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 350,
      margin: const EdgeInsets.symmetric(horizontal: 12), // Más espacio entre items
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A), // Gris carbón muy oscuro, casi negro
        borderRadius: BorderRadius.circular(4), // Esquinas menos redondeadas, look más duro
        border: Border.all(
          color: const Color(0xFFC5A059), // Dorado/bronce desgastado para marco metálico
          width: 2.0, // Borde más grueso
        ),
        // Sombra pesada para dar profundidad y peso
        boxShadow: [
          BoxShadow(
            color: Colors.black, // Sombra negra pura
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: 4, // Spread aumentado para look más pesado
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 8,
            offset: const Offset(0, 3),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section (Top)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nombre del ítem con fuente gótica y gradiente plata-blanco
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFFC0C0C0), // Plata
                      Colors.white, // Blanco
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: Text(
                    item.name,
                    style: GoogleFonts.pirataOne(
                      fontSize: 22, // Texto más grande
                      fontWeight: FontWeight.w400,
                      letterSpacing: 1.0,
                      color: Colors.white, // Necesario para ShaderMask
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 6),
                // Tipo del ítem como tag pequeño
                Text(
                  item.type.toUpperCase(), // Todo en mayúsculas
                  style: TextStyle(
                    color: const Color(0xFF808080), // Gris apagado
                    fontSize: 10, // Más pequeño
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.0, // Espaciado amplio como tag
                  ),
                ),
              ],
            ),
          ),
          
          // Image Section (Middle) - Toma la mayor parte del espacio
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(4), // Esquinas menos redondeadas para match con el contenedor
              ),
              child: _buildCharacterImage(item),
            ),
          ),
          
          // Footer con precios (Bottom)
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0f0f0f), // Color más oscuro, casi negro
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(4), // Match con el contenedor principal
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Currency 1 Display (Left side) - Rojo sangre (Street Cred)
                if (item.priceCurrency1 > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B0000), // Rojo sangre oscuro
                      borderRadius: BorderRadius.circular(2), // Bordes casi rectos
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3), // Borde claro delgado
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: Color(0xFFFF6B6B), // Rojo más claro para el icono
                          size: 22,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.priceCurrency1.toString(),
                          style: GoogleFonts.pirataOne(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Currency 2 Display (Right side) - Verde metálico oscuro (Cash)
                if (item.priceCurrency2 > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E4D2E), // Verde metálico oscuro
                      borderRadius: BorderRadius.circular(2), // Bordes casi rectos
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3), // Borde claro delgado
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.diamond,
                          color: Color(0xFF90EE90), // Verde más claro para el icono
                          size: 22,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.priceCurrency2.toString(),
                          style: GoogleFonts.pirataOne(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Si no hay precios, mostrar un mensaje
                if (item.priceCurrency1 == 0 && item.priceCurrency2 == 0)
                  const Text(
                    'Gratis',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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

