// Escena del Pase de Batalla
class BattlePassScene extends Phaser.Scene {
    constructor() {
        super({ key: 'BattlePassScene' });
    }
    
    create() {
        const { width, height } = this.cameras.main;
        
        // Fondo
        this.add.rectangle(0, 0, width, height, 0x1a1a2e).setOrigin(0);
        
        // Título
        this.add.text(width / 2, 50, 'PASE DE BATALLA', {
            fontSize: '36px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        // Información del pase actual
        const currentLevel = battlePassManager.getCurrentLevel();
        const currentExp = battlePassManager.getCurrentExperience();
        const expNeeded = battlePassManager.getExperienceNeeded(currentLevel);
        const hasPremium = battlePassManager.hasPremium();
        
        // Mostrar nivel actual
        this.add.text(width / 2, 100, `Nivel ${currentLevel}`, {
            fontSize: '28px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        // Barra de experiencia
        const barWidth = width * 0.8;
        const barHeight = 30;
        const barX = width / 2;
        const barY = 140;
        
        const expBarBg = this.add.rectangle(barX, barY, barWidth, barHeight, 0x333333)
            .setOrigin(0.5);
        
        const expBarFill = this.add.rectangle(
            barX - barWidth / 2 + (barWidth * (currentExp / expNeeded)) / 2,
            barY,
            barWidth * (currentExp / expNeeded),
            barHeight,
            0x4a90e2
        ).setOrigin(0, 0.5);
        
        this.add.text(barX, barY, `${currentExp} / ${expNeeded}`, {
            fontSize: '16px',
            fontFamily: 'Arial',
            color: '#ffffff'
        }).setOrigin(0.5);
        
        // Estado del pase
        const passStatus = this.add.text(
            width / 2,
            180,
            hasPremium ? 'PASE PREMIUM ACTIVO' : 'PASE GRATUITO',
            {
                fontSize: '20px',
                fontFamily: 'Arial',
                color: hasPremium ? '#ffd700' : '#ffffff'
            }
        ).setOrigin(0.5);
        
        // Botón para comprar pase premium
        if (!hasPremium) {
            const buyPremiumButton = this.createButton(
                width / 2,
                220,
                250,
                50,
                `COMPRAR PASE PREMIUM (${BATTLE_PASS_PREMIUM_PRICE} 💎)`,
                0xffd700,
                () => {
                    const result = gameManager.buyPremiumBattlePass();
                    if (result.success) {
                        passStatus.setText('PASE PREMIUM ACTIVO');
                        passStatus.setColor('#ffd700');
                        buyPremiumButton.destroy();
                        this.showMessage('¡Pase premium adquirido!');
                    } else {
                        this.showMessage(result.message);
                    }
                }
            );
        }
        
        // Lista de recompensas (scrollable)
        this.createRewardsList(width, height, currentLevel);
        
        // Botón volver
        const backButton = this.createButton(
            width / 2,
            height - 50,
            200,
            45,
            'VOLVER',
            0xff6b6b,
            () => {
                this.scene.start('LobbyScene');
            }
        );
        
        // Fade in
        this.cameras.main.fadeIn(500, 0, 0, 0);
    }
    
    createRewardsList(width, height, currentLevel) {
        const rewards = battlePassManager.getAllRewards();
        const startY = 280;
        const itemHeight = 80;
        const visibleItems = Math.floor((height - startY - 100) / itemHeight);
        
        // Mostrar algunos niveles (del actual hacia adelante)
        const startLevel = Math.max(1, currentLevel - 2);
        const endLevel = Math.min(battlePassManager.maxLevel, startLevel + visibleItems);
        
        for (let i = startLevel; i <= endLevel; i++) {
            const reward = rewards[i - 1];
            const yPos = startY + (i - startLevel) * itemHeight;
            
            this.createRewardItem(width / 2, yPos, i, reward, i <= currentLevel);
        }
    }
    
    createRewardItem(x, y, level, reward, isUnlocked) {
        const itemWidth = this.cameras.main.width * 0.9;
        const itemHeight = 70;
        
        // Fondo del item
        const bgColor = isUnlocked ? 0x2a2a3e : 0x1a1a1a;
        const itemBg = this.add.rectangle(x, y, itemWidth, itemHeight, bgColor)
            .setStrokeStyle(2, isUnlocked ? 0x4a90e2 : 0x333333);
        
        // Nivel
        this.add.text(x - itemWidth / 2 + 20, y, `Nv. ${level}`, {
            fontSize: '20px',
            fontFamily: 'Arial',
            fontWeight: 'bold',
            color: isUnlocked ? '#ffffff' : '#666666'
        }).setOrigin(0, 0.5);
        
        // Recompensa gratuita
        if (reward.free) {
            const freeReward = this.formatReward(reward.free);
            this.add.text(x - itemWidth / 2 + 100, y - 15, 'GRATIS:', {
                fontSize: '14px',
                fontFamily: 'Arial',
                color: '#4a90e2'
            }).setOrigin(0, 0.5);
            
            this.add.text(x - itemWidth / 2 + 100, y + 15, freeReward, {
                fontSize: '16px',
                fontFamily: 'Arial',
                color: '#ffffff'
            }).setOrigin(0, 0.5);
        }
        
        // Recompensa premium
        if (reward.premium) {
            const premiumReward = this.formatReward(reward.premium);
            const hasPremium = battlePassManager.hasPremium();
            
            this.add.text(x + itemWidth / 2 - 150, y - 15, 'PREMIUM:', {
                fontSize: '14px',
                fontFamily: 'Arial',
                color: hasPremium ? '#ffd700' : '#666666'
            }).setOrigin(0, 0.5);
            
            this.add.text(x + itemWidth / 2 - 150, y + 15, premiumReward, {
                fontSize: '16px',
                fontFamily: 'Arial',
                color: hasPremium ? '#ffffff' : '#666666'
            }).setOrigin(0, 0.5);
            
            // Icono de candado si no tiene premium
            if (!hasPremium) {
                this.add.text(x + itemWidth / 2 - 20, y, '🔒', {
                    fontSize: '24px'
                }).setOrigin(0.5);
            }
        }
        
        // Botón reclamar si está desbloqueado
        if (isUnlocked) {
            const claimButton = this.add.rectangle(x + itemWidth / 2 - 40, y, 80, 30, 0x4a90e2)
                .setInteractive({ useHandCursor: true })
                .setStrokeStyle(1, 0xffffff);
            
            this.add.text(x + itemWidth / 2 - 40, y, 'RECLAMAR', {
                fontSize: '12px',
                fontFamily: 'Arial',
                fontWeight: 'bold',
                color: '#ffffff'
            }).setOrigin(0.5);
            
            claimButton.on('pointerdown', () => {
                // Reclamar recompensa gratuita
                if (reward.free) {
                    const result = battlePassManager.claimReward(level, false);
                    this.showMessage(result.message);
                }
            });
        }
    }
    
    formatReward(reward) {
        if (reward.type === 'money') {
            return `💰 ${reward.amount}`;
        } else if (reward.type === 'diamonds') {
            return `💎 ${reward.amount}`;
        } else if (reward.item) {
            return reward.item.name;
        }
        return 'Recompensa';
    }
    
    createButton(x, y, width, height, text, color, callback) {
        const button = this.add.rectangle(x, y, width, height, color)
            .setInteractive({ useHandCursor: true })
            .setStrokeStyle(2, 0xffffff);
        
        const buttonText = this.add.text(x, y, text, {
            fontSize: '18px',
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
    
    showMessage(text) {
        const { width, height } = this.cameras.main;
        const messageBg = this.add.rectangle(width / 2, height / 2, 300, 100, 0x000000, 0.8)
            .setScrollFactor(0);
        
        const messageText = this.add.text(width / 2, height / 2, text, {
            fontSize: '18px',
            fontFamily: 'Arial',
            color: '#ffffff',
            align: 'center',
            wordWrap: { width: 280 }
        }).setOrigin(0.5).setScrollFactor(0);
        
        this.time.delayedCall(2000, () => {
            messageBg.destroy();
            messageText.destroy();
        });
    }
}

