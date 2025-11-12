// Gestor de inventario
class InventoryManager {
    constructor() {
        this.gameManager = gameManager;
    }
    
    // Obtener inventario completo
    getInventory() {
        return this.gameManager.playerData.inventory;
    }
    
    // Obtener items equipados
    getEquipped() {
        return this.gameManager.playerData.equipped;
    }
    
    // Obtener items por tipo
    getItemsByType(type) {
        const typeKey = type + 's'; // clothes -> clothes, weapon -> weapons
        return this.gameManager.playerData.inventory[typeKey] || [];
    }
    
    // Agregar item al inventario
    addItem(item) {
        const typeKey = item.type + 's';
        if (!this.gameManager.playerData.inventory[typeKey]) {
            this.gameManager.playerData.inventory[typeKey] = [];
        }
        this.gameManager.playerData.inventory[typeKey].push(item);
        this.gameManager.savePlayerData();
    }
    
    // Equipar item
    equipItem(type, itemId) {
        this.gameManager.equipItem(type, itemId);
    }
    
    // Desequipar item
    unequipItem(type, itemId) {
        this.gameManager.unequipItem(type, itemId);
    }
    
    // Verificar si un item está equipado
    isEquipped(type, itemId) {
        if (type === 'accessory') {
            return this.gameManager.playerData.equipped.accessories.includes(itemId);
        }
        return this.gameManager.playerData.equipped[type] === itemId;
    }
}

const inventoryManager = new InventoryManager();

