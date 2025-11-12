// Escena del juego (acción en tiempo real)
class GameScene extends Phaser.Scene {
    constructor() {
        super({ key: 'GameScene' });
    }
    
    create() {
        const { width, height } = this.cameras.main;
        
        // Configurar mundo del juego (más grande que la pantalla)
        this.physics.world.setBounds(0, 0, width * 2, height * 2);
        this.cameras.main.setBounds(0, 0, width * 2, height * 2);
        
        // Crear fondo del escenario
        this.createBackground(width, height);
        
        // Crear jugador (Don Matón)
        this.createPlayer(width / 2, height / 2);
        
        // Crear enemigos
        this.enemies = this.add.group();
        this.createEnemies(5);
        
        // Crear items recogibles
        this.items = this.add.group();
        this.createItems(10);
        
        // UI - Barra de vida en la parte superior
        this.createHealthBar(width);
        
        // UI - Joystick en el lado izquierdo
        this.joystick = new VirtualJoystick(this, width * 0.15, height * 0.8, 80);
        
        // UI - Botón de disparo en el lado derecho
        this.createShootButton(width, height);
        
        // UI - Mochila en la parte inferior/centro
        this.createBackpackUI(width, height);
        
        // Sistema de armas
        this.weaponSystem = new WeaponSystem(this, this.player);
        this.weaponSystem.init();
        
        // Variables de juego
        this.playerHealth = 100;
        this.playerMaxHealth = 100;
        this.gameOver = false;
        this.score = 0;
        
        // Seguir al jugador con la cámara
        this.cameras.main.startFollow(this.player);
        
        // Colisiones
        this.setupCollisions();
        
        // Fade in
        this.cameras.main.fadeIn(500, 0, 0, 0);
    }
    
    createBackground(width, height) {
        // Fondo con patrón
        const bg = this.add.rectangle(0, 0, width * 2, height * 2, 0x2d2d44).setOrigin(0);
        
        // Agregar algunos elementos decorativos
        for (let i = 0; i < 20; i++) {
            const x = Phaser.Math.Between(0, width * 2);
            const y = Phaser.Math.Between(0, height * 2);
            this.add.rectangle(x, y, 30, 30, 0x1a1a2e).setOrigin(0.5);
        }
    }
    
    createPlayer(x, y) {
        // Cuerpo del jugador
        this.player = this.add.circle(x, y, 25, 0x4a90e2);
        this.physics.add.existing(this.player);
        this.player.body.setCollideWorldBounds(true);
        this.player.body.setMaxVelocity(200, 200);
        
        // Indicador visual
        this.add.text(x, y - 35, 'DON MATÓN', {
            fontSize: '16px',
            fontFamily: 'Arial',
            color: '#ffffff',
            stroke: '#000',
            strokeThickness: 2
        }).setOrigin(0.5).setScrollFactor(0);
        
        // Indicador de arma actual
        this.weaponIndicator = this.add.text(x, y - 50, '⚾', {
            fontSize: '20px'
        }).setOrigin(0.5).setScrollFactor(0);
    }
    
    createEnemies(count) {
        const { width, height } = this.cameras.main;
        
        for (let i = 0; i < count; i++) {
            const x = Phaser.Math.Between(100, width * 2 - 100);
            const y = Phaser.Math.Between(100, height * 2 - 100);
            
            const enemy = this.add.circle(x, y, 20, 0xff6b6b);
            this.physics.add.existing(enemy);
            enemy.body.setCollideWorldBounds(true);
            
            // Datos del enemigo
            enemy.health = 50;
            enemy.maxHealth = 50;
            enemy.speed = Phaser.Math.Between(50, 100);
            enemy.attackCooldown = 0;
            enemy.attackRate = 2000;
            
            // Indicador
            this.add.text(x, y - 30, 'ENEMIGO', {
                fontSize: '12px',
                fontFamily: 'Arial',
                color: '#ffffff',
                stroke: '#000',
                strokeThickness: 1
            }).setOrigin(0.5);
            
            this.enemies.add(enemy);
        }
    }
    
    createItems(count) {
        const { width, height } = this.cameras.main;
        
        const itemTypes = [
            { type: 'weapon', icon: '🔫', color: 0xffd700 },
            { type: 'health', icon: '❤️', color: 0xff6b6b },
            { type: 'ammo', icon: '📦', color: 0x4a90e2 }
        ];
        
        for (let i = 0; i < count; i++) {
            const x = Phaser.Math.Between(100, width * 2 - 100);
            const y = Phaser.Math.Between(100, height * 2 - 100);
            const itemType = itemTypes[Phaser.Math.Between(0, itemTypes.length - 1)];
            
            const item = this.add.circle(x, y, 15, itemType.color, 0.8);
            this.physics.add.existing(item);
            
            item.itemType = itemType.type;
            item.itemIcon = itemType.icon;
            
            // Icono
            this.add.text(x, y, itemType.icon, {
                fontSize: '16px'
            }).setOrigin(0.5);
            
            this.items.add(item);
        }
    }
    
