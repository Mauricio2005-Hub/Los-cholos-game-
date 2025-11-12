# 🚀 Cómo Abrir el Juego en tu Dispositivo Móvil

## Opción 1: Servidor Local (Recomendado)

### Paso 1: Instalar Node.js (si no lo tienes)
1. Ve a https://nodejs.org/
2. Descarga e instala Node.js
3. Verifica la instalación abriendo PowerShell/CMD y escribiendo:
   ```
   node --version
   ```

### Paso 2: Iniciar el Servidor
1. Abre PowerShell/CMD en la carpeta del proyecto
2. Ejecuta:
   ```
   node server.js
   ```
3. Verás un mensaje como:
   ```
   🚀 Servidor iniciado en http://localhost:8000
   ```

### Paso 3: Acceder desde tu Dispositivo Móvil

#### Encontrar tu IP:
- **Windows**: Abre PowerShell y escribe `ipconfig`
  - Busca "Adaptador de Ethernet" o "Adaptador de LAN inalámbrica"
  - Busca la línea "IPv4" (ejemplo: 192.168.1.100)

- **Mac/Linux**: Abre Terminal y escribe `ifconfig` o `ip addr`
  - Busca "inet" en la sección de tu WiFi

#### Conectar desde tu móvil:
1. Asegúrate de que tu móvil esté en la **misma red WiFi** que tu computadora
2. Abre el navegador en tu móvil
3. Escribe: `http://TU_IP:8000`
   - Ejemplo: `http://192.168.1.100:8000`

## Opción 2: Abrir Directamente (Puede tener limitaciones)

1. Copia el archivo `index.html` a tu dispositivo
2. Abre el archivo con un navegador
3. **Nota**: Algunas funciones pueden no funcionar por restricciones de seguridad del navegador

## Opción 3: Usar un Servidor de Desarrollo Online

Puedes usar servicios como:
- **ngrok**: https://ngrok.com/
- **localtunnel**: https://localtunnel.github.io/www/
- **VS Code Live Server**: Si usas VS Code

## 🔧 Solución de Problemas

### El servidor no inicia:
- Verifica que Node.js esté instalado: `node --version`
- Verifica que el puerto 8000 no esté en uso

### No puedo acceder desde el móvil:
- Verifica que ambos dispositivos estén en la misma red WiFi
- Verifica que el firewall de Windows no esté bloqueando el puerto 8000
- Prueba desactivar temporalmente el firewall

### El juego no carga:
- Abre la consola del navegador (F12)
- Revisa si hay errores en la consola
- Verifica que todos los archivos .js estén cargando correctamente

