// Escena del Lobby/Menú principal
class LobbyScene extends Phaser.Scene {
    constructor() {
        super({ key: 'LobbyScene' });
    }
    
    create() {
        const { width, height } = this.cameras.main;
        
        // Fondo
        this.add.rectangle(0, 0, width, height, 0x1a1a2e).setOrigin(0);
        
        // Título
        this.add.text(width / 2, 50, 'LOBBY - DON MATÓN', {
            fontSize: '36px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        // Mostrar recursos (dinero y diamantes)
        this.createResourceDisplay(width, height);
        
        // Personaje Don Matón (representación visual)
        const characterX = width / 2;
        const characterY = height * 0.4;
        
        // Círculo representando al personaje
        const character = this.add.circle(characterX, characterY, 60, 0x4a90e2);
        this.add.text(characterX, characterY, 'DM', {
            fontSize: '32px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        this.add.text(characterX, characterY + 80, 'DON MATÓN', {
            fontSize: '24px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        // Botones del menú
        const buttonY = height * 0.7;
        const buttonSpacing = 80;
        
        // Botón Personalización
        const customizeButton = this.createButton(
            width / 2,
            buttonY,
            250,
            50,
            'PERSONALIZAR',
            0x667eea,
            () => {
                this.showCustomizationMenu();
            }
        );
        
        // Botón Pase de Batalla
        const battlePassButton = this.createButton(
            width / 2,
            buttonY + buttonSpacing,
            250,
            50,
            'PASE DE BATALLA',
            0x764ba2,
            () => {
                this.scene.start('BattlePassScene');
            }
        );
        
        // Botón Jugar
        const playButton = this.createButton(
            width / 2,
            buttonY + buttonSpacing * 2,
            250,
            50,
            'JUGAR',
            0xff6b6b,
            () => {
                this.scene.start('GameScene');
            }
        );
        
        // Fade in
        this.cameras.main.fadeIn(500, 0, 0, 0);
    }
    
    createResourceDisplay(width, height) {
        const playerData = gameManager.getPlayerData();
        
        // Dinero
        const moneyBg = this.add.rectangle(20, 20, 150, 40, 0x2d5016, 0.8)
            .setOrigin(0)
            .setScrollFactor(0);
        
        const moneyIcon = this.add.text(30, 40, '💰', {
            fontSize: '24px'
        }).setOrigin(0).setScrollFactor(0);
        
        const moneyText = this.add.text(60, 40, playerData.money.toString(), {
            fontSize: '20px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0).setScrollFactor(0);
        
        // Diamantes
        const diamondsBg = this.add.rectangle(180, 20, 150, 40, 0x1e3a5f, 0.8)
            .setOrigin(0)
            .setScrollFactor(0);
        
        const diamondsIcon = this.add.text(190, 40, '💎', {
            fontSize: '24px'
        }).setOrigin(0).setScrollFactor(0);
        
        const diamondsText = this.add.text(220, 40, playerData.diamonds.toString(), {
            fontSize: '20px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0).setScrollFactor(0);
        
        // Cristalcoin
        const cristalcoinBg = this.add.rectangle(340, 20, 150, 40, 0x4a148c, 0.8)
            .setOrigin(0)
            .setScrollFactor(0);
        
        const cristalcoinIcon = this.add.text(350, 40, '💠', {
            fontSize: '24px'
        }).setOrigin(0).setScrollFactor(0);
        
        const cristalcoinText = this.add.text(380, 40, (playerData.cristalcoin || 0).toString(), {
            fontSize: '20px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0).setScrollFactor(0);
        
        // Guardar referencias para actualizar
        this.moneyText = moneyText;
        this.diamondsText = diamondsText;
        this.cristalcoinText = cristalcoinText;
    }
    
    createButton(x, y, width, height, text, color, callback) {
        const button = this.add.rectangle(x, y, width, height, color)
            .setInteractive({ useHandCursor: true })
            .setStrokeStyle(2, 0xffffff);
        
        const buttonText = this.add.text(x, y, text, {
            fontSize: '20px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        button.on('pointerdown', callback);
        
        button.on('pointerover', () => {
            button.setScale(1.05);
        });
        
        button.on('pointerout', () => {
            button.setScale(1);
        });
        
        return button;
    }
    
    showCustomizationMenu() {
        const { width, height } = this.cameras.main;
        
        // Panel de personalización
        const panel = this.add.rectangle(width / 2, height / 2, width * 0.9, height * 0.8, 0x2a2a3e, 0.95)
            .setScrollFactor(0);
        
        const panelTitle = this.add.text(width / 2, height * 0.15, 'PERSONALIZACIÓN', {
            fontSize: '32px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff'
        }).setOrigin(0.5).setScrollFactor(0);
        
        // Categorías
        const categories = ['Ropa', 'Armas', 'Mochilas', 'Accesorios'];
        const categoryY = height * 0.25;
        const categorySpacing = 60;
        
        categories.forEach((category, index) => {
            const categoryButton = this.createButton(
                width / 2,
                categoryY + (index * categorySpacing),
                200,
                45,
                category,
                0x4a90e2,
                () => {
                    this.showCategoryItems(category.toLowerCase());
                }
            ).setScrollFactor(0);
        });
        
        // Botón cerrar
        const closeButton = this.createButton(
            width / 2,
            height * 0.85,
            150,
            40,
            'CERRAR',
            0xff6b6b,
            () => {
                panel.destroy();
                panelTitle.destroy();
                this.children.list.forEach(child => {
                    if (child.scrollFactorX === 0 && child !== this.moneyText && child !== this.diamondsText) {
                        child.destroy();
                    }
                });
            }
        ).setScrollFactor(0);
    }
    
    showCategoryItems(category) {
        // Obtener items del inventario
        const items = inventoryManager.getItemsByType(category);
        const equipped = inventoryManager.getEquipped();
        
        // Mostrar items disponibles
        console.log(`Mostrando items de ${category}:`, items);
        // Aquí se podría crear una UI más elaborada para mostrar y equipar items
    }
    
    update() {
        // Actualizar recursos
        const playerData = gameManager.getPlayerData();
        if (this.moneyText) {
            this.moneyText.setText(playerData.money.toString());
        }
        if (this.diamondsText) {
            this.diamondsText.setText(playerData.diamonds.toString());
        }
        if (this.cristalcoinText) {
            this.cristalcoinText.setText((playerData.cristalcoin || 0).toString());
        }
    }
}

