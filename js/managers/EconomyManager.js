// Gestor de economía (dinero, diamantes y cristalcoin)
class EconomyManager {
    constructor() {
        this.gameManager = gameManager;
    }
    
    // Obtener dinero actual
    getMoney() {
        return this.gameManager.playerData.money;
    }
    
    // Obtener diamantes actuales
    getDiamonds() {
        return this.gameManager.playerData.diamonds;
    }
    
    // Obtener cristalcoin actual
    getCristalcoin() {
        return this.gameManager.playerData.cristalcoin;
    }
    
    // Agregar dinero
    addMoney(amount) {
        this.gameManager.addMoney(amount);
    }
    
    // Agregar diamantes
    addDiamonds(amount) {
        this.gameManager.addDiamonds(amount);
    }
    
    // Agregar cristalcoin
    addCristalcoin(amount) {
        this.gameManager.addCristalcoin(amount);
    }
    
    // Gastar dinero
    spendMoney(amount) {
        if (this.gameManager.playerData.money >= amount) {
            this.gameManager.playerData.money -= amount;
            this.gameManager.savePlayerData();
            return true;
        }
        return false;
    }
    
    // Gastar diamantes
    spendDiamonds(amount) {
        if (this.gameManager.playerData.diamonds >= amount) {
            this.gameManager.playerData.diamonds -= amount;
            this.gameManager.savePlayerData();
            return true;
        }
        return false;
    }
    
    // Gastar cristalcoin
    spendCristalcoin(amount) {
        if (this.gameManager.playerData.cristalcoin >= amount) {
            this.gameManager.playerData.cristalcoin -= amount;
            this.gameManager.savePlayerData();
            return true;
        }
        return false;
    }
}

const economyManager = new EconomyManager();

