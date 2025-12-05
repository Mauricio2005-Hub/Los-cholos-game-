// Rutas de assets del juego
class AssetPaths {
  // Fondo del lobby - Video principal (reemplaza la imagen)
  static const String lobbyVideoBackground = 'assets/videos/Whisk_uzyycdo5kdm3czmw0yymfdotmzy2qtl1czyy0iy.mp4'; // Video de fondo del lobby
  // Video de introducción del pase de batalla
  static const String battlePassIntroVideo = 'assets/videos/intropasedebatalla.mp4'; // Video de introducción del pase de batalla
  // Fondo del lobby - Imagen principal (deshabilitada - ahora se usa video)
  static const String lobbyBackground = 'assets/images/lobby/background/cronicas.png'; // Imagen principal del lobby (respaldo)
  
  // Fondo del lobby (deshabilitado temporalmente)
  static const String skySunset = 'assets/images/lobby/background/atardecer.png'; // Imagen real: atardecer.png
  static const String buildingsLeft = 'assets/images/lobby/background/edificio_izq.png'; // Imagen real: edificio_izq.png
  static const String buildingsRight = 'assets/images/lobby/background/edificio_derech.png'; // Imagen real: edificio_derech.png
  static const String streetAsphalt = 'assets/images/lobby/background/calle.png'; // Imagen real: calle.png

  // Mural
  static const String muralComplete = 'assets/images/lobby/mural/mural.png'; // Imagen real: mural.png (mural completo)
  static const String wallConcrete = 'assets/images/lobby/mural/wall_concrete.png';
  static const String virginMary = 'assets/images/lobby/mural/virgin_mary.png';
  static const String eagleLeft = 'assets/images/lobby/mural/eagle_left.png';
  static const String eagleRight = 'assets/images/lobby/mural/eagle_right.png';
  static const String rosesChains = 'assets/images/lobby/mural/roses_chains.png';
  static const String sugarSkull = 'assets/images/lobby/mural/sugar_skull.png';
  static const String dice = 'assets/images/lobby/mural/dice.png';

  // Objetos urbanos
  static const String trashBin = 'assets/images/lobby/objects/trash_bin.png';
  static const String lightPole = 'assets/images/lobby/objects/light_pole.png';
  static const String lowrider = 'assets/images/lobby/objects/lowrider.png';
  static const String buttons = 'assets/images/lobby/objects/botones.png'; // Imagen de botones UI
  static const String moneyDiamondsShop = 'assets/images/lobby/objects/dinero_diamantes_shop.png'; // Dinero, diamantes y shop
  static const String battlePass = 'assets/images/lobby/objects/pase_batalla.png'; // Pase de batalla
  static const String lockIcon = 'assets/images/lobby/objects/candado-removebg-preview.png'; // Icono de candado
  static const String crystalCoin = 'assets/images/lobby/objects/cristalcoin.png'; // Moneda de cristal
  static const String moneyIcon = 'assets/images/lobby/objects/dinero.png'; // Icono de dinero/billetes
  static const String jugarButton = 'assets/images/lobby/objects/botonjugar.png'; // Botón JUGAR central

  // Grafitis
  static const String tagJans = 'assets/images/lobby/graffiti/tag_jans.png';
  static const String tagHamaca = 'assets/images/lobby/graffiti/tag_hamaca.png';

  // UI
  static const String buttonNormal = 'assets/images/ui/buttons/button_normal.png';
  static const String buttonPressed = 'assets/images/ui/buttons/button_pressed.png';
  static const String buttonHover = 'assets/images/ui/buttons/button_hover.png';
  static const String profileMask = 'assets/images/ui/icons/profile_mask.png';
  static const String sugarSkullIcon = 'assets/images/ui/icons/sugar_skull_icon.png';
  static const String lowriderIcon = 'assets/images/ui/icons/lowrider_icon.png';
  static const String dineroMercado = 'assets/images/ui/icons/dineromercado.png'; // Icono de billetes para mercado negro
  static const String dineroPaseBatalla = 'assets/images/ui/icons/dinero_pasebatalla.png'; // Icono de dinero para pase de batalla
  static const String candadoIcon = 'assets/images/ui/icons/candado.png'; // Icono de candado para pase de batalla

  // Verificar si un asset existe
  static bool assetExists(String path) {
    // Esta función se puede implementar para verificar si un asset existe
    // Por ahora, siempre retorna false para usar el renderizado programático
    return false;
  }
}

