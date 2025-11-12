// Escena de Inicio - Pantalla Principal
class StartScene extends Phaser.Scene {
    constructor() {
        super({ key: 'StartScene' });
    }
    
    create() {
        const { width, height } = this.cameras.main;
        
        console.log('🎨 Creando StartScene...');
        console.log('Dimensiones:', width, 'x', height);
        console.log('Contenedor del juego:', document.getElementById('game-container'));
        
        // Establecer color de fondo de la cámara primero
        this.cameras.main.setBackgroundColor('#1a1a2e');
        this.cameras.main.setAlpha(1); // Asegurar que sea visible
        
        // Crear un rectángulo de prueba primero para verificar que algo se muestre
        const testRect = this.add.rectangle(width / 2, height / 2, 200, 100, 0xff0000);
        console.log('Rectángulo de prueba creado:', testRect);
        
        // Crear fondo de calle con pared
        this.createStreetBackground(width, height);
        console.log('Fondo creado');
        
        // Título "LOS CHOLOS" con estilo pandillero
        this.createTitle(width, height);
        console.log('Título creado');
        
        // Botón grande "INICIAR"
        this.createStartButton(width, height);
        console.log('Botón creado');
        
        // Mostrar información del dispositivo (siempre visible)
        this.showDeviceInfo(width, height);
        console.log('Info de dispositivo mostrada');
        
        console.log('✅ StartScene creada correctamente');
        console.log('Total de objetos en la escena:', this.children.list.length);
    }
    
    createStreetBackground(width, height) {
        // Cielo nocturno
        const sky = this.add.rectangle(0, 0, width, height * 0.6, 0x1a1a2e).setOrigin(0);
        
        // Estrellas
        for (let i = 0; i < 30; i++) {
            const x = Phaser.Math.Between(0, width);
            const y = Phaser.Math.Between(0, height * 0.4);
            const size = Phaser.Math.Between(1, 2);
            this.add.circle(x, y, size, 0xffffff, 0.8);
        }
        
        // Pared de fondo (ladrillos/grafiti)
        const wallHeight = height * 0.4;
        const wallY = height * 0.6;
        
        // Base de la pared
        const wall = this.add.rectangle(0, wallY, width, wallHeight, 0x3a3a3a).setOrigin(0);
        
        // Patrón de ladrillos
        const brickWidth = 40;
        const brickHeight = 20;
        const brickColor1 = 0x4a4a4a;
        const brickColor2 = 0x2a2a2a;
        
        for (let y = 0; y < wallHeight; y += brickHeight) {
            const offset = (y / brickHeight) % 2 === 0 ? 0 : brickWidth / 2;
            for (let x = offset; x < width; x += brickWidth) {
                const color = (x / brickWidth + y / brickHeight) % 2 === 0 ? brickColor1 : brickColor2;
                this.add.rectangle(x, wallY + y, brickWidth - 2, brickHeight - 2, color).setOrigin(0);
            }
        }
        
        // Grafiti en la pared
        this.add.text(width * 0.2, wallY + 30, 'X3', {
            fontSize: '60px',
            fontFamily: 'Arial',
            color: '#ff0000',
            stroke: '#000',
            strokeThickness: 3,
            angle: -15
        });
        
        this.add.text(width * 0.7, wallY + 50, '13', {
            fontSize: '50px',
            fontFamily: 'Arial',
            color: '#0000ff',
            stroke: '#fff',
            strokeThickness: 2,
            angle: 10
        });
        
        // Calle (asfalto)
        const street = this.add.rectangle(0, wallY + wallHeight, width, height * 0.4, 0x1a1a1a).setOrigin(0);
        
        // Líneas de la calle
        const lineSpacing = 60;
        for (let y = wallY + wallHeight + 20; y < height; y += lineSpacing) {
            this.add.rectangle(width / 2, y, width * 0.3, 3, 0xffff00, 0.6);
        }
        
        // Bordes de la acera
        this.add.rectangle(0, wallY + wallHeight, width, 5, 0x666666).setOrigin(0);
        
        // Poste de luz (opcional)
        const poleX = width * 0.85;
        this.add.rectangle(poleX, wallY, 8, wallHeight + 50, 0x333333).setOrigin(0, 0);
        this.add.circle(poleX + 4, wallY - 10, 15, 0xffaa00, 0.3);
    }
    
