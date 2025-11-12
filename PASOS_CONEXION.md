# 📱 PASOS PARA CONECTAR TU DISPOSITIVO ANDROID

## ⚠️ IMPORTANTE: Sigue estos pasos en orden

### 1️⃣ HABILITAR OPCIONES DE DESARROLLADOR EN TU ANDROID

1. Abre **Configuración** en tu dispositivo Android
2. Ve a **Acerca del teléfono** (o **Acerca del dispositivo**)
3. Busca **Número de compilación** (o **Build number**)
4. **Toca 7 veces** en "Número de compilación"
5. Verás un mensaje: "Eres un desarrollador" ✅

### 2️⃣ ACTIVAR DEPURACIÓN USB

1. Vuelve a **Configuración**
2. Busca **Opciones de desarrollador** (o **Developer options**)
3. Activa el interruptor en la parte superior
4. Busca y activa:
   - ✅ **Depuración USB** (USB debugging)
   - ✅ **Instalar vía USB** (si está disponible)
   - ✅ **Permitir depuración USB** (si aparece)

### 3️⃣ CONECTAR EL DISPOSITIVO

1. Conecta tu dispositivo Android a la computadora con el cable USB
2. En tu dispositivo aparecerá un diálogo: **"¿Permitir depuración USB?"**
3. Marca la casilla: **"Permitir siempre desde esta computadora"**
4. Toca **Permitir** o **OK**

### 4️⃣ VERIFICAR EN LA COMPUTADORA

Después de conectar, ejecuta en PowerShell:

```powershell
flutter devices
```

**Deberías ver algo como:**
```
sdk gphone64 arm64 (mobile) • emulator-5554 • android-arm64  • Android 14 (API 34)
```

O el nombre de tu dispositivo físico.

### 5️⃣ EJECUTAR LA APLICACIÓN

Una vez que veas tu dispositivo listado:

```powershell
flutter run
```

O si hay múltiples dispositivos:

```powershell
flutter run -d <device-id>
```

## 🔧 SI EL DISPOSITIVO NO APARECE:

### Verifica:
- ✅ El cable USB es de **datos** (no solo carga)
- ✅ El cable está bien conectado
- ✅ La depuración USB está **activada**
- ✅ Aceptaste el diálogo de "Permitir depuración USB"

### Prueba:
1. **Desconecta y vuelve a conectar** el cable
2. **Reinicia** tu dispositivo Android
3. **Cambia el modo USB** en la notificación: toca "Cargando por USB" → selecciona **"Transferencia de archivos (MTP)"**
4. **Prueba otro puerto USB** en tu computadora

### Si sigue sin funcionar:

Ejecuta estos comandos uno por uno:

```powershell
# Reiniciar servidor ADB
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" kill-server
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" start-server
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
```

## 📞 ¿NECESITAS AYUDA?

Si después de seguir estos pasos el dispositivo no aparece, comparte:
1. ¿Qué marca/modelo es tu dispositivo Android?
2. ¿Qué versión de Android tiene?
3. ¿Aparece algún mensaje en tu dispositivo cuando lo conectas?

