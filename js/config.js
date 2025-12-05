// Configuración del juego
const GameConfig = {
    // Dimensiones del juego (ajustables para móvil)
    width: window.innerWidth > 768 ? 1280 : window.innerWidth,
    height: window.innerHeight > 1024 ? 720 : window.innerHeight,
    
    // Configuración de Phaser
    type: Phaser.AUTO,
    parent: 'game-container',
    backgroundColor: '#1a1a2e',
    scale: {
        mode: Phaser.Scale.FIT,
        autoCenter: Phaser.Scale.CENTER_BOTH,
        width: window.innerWidth > 768 ? 1280 : window.innerWidth,
        height: window.innerHeight > 1024 ? 720 : window.innerHeight
    },
    
    // Física
    physics: {
        default: 'arcade',
        arcade: {
            gravity: { y: 0 },
            debug: false
        }
    },
    
    // Escenas (se configuran en main.js)
    scene: [],
    
    // Iniciar automáticamente
    autoStart: false
};

// Precio del pase premium
const BATTLE_PASS_PREMIUM_PRICE = 95; // 95 diamantes

// Configuración de economía
const EconomyConfig = {
    initialMoney: 1000,
    initialDiamonds: 50,
    initialCristalcoin: 0
};

