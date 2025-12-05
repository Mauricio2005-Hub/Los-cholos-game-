import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Servicio para manejar compras in-app (IAP)
/// Gestiona la conexión con la tienda y el procesamiento de compras
class PaymentService {
  // Singleton pattern
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  // Instancia de InAppPurchase
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  // StreamSubscription para escuchar actualizaciones de compras
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  // IDs de productos disponibles
  static const Set<String> _productIds = {
    'diamonds_50',
    'diamonds_100',
    'diamonds_300',
  };

  // Lista de productos disponibles desde la tienda
  List<ProductDetails> _products = [];
  List<ProductDetails> get products => _products;

  // Flag para verificar si la conexión está activa
  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  /// Inicializa el servicio de pagos
  /// Configura el listener para actualizaciones de compras
  Future<void> initialize() async {
    // Verificar disponibilidad de la tienda
    _isAvailable = await _inAppPurchase.isAvailable();

    if (!_isAvailable) {
      debugPrint('PaymentService: La tienda no está disponible');
      return;
    }

    // Configurar listener para actualizaciones de compras
    _purchaseSubscription = _inAppPurchase.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () {
        _purchaseSubscription?.cancel();
      },
      onError: (error) {
        debugPrint('PaymentService: Error en el stream de compras: $error');
      },
    );

    debugPrint('PaymentService: Inicializado correctamente');
  }

  /// Maneja las actualizaciones de compras
  /// Procesa estados: Pending, Completed, Error
  void _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case PurchaseStatus.pending:
          debugPrint(
            'PaymentService: Compra pendiente - ID: ${purchaseDetails.productID}',
          );
          break;

        case PurchaseStatus.purchased:
          debugPrint(
            'PaymentService: Compra completada - ID: ${purchaseDetails.productID}',
          );
          _deliverProduct(purchaseDetails);
          break;

        case PurchaseStatus.error:
          debugPrint(
            'PaymentService: Error en compra - ID: ${purchaseDetails.productID}, '
            'Error: ${purchaseDetails.error}',
          );
          break;

        case PurchaseStatus.restored:
          debugPrint(
            'PaymentService: Compra restaurada - ID: ${purchaseDetails.productID}',
          );
          _deliverProduct(purchaseDetails);
          break;

        case PurchaseStatus.canceled:
          debugPrint(
            'PaymentService: Compra cancelada - ID: ${purchaseDetails.productID}',
          );
          break;
      }

      // Marcar la transacción como completa si no está pendiente
      if (purchaseDetails.pendingCompletePurchase) {
        _inAppPurchase.completePurchase(purchaseDetails);
      }
    }
  }

  /// Entrega el producto comprado al usuario
  /// Por ahora solo imprime la cantidad de diamantes agregados
  void _deliverProduct(PurchaseDetails purchase) {
    // Extraer la cantidad de diamantes del ID del producto
    final productId = purchase.productID;
    int diamondAmount = 0;

    if (productId == 'diamonds_50') {
      diamondAmount = 50;
    } else if (productId == 'diamonds_100') {
      diamondAmount = 100;
    } else if (productId == 'diamonds_300') {
      diamondAmount = 300;
    }

    // Imprimir mensaje de confirmación
    debugPrint('Diamonds Added: +$diamondAmount');

    // TODO: Aquí se debería actualizar el GameManager para agregar los diamantes
    // Ejemplo: GameManager().addDiamonds(diamondAmount);
  }

  /// Carga los productos desde la tienda
  /// Obtiene los precios localizados automáticamente
  Future<bool> loadProducts() async {
    if (!_isAvailable) {
      debugPrint('PaymentService: No se pueden cargar productos, tienda no disponible');
      return false;
    }

    try {
      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(_productIds);

      if (response.error != null) {
        debugPrint(
          'PaymentService: Error al cargar productos: ${response.error}',
        );
        return false;
      }

      _products = response.productDetails;
      debugPrint(
        'PaymentService: ${_products.length} productos cargados exitosamente',
      );

      // Imprimir información de cada producto
      for (final product in _products) {
        debugPrint(
          'Producto: ${product.id} - Precio: ${product.price} ${product.currencyCode}',
        );
      }

      return true;
    } catch (e) {
      debugPrint('PaymentService: Excepción al cargar productos: $e');
      return false;
    }
  }

  /// Obtiene los IDs de productos disponibles
  static Set<String> get productIds => _productIds;

  /// Obtiene un producto por su ID
  ProductDetails? getProductById(String productId) {
    try {
      return _products.firstWhere(
        (product) => product.id == productId,
      );
    } catch (e) {
      debugPrint('PaymentService: Producto no encontrado: $productId');
      return null;
    }
  }

  /// Inicia el proceso de compra de un producto usando ProductDetails
  Future<bool> buyProduct(ProductDetails productDetails) async {
    if (!_isAvailable) {
      debugPrint('PaymentService: No se puede comprar, tienda no disponible');
      return false;
    }

    try {
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: productDetails,
      );

      return await _inAppPurchase.buyConsumable(
        purchaseParam: purchaseParam,
      );
    } catch (e) {
      debugPrint('PaymentService: Error al iniciar compra: $e');
      return false;
    }
  }

  /// Inicia el proceso de compra de un producto usando su ID
  Future<bool> buyProductById(String productId) async {
    final product = getProductById(productId);
    if (product == null) {
      debugPrint('PaymentService: No se puede comprar, producto no encontrado: $productId');
      return false;
    }
    return buyProduct(product);
  }

  /// Limpia los recursos del servicio
  void dispose() {
    _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
  }
}

