// Componente de Joystick Virtual
class VirtualJoystick {
    constructor(scene, x, y, radius = 80) {
        this.scene = scene;
        this.radius = radius;
        this.baseRadius = radius;
        this.stickRadius = radius * 0.4;
        
        // Base del joystick (fija)
        this.base = scene.add.circle(x, y, this.baseRadius, 0x333333, 0.5)
            .setInteractive({ draggable: true })
            .setScrollFactor(0)
            .setDepth(1000);
        
        // Stick del joystick (móvil)
        this.stick = scene.add.circle(x, y, this.stickRadius, 0x4a90e2, 0.8)
            .setScrollFactor(0)
            .setDepth(1001);
        
        // Valores de dirección
        this.angle = 0;
        this.force = 0;
        this.isActive = false;
        
        // Eventos táctiles
        this.setupInput();
    }
    
    setupInput() {
        // Eventos de arrastre
        this.scene.input.on('pointerdown', (pointer) => {
            // Convertir coordenadas del mundo a coordenadas de la cámara
            const cam = this.scene.cameras.main;
            const worldX = pointer.x;
            const worldY = pointer.y;
            
            const distance = Phaser.Math.Distance.Between(
                worldX, worldY,
                this.base.x, this.base.y
            );
            
            if (distance <= this.baseRadius * 1.5) {
                this.isActive = true;
                this.updateStick(worldX, worldY);
            }
        });
        
        this.scene.input.on('pointermove', (pointer) => {
            if (this.isActive && pointer.isDown) {
                this.updateStick(pointer.x, pointer.y);
            }
        });
        
        this.scene.input.on('pointerup', () => {
            this.reset();
        });
    }
    
    updateStick(x, y) {
        const dx = x - this.base.x;
        const dy = y - this.base.y;
        const distance = Math.sqrt(dx * dx + dy * dy);
        
        // Limitar distancia máxima
        const maxDistance = this.baseRadius - this.stickRadius;
        const limitedDistance = Math.min(distance, maxDistance);
        
        // Calcular ángulo
        this.angle = Math.atan2(dy, dx);
        this.force = limitedDistance / maxDistance;
        
        // Actualizar posición del stick
        this.stick.x = this.base.x + Math.cos(this.angle) * limitedDistance;
        this.stick.y = this.base.y + Math.sin(this.angle) * limitedDistance;
    }
    
    reset() {
        this.isActive = false;
        this.force = 0;
        this.angle = 0;
        
        // Animación de regreso
        this.scene.tweens.add({
            targets: this.stick,
            x: this.base.x,
            y: this.base.y,
            duration: 200,
            ease: 'Power2'
        });
    }
    
    getVelocity() {
        if (!this.isActive || this.force === 0) {
            return { x: 0, y: 0 };
        }
        
        const speed = 200 * this.force; // Velocidad máxima
        return {
            x: Math.cos(this.angle) * speed,
            y: Math.sin(this.angle) * speed
        };
    }
    
    getDirection() {
        return {
            angle: this.angle,
            force: this.force,
            isActive: this.isActive
        };
    }
    
    destroy() {
        this.base.destroy();
        this.stick.destroy();
    }
}

