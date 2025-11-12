// Sistema de Armas
class WeaponSystem {
    constructor(scene, player) {
        this.scene = scene;
        this.player = player;
        this.currentWeapon = null;
        this.weapons = [];
        this.attackCooldown = 0;
        this.attackRate = 500; // ms entre ataques
    }
    
    // Inicializar con bate de béisbol
    init() {
        const defaultWeapon = {
            id: 'baseball_bat',
            name: 'Bate de Béisbol',
            type: 'melee',
            damage: 20,
            range: 60,
            cooldown: 500,
            icon: '⚾'
        };
        
        this.addWeapon(defaultWeapon);
        this.equipWeapon(defaultWeapon.id);
    }
    
    addWeapon(weapon) {
        this.weapons.push(weapon);
    }
    
    equipWeapon(weaponId) {
        const weapon = this.weapons.find(w => w.id === weaponId);
        if (weapon) {
            this.currentWeapon = weapon;
            this.attackRate = weapon.cooldown || 500;
        }
    }
    
    canAttack() {
        return this.attackCooldown <= 0 && this.currentWeapon !== null;
    }
    
    attack(targetX, targetY) {
        if (!this.canAttack()) return false;
        
        this.attackCooldown = this.attackRate;
        
        const playerX = this.player.x;
        const playerY = this.player.y;
        
        // Calcular dirección del ataque
        const angle = Math.atan2(targetY - playerY, targetX - playerX);
        
        // Crear área de ataque visual
        if (this.currentWeapon.type === 'melee') {
            this.createMeleeAttack(playerX, playerY, angle);
        } else {
            this.createRangedAttack(playerX, playerY, angle);
        }
        
        return true;
    }
    
    createMeleeAttack(x, y, angle) {
        const range = this.currentWeapon.range;
        const attackX = x + Math.cos(angle) * range;
        const attackY = y + Math.sin(angle) * range;
        
        // Área de ataque visual
        const attackArea = this.scene.add.circle(attackX, attackY, 30, 0xff6b6b, 0.5)
            .setDepth(999);
        
        // Animación
        this.scene.tweens.add({
            targets: attackArea,
            alpha: 0,
            scale: 1.5,
            duration: 200,
            onComplete: () => attackArea.destroy()
        });
        
        // Retornar área de daño
        return {
            x: attackX,
            y: attackY,
            radius: 30,
            damage: this.currentWeapon.damage
        };
    }
    
    createRangedAttack(x, y, angle) {
        const bullet = this.scene.add.circle(x, y, 5, 0xffff00)
            .setDepth(999);
        
        const speed = 400;
        const distance = this.currentWeapon.range || 300;
        
        this.scene.physics.add.existing(bullet);
        bullet.body.setVelocity(
            Math.cos(angle) * speed,
            Math.sin(angle) * speed
        );
        
        // Destruir después de distancia
        this.scene.time.delayedCall(distance / speed * 1000, () => {
            if (bullet && bullet.active) {
                bullet.destroy();
            }
        });
        
        return {
            sprite: bullet,
            damage: this.currentWeapon.damage
        };
    }
    
    update(time, delta) {
        if (this.attackCooldown > 0) {
            this.attackCooldown -= delta;
        }
    }
    
    getCurrentWeapon() {
        return this.currentWeapon;
    }
    
    getAllWeapons() {
        return this.weapons;
    }
}