    createTitle(width, height) {
        const titleY = height * 0.15;
        const titleText = 'LOS CHOLOS';
        
        // Estilo pandillero/cholo para cada letra
        const letters = titleText.split('');
        const letterSpacing = 35;
        const startX = width / 2 - (letters.length * letterSpacing) / 2;
        
        letters.forEach((letter, index) => {
            // Rotación aleatoria para efecto pandillero
            const rotation = Phaser.Math.Between(-15, 15);
            const yOffset = Phaser.Math.Between(-5, 5);
            
            // Colores alternados (rojo y azul estilo pandillero)
            const color = index % 2 === 0 ? '#ff0000' : '#0000ff';
            
            const letterText = this.add.text(
                startX + index * letterSpacing,
                titleY + yOffset,
                letter,
                {
                    fontSize: '64px',
                    fontFamily: 'Arial',
                    fontWeight: 'bold',
                    color: color,
                    stroke: '#000',
                    strokeThickness: 6,
                    shadow: {
                        offsetX: 3,
                        offsetY: 3,
                        color: '#000',
                        blur: 5,
                        stroke: true,
                        fill: true
                    }
                }
            ).setOrigin(0.5)
             .setRotation(Phaser.Math.DegToRad(rotation));
            
            // Efecto de brillo intermitente
            this.tweens.add({
                targets: letterText,
                alpha: 0.7,
                duration: 1000,
                yoyo: true,
                repeat: -1,
                delay: index * 100
            });
        });
        
        // Sombra del título
        this.add.text(width / 2, titleY + 5, titleText, {
            fontSize: '64px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#000000',
            alpha: 0.5
        }).setOrigin(0.5).setDepth(-1);
    }
    
    createStartButton(width, height) {
        const buttonY = height * 0.7;
        const buttonWidth = width * 0.6;
        const buttonHeight = 80;
        
        // Botón grande
        const button = this.add.rectangle(
            width / 2,
            buttonY,
            buttonWidth,
            buttonHeight,
            0xff0000
        ).setInteractive({ useHandCursor: true })
         .setStrokeStyle(4, 0xffffff)
         .setDepth(100);
        
        // Sombra del botón
        this.add.rectangle(
            width / 2 + 5,
            buttonY + 5,
            buttonWidth,
            buttonHeight,
            0x000000,
            0.3
        ).setDepth(99);
        
        // Texto del botón
        const buttonText = this.add.text(width / 2, buttonY, 'INICIAR', {
            fontSize: '42px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff',
            stroke: '#000',
            strokeThickness: 4
        }).setOrigin(0.5)
          .setDepth(101);
        
        // Efectos visuales
        button.on('pointerover', () => {
            button.setScale(1.05);
            button.setFillStyle(0xff3333);
        });
        
        button.on('pointerout', () => {
            button.setScale(1);
            button.setFillStyle(0xff0000);
        });
        
        // Click para iniciar
        button.on('pointerdown', () => {
            // Efecto de pulsación
            this.tweens.add({
                targets: [button, buttonText],
                scale: 0.95,
                duration: 100,
                yoyo: true,
                onComplete: () => {
                    // Cambiar a la siguiente escena
                    this.cameras.main.fadeOut(500, 0, 0, 0);
                    this.cameras.main.once('camerafadeoutcomplete', () => {
                        this.scene.start('IntroScene');
                    });
                }
            });
        });
        
        // Animación de pulso constante
        this.tweens.add({
            targets: button,
            scaleX: 1.02,
            scaleY: 1.02,
            duration: 1000,
            yoyo: true,
            repeat: -1,
            ease: 'Sine.easeInOut'
        });
    }
    
    showDeviceInfo(width, height) {
        const deviceInfo = DeviceDetector.detect();
        
        // Panel de información del dispositivo
        const infoPanel = this.add.rectangle(
            width - 150,
            30,
            140,
            120,
            0x000000,
            0.7
        ).setScrollFactor(0)
         .setDepth(200)
         .setStrokeStyle(2, 0x00ff00);
        
        this.add.text(width - 150, 20, 'DISPOSITIVO', {
            fontSize: '12px',
            fontFamily: 'Arial',
            color: '#00ff00',
            stroke: '#000',
            strokeThickness: 1
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(201);
        
        this.add.text(width - 150, 45, `Tipo: ${deviceInfo.deviceType}`, {
            fontSize: '10px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(201);
        
        this.add.text(width - 150, 60, `${deviceInfo.screenWidth}x${deviceInfo.screenHeight}`, {
            fontSize: '10px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(201);
        
        this.add.text(width - 150, 75, `Touch: ${deviceInfo.touchSupport ? 'Sí' : 'No'}`, {
            fontSize: '10px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(201);
        
        this.add.text(width - 150, 90, `Móvil: ${deviceInfo.isMobile ? 'Sí' : 'No'}`, {
            fontSize: '10px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(201);
    }
}

