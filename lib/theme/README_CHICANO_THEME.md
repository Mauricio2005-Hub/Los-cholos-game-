# Tema Chicano - Estética de Barrio Chicano / Muralismo Urbano

## 📋 Descripción

Este tema implementa la estética visual de "Barrio Chicano" o "Muralismo Urbano Interactivo" inspirada en la cultura de bandas mexicanas/chicanas, el arte callejero y la vida urbana del sur de California.

## 🎨 Paleta de Colores

### Colores Base (El Entorno)
- **Gris Concreto** (`concreteGrey`): `#7D7D7D` - Para paredes y aceras
- **Azul Rey / Azul Marino** (`royalBlue`, `surBlue`): `#003366`, `#004080` - Color clave "Sur"
- **Negro y Blanco** (`pureBlack`, `pureWhite`): Alto contraste

### Colores de Acento
- **Rojo Oscuro** (`darkRed`): `#8B0000` - Para botones de peligro o notificaciones
- **Dorado / Amarillo Ocre** (`gold`): `#D4AF37` - Para elementos destacados o premium
- **Verde Oscuro** (`darkGreen`): `#2D5016` - Similar al "verde botella"

## 🔤 Tipografía

### Fuentes Requeridas

#### Para Títulos (Old English / Blackletter):
- **OldEnglish** - Fuente estilo gótica/blackletter
- **Alternativas**: 
  - "Engravers Old English"
  - "Blackletter"
  - "Old English Text MT"

#### Para Texto del Cuerpo (Sans-serif en mayúsculas):
- **Impact** - Fuente sans-serif simple en mayúsculas
- **Alternativas**:
  - "Bebas Neue"
  - "Oswald"
  - "Arial Black"

### Configuración de Fuentes

1. **Descargar fuentes**:
   - Old English: Puedes usar fuentes gratuitas de Google Fonts o descargar de sitios como dafont.com
   - Impact: Viene preinstalada en la mayoría de los sistemas

2. **Agregar fuentes al proyecto**:
   - Crea una carpeta `assets/fonts/` en la raíz del proyecto
   - Coloca los archivos `.ttf` o `.otf` de las fuentes allí

3. **Configurar en `pubspec.yaml`**:
```yaml
flutter:
  fonts:
    - family: OldEnglish
      fonts:
        - asset: assets/fonts/OldEnglish.ttf
    - family: Impact
      fonts:
        - asset: assets/fonts/Impact.ttf
```

4. **Nota**: Si no puedes usar fuentes personalizadas, el tema usará fuentes del sistema por defecto. Puedes modificar `chicano_theme.dart` para usar fuentes alternativas.

## 🎨 Elementos de UI

### Botones
- **Estilo**: Rectángulos nítidos y definidos (no redondeados)
- **Textura**: Efecto sutil de estuco/concreto
- **Bordes**: Bordes nítidos (stroke) de color blanco o negro
- **Efectos**: Sombras duras, sin blur suave

### Paneles
- **Fondo**: Color oscuro con transparencia
- **Bordes**: Bordes definidos con color de acento
- **Sombras**: Sombras duras (offset sin blur)

### Texturas
- **Concreto**: Patrón de puntos aleatorios
- **Ladrillo**: Patrón de ladrillos con mortero
- **Grano de Película**: Efecto de grano sobre toda la escena

## 🎯 Iconografía

### Iconos Personalizados
- **Máscara de Payaso** (`ClownMaskIcon`): Para perfil (dualidad "ríe ahora, llora después")
- **Calavera de Azúcar** (`SugarSkullIcon`): Para perfil alternativo
- **Llave Inglesa** (`WrenchIcon`): Para configuración
- **Puerta de Valla** (`GateIcon`): Para salir
- **Estrella** (`StarIcon`): Para premium

## 📁 Estructura de Archivos

```
lib/
├── theme/
│   ├── chicano_theme.dart          # Tema principal con colores, estilos y texturas
│   └── README_CHICANO_THEME.md     # Este archivo
├── widgets/
│   ├── chicano_button.dart         # Botones estilo Chicano
│   ├── chicano_character_display.dart  # Display del personaje
│   ├── chicano_background.dart     # Fondo con texturas
│   └── chicano_icons.dart          # Iconos personalizados
└── screens/
    └── lobby_screen.dart           # Pantalla del lobby usando el tema
```

## 🚀 Uso

### Importar el Tema
```dart
import '../theme/chicano_theme.dart';
import '../widgets/chicano_button.dart';
import '../widgets/chicano_background.dart';
```

### Usar Colores
```dart
Container(
  color: ChicanoColors.surBlue,
  child: Text('Texto', style: TextStyle(color: ChicanoColors.gold)),
)
```

### Usar Botones
```dart
ChicanoButton(
  text: 'JUGAR',
  onPressed: () {},
  backgroundColor: ChicanoColors.darkRed,
  borderColor: ChicanoColors.bloodRed,
  width: 300,
  height: 60,
)
```

### Usar Fondo
```dart
ChicanoBackground(
  showBrickTexture: true,
  showConcreteTexture: true,
  showFilmGrain: true,
  child: YourContent(),
)
```

### Usar Estilos de Texto
```dart
Text('Título', style: ChicanoTextStyles.oldEnglishTitle)
Text('Cuerpo', style: ChicanoTextStyles.impactBody)
Text('Etiqueta', style: ChicanoTextStyles.impactLabel)
```

## 🎨 Personalización

Puedes personalizar el tema modificando:
- **Colores**: Edita `ChicanoColors` en `chicano_theme.dart`
- **Tipografía**: Modifica `ChicanoTextStyles` en `chicano_theme.dart`
- **Texturas**: Ajusta los pintores en `chicano_background.dart`
- **Botones**: Personaliza `ChicanoButton` en `chicano_button.dart`

## 📝 Notas

- El efecto de grano de película puede afectar el rendimiento en dispositivos de gama baja. Puedes deshabilitarlo con `showFilmGrain: false`.
- Las texturas se generan programáticamente. Para mejores resultados, puedes usar imágenes reales.
- Las fuentes Old English son opcionales pero altamente recomendadas para la autenticidad visual.

## 🔗 Recursos

- [Google Fonts](https://fonts.google.com/) - Para encontrar fuentes alternativas
- [DaFont](https://www.dafont.com/) - Para descargar fuentes Old English
- [Chicano Art](https://en.wikipedia.org/wiki/Chicano_art) - Referencia cultural

---

**Desarrollado con ❤️ para LOS CHOLOS**

