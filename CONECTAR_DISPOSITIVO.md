# 📱 Cómo Conectar tu Dispositivo Móvil por USB

## Para Android:

### Paso 1: Habilitar Opciones de Desarrollador
1. Ve a **Configuración** → **Acerca del teléfono**
2. Toca **Número de compilación** 7 veces hasta que aparezca "Eres un desarrollador"

### Paso 2: Activar Depuración USB
1. Ve a **Configuración** → **Opciones de desarrollador**
2. Activa **Depuración USB**
3. Activa **Instalar vía USB** (si está disponible)

### Paso 3: Conectar el Dispositivo
1. Conecta tu dispositivo Android por USB a la computadora
2. En tu dispositivo, cuando aparezca el diálogo "Permitir depuración USB", marca **Permitir siempre desde esta computadora** y toca **Permitir**

### Paso 4: Verificar Conexión
Ejecuta en PowerShell:
```powershell
flutter devices
```

Deberías ver tu dispositivo listado.

## Para iOS (iPhone/iPad):

### Requisitos:
- Mac con Xcode instalado
- O usar un servicio de desarrollo remoto

### Paso 1: Conectar iPhone
1. Conecta tu iPhone por USB
2. Confía en la computadora cuando aparezca el mensaje

### Paso 2: Verificar
```powershell
flutter devices
```

## Solución de Problemas:

### Si el dispositivo no aparece:

1. **Verifica que el cable USB funcione** (debe ser de datos, no solo carga)

2. **Instala los drivers USB**:
   - Para Android: Descarga Android USB Driver desde el sitio de Android
   - O instala Android Studio que incluye los drivers

3. **Reinicia el servicio ADB** (si tienes Android Studio):
   ```powershell
   # Si tienes Android Studio instalado, los drivers deberían estar
   ```

4. **Verifica el modo USB**:
   - En tu dispositivo, cuando lo conectes, selecciona **Transferencia de archivos (MTP)** o **PTP**

5. **Prueba otro puerto USB** en tu computadora

6. **Reinicia ambos dispositivos** (computadora y móvil)

## Comandos Útiles:

```powershell
# Ver dispositivos conectados
flutter devices

# Ver más detalles
flutter doctor -v

# Ejecutar en el dispositivo
flutter run -d <device-id>

# Ver logs del dispositivo
flutter logs
```

## Alternativa: Usar WiFi (si USB no funciona)

1. Conecta el dispositivo por USB primero
2. Ejecuta: `flutter run -d <device-id>`
3. Una vez conectado, puedes desconectar el USB
4. La app seguirá funcionando vía WiFi

