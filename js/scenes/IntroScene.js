// Escena de introducción/historia
class IntroScene extends Phaser.Scene {
    constructor() {
        super({ key: 'IntroScene' });
    }
    
    create() {
        const { width, height } = this.cameras.main;
        
        // Fondo
        this.add.rectangle(0, 0, width, height, 0x0a0a0a).setOrigin(0);
        
        // Título
        const title = this.add.text(width / 2, height * 0.2, 'DON MATÓN', {
            fontSize: '48px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ff6b6b',
            stroke: '#000',
            strokeThickness: 4
        }).setOrigin(0.5);
        
        // Texto de historia
        const storyText = [
            'En un mundo devastado por la guerra,',
            'un guerrero legendario emerge...',
            '',
            'DON MATÓN, el luchador más temido',
            'de todos los tiempos.',
            '',
            'Equípate, prepárate y lucha por',
            'la gloria y la supervivencia.'
        ];
        
        let yPos = height * 0.4;
        storyText.forEach((line, index) => {
            this.add.text(width / 2, yPos, line, {
                fontSize: '24px',
                fontFamily: 'Arial',
                color: '#ffffff',
                align: 'center'
            }).setOrigin(0.5).setAlpha(0);
            
            this.tweens.add({
                targets: this.children.getByName(line),
                alpha: 1,
                duration: 1000,
                delay: index * 500,
                ease: 'Power2'
            });
            
            yPos += 40;
        });
        
        // Botón para continuar
        const continueButton = this.add.rectangle(width / 2, height * 0.85, 300, 60, 0x667eea)
            .setInteractive({ useHandCursor: true })
            .setAlpha(0);
        
        const continueText = this.add.text(width / 2, height * 0.85, 'CONTINUAR', {
            fontSize: '28px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff'
        }).setOrigin(0.5).setAlpha(0);
        
        // Mostrar botón después de la animación
        this.time.delayedCall(storyText.length * 500 + 1000, () => {
            this.tweens.add({
                targets: [continueButton, continueText],
                alpha: 1,
                duration: 500
            });
        });
        
        // Evento de click
        continueButton.on('pointerdown', () => {
            this.cameras.main.fadeOut(500, 0, 0, 0);
            this.cameras.main.once('camerafadeoutcomplete', () => {
                this.scene.start('LobbyScene');
            });
        });
        
        // Efecto de fade in
        this.cameras.main.fadeIn(500, 0, 0, 0);
    }
}

