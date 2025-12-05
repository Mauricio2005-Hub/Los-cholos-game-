// Modelo para ítems de la tienda
class ShopItem {
  final String id;
  final String name;
  final String imagePath;
  final int priceCurrency1; // Moneda púrpura (o primera moneda)
  final int priceCurrency2; // Gemas verdes (o segunda moneda)
  final String type; // Tipo de ítem (e.g., "ASPECTO")

  const ShopItem({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.priceCurrency1,
    required this.priceCurrency2,
    required this.type,
  });

  // Método para crear una copia con algunos campos modificados
  ShopItem copyWith({
    String? id,
    String? name,
    String? imagePath,
    int? priceCurrency1,
    int? priceCurrency2,
    String? type,
  }) {
    return ShopItem(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      priceCurrency1: priceCurrency1 ?? this.priceCurrency1,
      priceCurrency2: priceCurrency2 ?? this.priceCurrency2,
      type: type ?? this.type,
    );
  }
}

