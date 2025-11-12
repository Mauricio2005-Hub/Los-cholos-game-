// Inicialización del juego
window.addEventListener('load', () => {
    try {
        console.log('🚀 Iniciando juego LOS CHOLOS...');
        
        // Verificar que Phaser esté cargado
        if (typeof Phaser === 'undefined') {
            console.error('❌ ERROR: Phaser no está cargado');
            document.body.innerHTML = '<div style="color: white; text-align: center; padding: 50px; font-size: 24px;">ERROR: Phaser no se cargó correctamente</div>';
            return;
        }
        console.log('✅ Phaser cargado correctamente');
        
        // Verificar que DeviceDetector esté disponible
        if (typeof DeviceDetector === 'undefined') {
            console.error('❌ ERROR: DeviceDetector no está definido');
        } else {
            // Detectar dispositivo y mostrar información
            const deviceInfo = DeviceDetector.logDeviceInfo();
        }
        
        // Verificar que las escenas estén definidas
        if (typeof StartScene === 'undefined') {
            console.error('❌ ERROR: StartScene no está definida');
            return;
        }
        console.log('✅ StartScene definida');
        
        // Configurar escenas (StartScene es la primera)
        GameConfig.scene = [
            StartScene,
            IntroScene,
            LobbyScene,
            BattlePassScene,
            GameScene
        ];
        
        console.log('✅ Escenas configuradas:', GameConfig.scene.length);
        
        // Crear instancia del juego
        console.log('🎮 Creando instancia de Phaser...');
        const game = new Phaser.Game(GameConfig);
        console.log('✅ Juego creado exitosamente');
        
        // Verificar que la escena se haya iniciado
        setTimeout(() => {
            const startScene = game.scene.getScene('StartScene');
            if (startScene) {
                console.log('✅ StartScene está activa');
                console.log('Estado de la escena:', startScene.scene.isActive() ? 'ACTIVA' : 'INACTIVA');
                console.log('Cámara:', startScene.cameras.main);
                console.log('Ancho:', startScene.cameras.main.width);
                console.log('Alto:', startScene.cameras.main.height);
            } else {
                console.error('❌ StartScene no se encontró');
                // Intentar iniciar manualmente
                console.log('Intentando iniciar StartScene manualmente...');
                game.scene.start('StartScene');
            }
        }, 500);
        
        // Ajustar tamaño en resize
        window.addEventListener('resize', () => {
            if (game && game.scale) {
                game.scale.resize(window.innerWidth, window.innerHeight);
            }
        });
        
    } catch (error) {
        console.error('❌ ERROR CRÍTICO:', error);
        console.error('Stack:', error.stack);
        document.body.innerHTML = `
            <div style="color: white; text-align: center; padding: 50px; font-size: 20px; background: #000;">
                <h1>ERROR AL INICIAR EL JUEGO</h1>
                <p>${error.message}</p>
                <p style="font-size: 14px; color: #888;">Revisa la consola para más detalles</p>
            </div>
        `;
    }
});

