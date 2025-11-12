// Gestor del Pase de Batalla
class BattlePassManager {
    constructor() {
        this.gameManager = gameManager;
        this.maxLevel = 50; // Niveles máximos del pase
        
        // Recompensas del pase (gratuito y premium)
        this.rewards = this.generateBattlePassRewards();
    }
    
    // Generar recompensas del pase de batalla
    generateBattlePassRewards() {
        const rewards = [];
        
        for (let level = 1; level <= this.maxLevel; level++) {
            const reward = {
                level: level,
                free: null, // Recompensa gratuita
                premium: null // Recompensa premium (solo para quienes pagaron)
            };
            
            // Recompensas gratuitas (cada 5 niveles)
            if (level % 5 === 0) {
                reward.free = {
                    type: this.getRandomRewardType(),
                    amount: this.getRandomAmount(level),
                    item: null
                };
            }
            
            // Recompensas premium (cada nivel)
            reward.premium = {
                type: this.getRandomRewardType(),
                amount: this.getRandomAmount(level),
                item: this.getRandomItem(level)
            };
            
            rewards.push(reward);
        }
        
        return rewards;
    }
    
    // Obtener tipo de recompensa aleatorio
    getRandomRewardType() {
        const types = ['money', 'diamonds', 'clothes', 'weapon', 'backpack', 'accessory'];
        return types[Math.floor(Math.random() * types.length)];
    }
    
    // Obtener cantidad aleatoria basada en el nivel
    getRandomAmount(level) {
        if (level <= 10) return Math.floor(Math.random() * 100) + 50;
        if (level <= 25) return Math.floor(Math.random() * 200) + 100;
        return Math.floor(Math.random() * 500) + 200;
    }
    
    // Obtener item aleatorio basado en el nivel
    getRandomItem(level) {
        const itemTypes = ['clothes', 'weapon', 'backpack', 'accessory'];
        const type = itemTypes[Math.floor(Math.random() * itemTypes.length)];
        
        return {
            id: `${type}_${level}_${Date.now()}`,
            type: type,
            name: this.getItemName(type, level),
            rarity: this.getRarity(level)
        };
    }
    
    // Obtener nombre del item
    getItemName(type, level) {
        const names = {
            clothes: ['Camiseta Élite', 'Chaleco Táctico', 'Uniforme de Combate', 'Traje de Asalto'],
            weapon: ['Pistola Táctica', 'Rifle de Asalto', 'Subfusil', 'Francotirador'],
            backpack: ['Mochila Táctica', 'Mochila Militar', 'Mochila de Combate'],
            accessory: ['Gafas Tácticas', 'Gorra Militar', 'Guantes de Combate', 'Chal de Combate']
        };
        
        const typeNames = names[type] || ['Item'];
        return typeNames[Math.floor(Math.random() * typeNames.length)] + ` Nv.${level}`;
    }
    
    // Obtener rareza basada en el nivel
    getRarity(level) {
        if (level <= 10) return 'común';
        if (level <= 25) return 'raro';
        if (level <= 40) return 'épico';
        return 'legendario';
    }
    
    // Obtener nivel actual del pase
    getCurrentLevel() {
        return this.gameManager.playerData.battlePass.level;
    }
    
    // Obtener experiencia actual
    getCurrentExperience() {
        return this.gameManager.playerData.battlePass.experience;
    }
    
    // Verificar si tiene pase premium
    hasPremium() {
        return this.gameManager.playerData.battlePass.premium;
    }
    
    // Agregar experiencia al pase
    addExperience(amount) {
        const currentLevel = this.getCurrentLevel();
        const currentExp = this.getCurrentExperience();
        const expNeeded = this.getExperienceNeeded(currentLevel);
        
        let newExp = currentExp + amount;
        let newLevel = currentLevel;
        
        // Subir de nivel si es necesario
        while (newExp >= expNeeded && newLevel < this.maxLevel) {
            newExp -= expNeeded;
            newLevel++;
        }
        
        this.gameManager.playerData.battlePass.level = newLevel;
        this.gameManager.playerData.battlePass.experience = newExp;
        this.gameManager.savePlayerData();
        
        return {
            levelUp: newLevel > currentLevel,
            newLevel: newLevel,
            newExp: newExp
        };
    }
    
    // Obtener experiencia necesaria para el siguiente nivel
    getExperienceNeeded(level) {
        return 100 + (level * 50); // Fórmula escalable
    }
    
    // Obtener recompensas de un nivel
    getRewards(level) {
        return this.rewards[level - 1] || null;
    }
    
    // Reclamar recompensa
    claimReward(level, isPremium = false) {
        const reward = this.getRewards(level);
        if (!reward) return { success: false, message: "Nivel inválido" };
        
        // Verificar si es premium y el jugador lo tiene
        if (isPremium && !this.hasPremium()) {
            return { success: false, message: "Necesitas el pase premium" };
        }
        
        const rewardData = isPremium ? reward.premium : reward.free;
        if (!rewardData) {
            return { success: false, message: "No hay recompensa disponible" };
        }
        
        // Aplicar recompensa
        if (rewardData.type === 'money') {
            economyManager.addMoney(rewardData.amount);
        } else if (rewardData.type === 'diamonds') {
            economyManager.addDiamonds(rewardData.amount);
        } else if (rewardData.item) {
            // Agregar item al inventario
            const itemType = rewardData.item.type + 's';
            if (!gameManager.playerData.inventory[itemType]) {
                gameManager.playerData.inventory[itemType] = [];
            }
            gameManager.playerData.inventory[itemType].push(rewardData.item);
            gameManager.savePlayerData();
        }
        
        return { success: true, message: "Recompensa reclamada", reward: rewardData };
    }
    
    // Obtener todas las recompensas
    getAllRewards() {
        return this.rewards;
    }
}

const battlePassManager = new BattlePassManager();

