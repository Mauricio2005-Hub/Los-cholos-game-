// Gestor principal del juego
class GameManager {
    constructor() {
        this.playerData = {
            name: "Don Matón",
            level: 1,
            experience: 0,
            money: EconomyConfig.initialMoney,
            diamonds: EconomyConfig.initialDiamonds,
            cristalcoin: EconomyConfig.initialCristalcoin,
            inventory: {
                clothes: [],
                weapons: [],
                backpacks: [],
                accessories: []
            },
            equipped: {
                clothes: null,
                weapon: null,
                backpack: null,
                accessories: []
            },
            battlePass: {
                level: 1,
                experience: 0,
                premium: false // false = gratis, true = premium (80 pesos)
            }
        };
        
        this.loadPlayerData();
    }
    
    // Cargar datos del jugador desde localStorage
    loadPlayerData() {
        const saved = localStorage.getItem('donMatonPlayerData');
        if (saved) {
            this.playerData = { ...this.playerData, ...JSON.parse(saved) };
        }
    }
    
    // Guardar datos del jugador
    savePlayerData() {
        localStorage.setItem('donMatonPlayerData', JSON.stringify(this.playerData));
    }
    
    // Obtener datos del jugador
    getPlayerData() {
        return this.playerData;
    }
    
    // Actualizar dinero
    addMoney(amount) {
        this.playerData.money += amount;
        this.savePlayerData();
    }
    
    // Actualizar diamantes
    addDiamonds(amount) {
        this.playerData.diamonds += amount;
        this.savePlayerData();
    }
    
    // Actualizar cristalcoin
    addCristalcoin(amount) {
        this.playerData.cristalcoin += amount;
        this.savePlayerData();
    }
    
    // Comprar pase premium
    buyPremiumBattlePass() {
        if (this.playerData.battlePass.premium) {
            return { success: false, message: "Ya tienes el pase premium" };
        }
        
        if (this.playerData.diamonds >= BATTLE_PASS_PREMIUM_PRICE) {
            this.playerData.diamonds -= BATTLE_PASS_PREMIUM_PRICE;
            this.playerData.battlePass.premium = true;
            this.savePlayerData();
            return { success: true, message: "¡Pase premium adquirido!" };
        } else {
            return { success: false, message: "No tienes suficientes diamantes" };
        }
    }
    
    // Equipar item
    equipItem(type, itemId) {
        if (type === 'accessories') {
            // Los accesorios pueden ser múltiples
            if (!this.playerData.equipped.accessories.includes(itemId)) {
                this.playerData.equipped.accessories.push(itemId);
            }
        } else {
            this.playerData.equipped[type] = itemId;
        }
        this.savePlayerData();
    }
    
    // Desequipar item
    unequipItem(type, itemId) {
        if (type === 'accessories') {
            const index = this.playerData.equipped.accessories.indexOf(itemId);
            if (index > -1) {
                this.playerData.equipped.accessories.splice(index, 1);
            }
        } else {
            this.playerData.equipped[type] = null;
        }
        this.savePlayerData();
    }
}

// Instancia global
const gameManager = new GameManager();

