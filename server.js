// Servidor HTTP simple para probar el juego
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = 8000;

const mimeTypes = {
    '.html': 'text/html',
    '.js': 'text/javascript',
    '.css': 'text/css',
    '.json': 'application/json',
    '.png': 'image/png',
    '.jpg': 'image/jpg',
    '.gif': 'image/gif',
    '.svg': 'image/svg+xml',
    '.wav': 'audio/wav',
    '.mp4': 'video/mp4',
    '.woff': 'application/font-woff',
    '.ttf': 'application/font-ttf',
    '.eot': 'application/vnd.ms-fontobject',
    '.otf': 'application/font-otf',
    '.wasm': 'application/wasm'
};

const server = http.createServer((req, res) => {
    const clientIP = req.connection.remoteAddress || req.socket.remoteAddress;
    console.log(`📱 ${req.method} ${req.url} desde ${clientIP}`);

    // Headers CORS para permitir acceso desde cualquier origen
    const headers = {
        'Content-Type': 'text/html',
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type'
    };

    // Manejar preflight OPTIONS
    if (req.method === 'OPTIONS') {
        res.writeHead(200, headers);
        res.end();
        return;
    }

    let filePath = '.' + req.url;
    if (filePath === './') {
        filePath = './index.html';
    }

    const extname = String(path.extname(filePath)).toLowerCase();
    const contentType = mimeTypes[extname] || 'application/octet-stream';
    
    // Actualizar Content-Type en headers
    headers['Content-Type'] = contentType;

    fs.readFile(filePath, (error, content) => {
        if (error) {
            if (error.code === 'ENOENT') {
                res.writeHead(404, headers);
                res.end('<h1>404 - Archivo no encontrado</h1>', 'utf-8');
            } else {
                res.writeHead(500, headers);
                res.end(`Error del servidor: ${error.code}`, 'utf-8');
            }
        } else {
            res.writeHead(200, headers);
            res.end(content, 'utf-8');
        }
    });
});

server.listen(PORT, '0.0.0.0', () => {
    const os = require('os');
    const networkInterfaces = os.networkInterfaces();
    let localIP = 'localhost';
    
    // Encontrar la IP local
    for (const interfaceName in networkInterfaces) {
        const interfaces = networkInterfaces[interfaceName];
        for (const iface of interfaces) {
            if (iface.family === 'IPv4' && !iface.internal) {
                localIP = iface.address;
                break;
            }
        }
        if (localIP !== 'localhost') break;
    }
    
    console.log(`\n🚀 Servidor iniciado exitosamente!`);
    console.log(`\n📍 URLs de acceso:`);
    console.log(`   - Desde esta computadora: http://localhost:${PORT}`);
    console.log(`   - Desde tu dispositivo móvil: http://${localIP}:${PORT}`);
    console.log(`\n📱 INSTRUCCIONES PARA TU DISPOSITIVO MÓVIL:`);
    console.log(`   1. Asegúrate de que tu móvil/tablet esté en la MISMA red WiFi`);
    console.log(`   2. Abre el navegador en tu dispositivo`);
    console.log(`   3. Escribe exactamente: http://${localIP}:${PORT}`);
    console.log(`\n   ⚠️  Si no funciona, verifica:`);
    console.log(`   - Que ambos dispositivos estén en la misma WiFi`);
    console.log(`   - Que el firewall de Windows permita conexiones en el puerto ${PORT}`);
    console.log(`\n🔍 El servidor está escuchando en todas las interfaces (0.0.0.0:${PORT})`);
    console.log(`📊 Esperando conexiones...\n`);
});