    createHealthBar(width) {
        const barWidth = width * 0.4;
        const barHeight = 20;
        const barX = width / 2;
        const barY = 30;
        
        // Fondo
        this.healthBarBg = this.add.rectangle(barX, barY, barWidth, barHeight, 0x333333, 0.8)
            .setOrigin(0.5)
            .setScrollFactor(0)
            .setDepth(1000);
        
        // Barra de vida
        this.healthBarFill = this.add.rectangle(
            barX - barWidth / 2,
            barY,
            barWidth,
            barHeight,
            0x4a90e2,
            0.9
        ).setOrigin(0, 0.5)
         .setScrollFactor(0)
         .setDepth(1001);
        
        // Texto
        this.healthText = this.add.text(barX, barY, '100 / 100', {
            fontSize: '14px',
            fontFamily: 'Arial',
            color: '#ffffff',
            stroke: '#000',
            strokeThickness: 2
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(1002);
    }
    
    createShootButton(width, height) {
        const buttonSize = 70;
        const buttonX = width * 0.85;
        const buttonY = height * 0.8;
        
        // Botón de disparo
        this.shootButton = this.add.circle(buttonX, buttonY, buttonSize, 0xff6b6b, 0.8)
            .setInteractive({ useHandCursor: true })
            .setScrollFactor(0)
            .setDepth(1000)
            .setStrokeStyle(3, 0xffffff);
        
        this.add.text(buttonX, buttonY, '⚔️', {
            fontSize: '32px'
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(1001);
        
        // Eventos
        this.shootButton.on('pointerdown', () => {
            this.performAttack();
        });
        
        // Efecto visual al presionar
        this.shootButton.on('pointerover', () => {
            this.shootButton.setScale(1.1);
        });
        
        this.shootButton.on('pointerout', () => {
            this.shootButton.setScale(1);
        });
    }
    
    createBackpackUI(width, height) {
        const backpackY = height * 0.9;
        const backpackWidth = width * 0.6;
        const backpackHeight = 60;
        
        // Fondo de la mochila
        this.backpackBg = this.add.rectangle(
            width / 2,
            backpackY,
            backpackWidth,
            backpackHeight,
            0x1a1a2e,
            0.8
        ).setScrollFactor(0)
         .setDepth(1000)
         .setStrokeStyle(2, 0x4a90e2);
        
        // Título
        this.add.text(width / 2, backpackY - 25, 'MOCHILA', {
            fontSize: '14px',
            fontFamily: 'Arial',
            color: '#ffffff',
            stroke: '#000',
            strokeThickness: 1
        }).setOrigin(0.5)
          .setScrollFactor(0)
          .setDepth(1001);
        
        // Slots de armas
        this.weaponSlots = [];
        this.weaponIcons = [];
        const slotCount = 5;
        const slotSpacing = backpackWidth / (slotCount + 1);
        
        for (let i = 0; i < slotCount; i++) {
            const slotX = width / 2 - backpackWidth / 2 + slotSpacing * (i + 1);
            const slot = this.add.rectangle(
                slotX,
                backpackY,
                40,
                40,
                0x333333,
                0.9
            ).setScrollFactor(0)
             .setDepth(1001)
             .setStrokeStyle(2, 0x666666)
             .setInteractive({ useHandCursor: true });
            
            // Icono del slot (inicialmente vacío excepto el primero)
            const icon = this.add.text(slotX, backpackY, '', {
                fontSize: '24px'
            }).setOrigin(0.5)
              .setScrollFactor(0)
              .setDepth(1002);
            
            this.weaponIcons.push(icon);
            
            // Si es el primer slot, mostrar el bate
            if (i === 0) {
                icon.setText('⚾');
                slot.setStrokeStyle(2, 0x4a90e2); // Resaltar arma actual
            }
            
            slot.on('pointerdown', () => {
                this.selectWeaponSlot(i);
            });
            
            this.weaponSlots.push(slot);
        }
    }
    
    selectWeaponSlot(slotIndex) {
        const weapons = this.weaponSystem.getAllWeapons();
        
        // Solo cambiar si hay un arma en ese slot
        if (slotIndex < weapons.length && weapons[slotIndex]) {
            // Cambiar arma seleccionada
            this.weaponSlots.forEach((slot, index) => {
                if (index === slotIndex) {
                    slot.setStrokeStyle(2, 0x4a90e2);
                } else {
                    slot.setStrokeStyle(2, 0x666666);
                }
            });
            
            // Actualizar indicador de arma
            const weapon = weapons[slotIndex];
            this.weaponSystem.equipWeapon(weapon.id);
            this.weaponIndicator.setText(weapon.icon || '⚾');
        }
    }
    
    performAttack() {
        if (this.gameOver) return;
        
        // Obtener dirección del ataque (hacia donde apunta el jugador o hacia el enemigo más cercano)
        let targetX = this.player.x + 50;
        let targetY = this.player.y;
        
        // Buscar enemigo más cercano
        let closestEnemy = null;
        let closestDistance = Infinity;
        
        this.enemies.children.entries.forEach(enemy => {
            if (enemy.active) {
                const distance = Phaser.Math.Distance.Between(
                    this.player.x, this.player.y,
                    enemy.x, enemy.y
                );
                
                if (distance < closestDistance) {
                    closestDistance = distance;
                    closestEnemy = enemy;
                }
            }
        });
        
        if (closestEnemy && closestDistance < 150) {
            targetX = closestEnemy.x;
            targetY = closestEnemy.y;
        }
        
        // Realizar ataque
        const attackArea = this.weaponSystem.attack(targetX, targetY);
        
        if (attackArea) {
            // Verificar daño a enemigos
            this.enemies.children.entries.forEach(enemy => {
                if (enemy.active) {
                    const distance = Phaser.Math.Distance.Between(
                        attackArea.x, attackArea.y,
                        enemy.x, enemy.y
                    );
                    
                    if (distance < attackArea.radius) {
                        enemy.health -= attackArea.damage;
                        
                        // Efecto visual
                        this.tweens.add({
                            targets: enemy,
                            tint: 0xff0000,
                            duration: 100,
                            yoyo: true
                        });
                        
                        if (enemy.health <= 0) {
                            this.destroyEnemy(enemy);
                            this.score += 10;
                        }
                    }
                }
            });
        }
        
        // Efecto visual del botón
        this.tweens.add({
            targets: this.shootButton,
            scale: 0.9,
            duration: 100,
            yoyo: true
        });
    }
    
    destroyEnemy(enemy) {
        // Efecto de muerte
        this.tweens.add({
            targets: enemy,
            alpha: 0,
            scale: 0,
            duration: 300,
            onComplete: () => {
                enemy.destroy();
                
                // Posible drop de item
                if (Phaser.Math.Between(0, 100) < 30) {
                    this.createItemAt(enemy.x, enemy.y);
                }
            }
        });
    }
    
    createItemAt(x, y) {
        const itemTypes = [
            { type: 'weapon', icon: '🔫', color: 0xffd700 },
            { type: 'health', icon: '❤️', color: 0xff6b6b }
        ];
        
        const itemType = itemTypes[Phaser.Math.Between(0, itemTypes.length - 1)];
        const item = this.add.circle(x, y, 15, itemType.color, 0.8);
        this.physics.add.existing(item);
        
        item.itemType = itemType.type;
        item.itemIcon = itemType.icon;
        
        this.add.text(x, y, itemType.icon, {
            fontSize: '16px'
        }).setOrigin(0.5);
        
        this.items.add(item);
    }
    
    setupCollisions() {
        // Colisión jugador-items
        this.physics.add.overlap(this.player, this.items, (player, item) => {
            this.collectItem(item);
        });
        
        // Colisión jugador-enemigos (daño)
        this.physics.add.overlap(this.player, this.enemies, (player, enemy) => {
            if (enemy.attackCooldown <= 0) {
                this.takeDamage(10);
                enemy.attackCooldown = enemy.attackRate;
            }
        });
    }
    
    collectItem(item) {
        if (item.itemType === 'weapon') {
            // Agregar arma a la mochila
            const newWeapon = {
                id: `weapon_${Date.now()}`,
                name: 'Arma Recogida',
                type: 'ranged',
                damage: 15,
                range: 200,
                cooldown: 400,
                icon: '🔫'
            };
            
            this.weaponSystem.addWeapon(newWeapon);
            
            // Buscar slot vacío
            const weapons = this.weaponSystem.getAllWeapons();
            for (let i = 0; i < this.weaponSlots.length; i++) {
                if (i < weapons.length && weapons[i]) {
                    // Actualizar icono si ya existe
                    this.weaponIcons[i].setText(weapons[i].icon || '');
                } else if (i === weapons.length - 1) {
                    // Agregar a nuevo slot
                    this.weaponIcons[i].setText(newWeapon.icon);
                    break;
                }
            }
        } else if (item.itemType === 'health') {
            this.heal(20);
        }
        
        item.destroy();
    }
    
    takeDamage(amount) {
        this.playerHealth = Math.max(0, this.playerHealth - amount);
        this.updateHealthBar();
        
        // Efecto visual
        this.tweens.add({
            targets: this.player,
            tint: 0xff0000,
            duration: 200,
            yoyo: true
        });
        
        if (this.playerHealth <= 0) {
            this.endGame(false);
        }
    }
    
    heal(amount) {
        this.playerHealth = Math.min(this.playerMaxHealth, this.playerHealth + amount);
        this.updateHealthBar();
    }
    
    updateHealthBar() {
        const barWidth = this.cameras.main.width * 0.4;
        const healthPercent = this.playerHealth / this.playerMaxHealth;
        
        this.healthBarFill.width = barWidth * healthPercent;
        this.healthText.setText(`${Math.ceil(this.playerHealth)} / ${this.playerMaxHealth}`);
    }
    
    update(time, delta) {
        if (this.gameOver) return;
        
        // Movimiento del jugador con joystick
        const velocity = this.joystick.getVelocity();
        this.player.body.setVelocity(velocity.x, velocity.y);
        
        // Actualizar sistema de armas
        this.weaponSystem.update(time, delta);
        
        // Actualizar enemigos (IA básica)
        this.enemies.children.entries.forEach(enemy => {
            if (enemy.active) {
                // Moverse hacia el jugador
                const angle = Phaser.Math.Angle.Between(
                    enemy.x, enemy.y,
                    this.player.x, this.player.y
                );
                
                enemy.body.setVelocity(
                    Math.cos(angle) * enemy.speed,
                    Math.sin(angle) * enemy.speed
                );
                
                // Actualizar cooldown de ataque
                if (enemy.attackCooldown > 0) {
                    enemy.attackCooldown -= delta;
                }
            }
        });
        
        // Actualizar indicador de arma (seguir al jugador)
        this.weaponIndicator.x = this.cameras.main.scrollX + this.cameras.main.width / 2;
        this.weaponIndicator.y = this.cameras.main.scrollY + this.cameras.main.height / 2 - 50;
    }
    
    endGame(victory) {
        this.gameOver = true;
        this.player.body.setVelocity(0, 0);
        
        const { width, height } = this.cameras.main;
        
        // Panel de fin de juego
        const panel = this.add.rectangle(
            this.cameras.main.scrollX + width / 2,
            this.cameras.main.scrollY + height / 2,
            width * 0.8,
            height * 0.6,
            0x000000,
            0.9
        ).setScrollFactor(0)
         .setDepth(2000);
        
        const message = victory ? '¡VICTORIA!' : 'GAME OVER';
        const color = victory ? '#4a90e2' : '#ff6b6b';
        
        this.add.text(
            this.cameras.main.scrollX + width / 2,
            this.cameras.main.scrollY + height / 2 - 50,
            message,
            {
                fontSize: '48px',
                fontFamily: 'Arial',
                fontWeight: 'bold',
                color: color
            }
        ).setOrigin(0.5)
         .setScrollFactor(0)
         .setDepth(2001);
        
        this.add.text(
            this.cameras.main.scrollX + width / 2,
            this.cameras.main.scrollY + height / 2 + 50,
            `Puntuación: ${this.score}`,
            {
                fontSize: '24px',
                fontFamily: 'Arial',
                color: '#ffffff'
            }
        ).setOrigin(0.5)
         .setScrollFactor(0)
         .setDepth(2001);
        
        // Botón volver
        const backButton = this.add.rectangle(
            this.cameras.main.scrollX + width / 2,
            this.cameras.main.scrollY + height / 2 + 150,
            200,
            50,
            0x667eea
        ).setScrollFactor(0)
         .setDepth(2001)
         .setInteractive({ useHandCursor: true });
        
        this.add.text(
            this.cameras.main.scrollX + width / 2,
            this.cameras.main.scrollY + height / 2 + 150,
            'VOLVER',
            {
                fontSize: '20px',
                fontFamily: 'Arial',
                fontWeight: 'bold',
                color: '#ffffff'
            }
        ).setOrigin(0.5)
         .setScrollFactor(0)
         .setDepth(2002);
        
        backButton.on('pointerdown', () => {
            // Recompensas
            if (victory) {
                const expGained = Math.floor(this.score / 2);
                const moneyGained = this.score;
                
                battlePassManager.addExperience(expGained);
                economyManager.addMoney(moneyGained);
            }
            
            this.scene.start('LobbyScene');
        });
    }
}
