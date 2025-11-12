# Don Matón - Videojuego de Peleas y Guerra

Videojuego móvil de peleas y guerra protagonizado por **Don Matón**.

## 🎮 Características

### ✨ Sistema de Historia
- Introducción narrativa al inicio del juego
- Presentación del personaje principal Don Matón

### 🏠 Lobby/Menú Principal
- Personalización completa de Don Matón:
  - **Ropa**: Cambio de vestimenta
  - **Armas**: Selección de armamento
  - **Mochilas**: Diferentes opciones de mochilas
  - **Accesorios**: Varios accesorios disponibles

### 🎁 Pase de Batalla
Sistema de progresión con dos niveles:

- **Pase Gratuito**: Disponible para todos los jugadores
  - Recompensas cada 5 niveles
  - Incluye dinero, diamantes y algunos items

- **Pase Premium**: Costo de 80 pesos (diamantes)
  - Recompensas exclusivas en cada nivel
  - Items únicos y premium
  - Mayor cantidad de recursos

### ⚔️ Sistema de Combate (Acción en Tiempo Real)
- **Joystick Virtual**: Control de movimiento en el lado izquierdo de la pantalla
- **Botón de Disparo**: Botón de ataque en el lado derecho, diseñado para jugar con 2 manos
- **Movimiento Fluido**: Control total del personaje con física en tiempo real
- **Sistema de Armas**: 
  - Arma inicial: **Bate de Béisbol** ⚾
  - Recolección de armas durante la partida
  - Cambio de armas desde la mochila
- **Enemigos Dinámicos**: Enemigos que se mueven y atacan automáticamente
- **Sistema de Vida**: Barra de vida visible en la parte superior
- **Mochila**: Sistema de inventario durante la partida en la parte inferior/centro
  - Ver armas recogidas
  - Cambiar de arma en cualquier momento
- **Recolección de Items**: Recolecta armas y salud del mapa
- **Recompensas**: Experiencia y dinero al derrotar enemigos

### 💰 Sistema de Economía
- **Dinero**: Moneda principal del juego
- **Diamantes**: Moneda premium para compras especiales

## 🚀 Cómo Jugar

1. Abre `index.html` en un navegador web moderno
2. El juego se adapta automáticamente a dispositivos móviles
3. Navega por las diferentes escenas usando los botones

## 📁 Estructura del Proyecto

```
don_maton_juegofinal/
├── index.html              # Página principal
├── styles/
│   └── main.css           # Estilos principales
├── js/
│   ├── config.js          # Configuración del juego
│   ├── main.js            # Inicialización
│   ├── scenes/            # Escenas del juego
│   │   ├── IntroScene.js      # Escena de introducción/historia
│   │   ├── LobbyScene.js      # Lobby y personalización
│   │   ├── BattlePassScene.js # Pase de batalla
│   │   └── GameScene.js       # Escena de combate (acción en tiempo real)
│   ├── components/        # Componentes del juego
│   │   ├── VirtualJoystick.js # Joystick virtual para móvil
│   │   └── WeaponSystem.js    # Sistema de armas
│   └── managers/          # Gestores del juego
│       ├── GameManager.js      # Gestor principal
│       ├── EconomyManager.js   # Gestor de economía
│       ├── BattlePassManager.js # Gestor del pase
│       └── InventoryManager.js  # Gestor de inventario
└── README.md              # Este archivo
```

## 🛠️ Tecnologías Utilizadas

- **HTML5**: Estructura
- **CSS3**: Estilos y diseño responsive
- **JavaScript**: Lógica del juego
- **Phaser.js 3.70.0**: Motor de juego (CDN)

## 💾 Almacenamiento

El juego guarda automáticamente el progreso del jugador en `localStorage` del navegador:
- Datos del jugador
- Inventario
- Progreso del pase de batalla
- Recursos (dinero y diamantes)

## 📱 Compatibilidad Móvil

El juego está optimizado para dispositivos móviles:
- Diseño responsive
- Controles táctiles
- Interfaz adaptativa
- Meta tags para PWA

## 🎯 Próximas Mejoras

- Más tipos de enemigos
- Sistema de niveles del jugador
- Tienda de items
- Más opciones de personalización
- Efectos visuales mejorados
- Sonidos y música

## 📝 Notas

- El juego funciona completamente en el navegador
- No requiere instalación
- Compatible con Chrome, Firefox, Safari y Edge
- Optimizado para pantallas táctiles

---

**Desarrollado con ❤️ para Don Matón**

