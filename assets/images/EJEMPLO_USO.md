# 📖 Ejemplo de Uso de Assets

## 🚀 Cómo Funciona el Sistema

El sistema de assets está diseñado para:
1. **Intentar cargar imágenes** de las carpetas de assets
2. **Usar renderizado programático** si las imágenes no existen
3. **No romper la app** si faltan imágenes

## 🔄 Cambiar entre Assets y Renderizado Programático

### Opción 1: Usar Assets (recomendado cuando tengas imágenes)
```dart
ChicanoLobbyPaintingWithAssets(
  gameTitle: 'LOS CHOLOS',
  showMural: true,
  useAssets: true, // Usa imágenes si están disponibles
  overlay: YourUIWidget(),
)
```

### Opción 2: Usar Renderizado Programático (fallback)
```dart
ChicanoLobbyPainting(
  gameTitle: 'LOS CHOLOS',
  showMural: true,
  overlay: YourUIWidget(),
)
```

O simplemente cambia `useAssets: false`:
```dart
ChicanoLobbyPaintingWithAssets(
  gameTitle: 'LOS CHOLOS',
  showMural: true,
  useAssets: false, // Usa renderizado programático
  overlay: YourUIWidget(),
)
```

## 📁 Estructura de Archivos

```
assets/images/
├── lobby/
│   ├── background/
│   │   ├── sky_sunset.png          ← Coloca aquí
│   │   ├── buildings_left.png      ← Coloca aquí
│   │   ├── buildings_right.png     ← Coloca aquí
│   │   └── street_asphalt.png      ← Coloca aquí
│   ├── mural/
│   │   ├── wall_concrete.png       ← Coloca aquí
│   │   ├── virgin_mary.png         ← Coloca aquí
│   │   ├── eagle_left.png          ← Coloca aquí
│   │   ├── eagle_right.png         ← Coloca aquí
│   │   ├── roses_chains.png        ← Coloca aquí
│   │   ├── sugar_skull.png         ← Coloca aquí
│   │   └── dice.png                ← Coloca aquí
│   ├── objects/
│   │   ├── trash_bin.png           ← Coloca aquí
│   │   ├── light_pole.png          ← Coloca aquí
│   │   └── lowrider.png            ← Coloca aquí
│   └── graffiti/
│       ├── tag_jans.png            ← Coloca aquí
│       └── tag_hamaca.png          ← Coloca aquí
└── ui/
    ├── buttons/
    │   ├── button_normal.png       ← Coloca aquí (opcional)
    │   ├── button_pressed.png      ← Coloca aquí (opcional)
    │   └── button_hover.png        ← Coloca aquí (opcional)
    └── icons/
        ├── profile_mask.png        ← Coloca aquí (opcional)
        ├── sugar_skull_icon.png    ← Coloca aquí (opcional)
        └── lowrider_icon.png       ← Coloca aquí (opcional)
```

## ✅ Pasos para Agregar Imágenes

1. **Crea o descarga las imágenes** siguiendo las especificaciones en `README_ASSETS.md`

2. **Coloca las imágenes** en las carpetas correspondientes:
   ```
   assets/images/lobby/background/sky_sunset.png
   assets/images/lobby/mural/wall_concrete.png
   etc.
   ```

3. **Ejecuta**:
   ```bash
   flutter pub get
   ```

4. **Asegúrate** de que `useAssets: true` en `lobby_screen.dart`:
   ```dart
   ChicanoLobbyPaintingWithAssets(
     useAssets: true, // ← Debe ser true
     ...
   )
   ```

5. **Ejecuta la app**:
   ```bash
   flutter run
   ```

## 🎯 Prioridades

### Alta Prioridad (Empezar aquí):
1. `sky_sunset.png` - Cielo con atardecer
2. `wall_concrete.png` - Pared de concreto
3. `virgin_mary.png` - Virgen de Guadalupe
4. `street_asphalt.png` - Calle de asfalto

### Media Prioridad:
5. `buildings_left.png` y `buildings_right.png` - Edificios
6. `roses_chains.png` - Rosas con cadenas
7. `eagle_left.png` y `eagle_right.png` - Águilas

### Baja Prioridad:
8. Objetos urbanos (bote de basura, poste de luz, lowrider)
9. Grafitis (tags)
10. Iconos UI

## 🔍 Verificar si las Imágenes se Cargaron

El sistema automáticamente:
- ✅ Intenta cargar cada imagen
- ✅ Usa renderizado programático si la imagen no existe
- ✅ No muestra errores si faltan imágenes
- ✅ Mejora la calidad visual cuando las imágenes están disponibles

## 💡 Consejos

1. **Empieza con 4 imágenes prioritarias** para ver la diferencia
2. **Agrega más imágenes gradualmente** según tengas tiempo
3. **Mantén el estilo consistente** en todas las imágenes
4. **Optimiza las imágenes** para reducir el tamaño del APK
5. **Prueba en diferentes dispositivos** para asegurar que se ven bien

## 🆘 Solución de Problemas

### Las imágenes no se muestran:
- Verifica que las imágenes estén en las carpetas correctas
- Verifica que los nombres de archivo sean exactos (case-sensitive)
- Ejecuta `flutter clean` y luego `flutter pub get`
- Verifica que `useAssets: true` en el código

### La app se ve igual:
- El sistema usa fallback automático, así que la app funcionará igual
- Las imágenes mejoran la calidad pero no son obligatorias
- Verifica que las imágenes se estén cargando correctamente

### Error al cargar imágenes:
- Verifica que los archivos PNG sean válidos
- Verifica que las rutas en `asset_paths.dart` sean correctas
- El sistema tiene fallback, así que no debería romper la app

---

**Nota**: El sistema funciona perfectamente sin imágenes (usando renderizado programático). Las imágenes son una mejora visual opcional.

