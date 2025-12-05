import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_data.dart';
import '../models/battle_pass_reward.dart';
import 'dart:math';

// Gestor principal del juego
class GameManager extends ChangeNotifier {
  static final GameManager _instance = GameManager._internal();
  factory GameManager() => _instance;
  GameManager._internal();

  PlayerData _playerData = PlayerData.initial();
  List<BattlePassReward> _battlePassRewards = [];

  // Constantes del pase de batalla
  static const int battlePassPremiumPrice = 95; // 95 diamantes
  static const int battlePassPremiumPlusPrice = 140; // 140 diamantes (pase + 15 niveles)
  static const int battlePassBonusLevels = 15; // Niveles extra del premium plus
  static const int battlePassMaxLevel = 50; // Nivel máximo base

  // Getters
  PlayerData get playerData => _playerData;
  List<BattlePassReward> get battlePassRewards => _battlePassRewards;
  int get money => _playerData.money;
  int get diamonds => _playerData.diamonds;
  int get cristalcoin => _playerData.cristalcoin;
  BattlePass get battlePass => _playerData.battlePass;
  bool get hasPremium => _playerData.battlePass.premium;

  // Inicializar
  Future<void> initialize() async {
    await loadPlayerData();
    _generateBattlePassRewards();
    notifyListeners();
  }

  // Cargar datos del jugador
  Future<void> loadPlayerData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataString = prefs.getString('donMatonPlayerData');
      if (dataString != null) {
        final data = json.decode(dataString);
        _playerData = PlayerData.fromJson(data);
      } else {
        _playerData = PlayerData.initial();
        await savePlayerData();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading player data: $e');
      _playerData = PlayerData.initial();
    }
  }

  // Guardar datos del jugador
  Future<void> savePlayerData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataString = json.encode(_playerData.toJson());
      await prefs.setString('donMatonPlayerData', dataString);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving player data: $e');
    }
  }

  // Agregar dinero
  Future<void> addMoney(int amount) async {
    _playerData = _playerData.copyWith(money: _playerData.money + amount);
    await savePlayerData();
  }

  // Agregar diamantes
  Future<void> addDiamonds(int amount) async {
    _playerData = _playerData.copyWith(diamonds: _playerData.diamonds + amount);
    await savePlayerData();
  }

  // Agregar cristalcoin
  Future<void> addCristalcoin(int amount) async {
    _playerData = _playerData.copyWith(cristalcoin: _playerData.cristalcoin + amount);
    await savePlayerData();
  }

  // Gastar dinero
  Future<bool> spendMoney(int amount) async {
    if (_playerData.money >= amount) {
      _playerData = _playerData.copyWith(money: _playerData.money - amount);
      await savePlayerData();
      return true;
    }
    return false;
  }

  // Gastar diamantes
  Future<bool> spendDiamonds(int amount) async {
    if (_playerData.diamonds >= amount) {
      _playerData = _playerData.copyWith(diamonds: _playerData.diamonds - amount);
      await savePlayerData();
      return true;
    }
    return false;
  }

  // Gastar cristalcoin
  Future<bool> spendCristalcoin(int amount) async {
    if (_playerData.cristalcoin >= amount) {
      _playerData = _playerData.copyWith(cristalcoin: _playerData.cristalcoin - amount);
      await savePlayerData();
      return true;
    }
    return false;
  }

  // Comprar pase premium
  Future<Map<String, dynamic>> buyPremiumBattlePass() async {
    if (_playerData.battlePass.premium) {
      return {'success': false, 'message': 'Ya tienes el pase premium'};
    }

    if (_playerData.cristalcoin >= battlePassPremiumPrice) {
      final spent = await spendCristalcoin(battlePassPremiumPrice);
      if (spent) {
        _playerData = _playerData.copyWith(
          battlePass: _playerData.battlePass.copyWith(premium: true),
        );
        await savePlayerData();
        return {'success': true, 'message': '¡Pase premium adquirido!'};
      }
    }
    return {'success': false, 'message': 'No tienes suficientes diamantes'};
  }

  // Comprar pase premium plus (pase + 15 niveles extra)
  Future<Map<String, dynamic>> buyPremiumBattlePassPlus() async {
    if (_playerData.battlePass.premium && _playerData.battlePass.bonusLevels >= battlePassBonusLevels) {
      return {'success': false, 'message': 'Ya tienes el pase premium plus'};
    }

    if (_playerData.cristalcoin >= battlePassPremiumPlusPrice) {
      final spent = await spendCristalcoin(battlePassPremiumPlusPrice);
      if (spent) {
        _playerData = _playerData.copyWith(
          battlePass: _playerData.battlePass.copyWith(
            premium: true,
            bonusLevels: battlePassBonusLevels,
          ),
        );
        await savePlayerData();
        _generateBattlePassRewards(); // Regenerar recompensas con nuevos niveles
        return {'success': true, 'message': '¡Pase premium plus adquirido! (+15 niveles)'};
      }
    }
    return {'success': false, 'message': 'No tienes suficientes diamantes'};
  }

  // Agregar experiencia al pase
  Future<Map<String, dynamic>> addBattlePassExperience(int amount) async {
    final currentLevel = _playerData.battlePass.level;
    final currentExp = _playerData.battlePass.experience;
    final expNeeded = getExperienceNeeded(currentLevel);
    final maxLevel = _playerData.battlePass.maxLevel;

    int newExp = currentExp + amount;
    int newLevel = currentLevel;

    // Subir de nivel si es necesario
    while (newExp >= expNeeded && newLevel < maxLevel) {
      newExp -= expNeeded;
      newLevel++;
    }

    _playerData = _playerData.copyWith(
      battlePass: _playerData.battlePass.copyWith(
        level: newLevel,
        experience: newExp,
      ),
    );
    await savePlayerData();

    return {
      'levelUp': newLevel > currentLevel,
      'newLevel': newLevel,
      'newExp': newExp,
    };
  }

  // Obtener experiencia necesaria para el siguiente nivel
  int getExperienceNeeded(int level) {
    return 100 + (level * 50);
  }

  // Generar recompensas del pase de batalla
  void _generateBattlePassRewards() {
    final rewards = <BattlePassReward>[];
    final maxLevel = _playerData.battlePass.maxLevel;
    final random = Random();

    for (int level = 1; level <= maxLevel; level++) {
      // Recompensa gratuita (cada 5 niveles) - Siempre cosméticos (items)
      RewardData? freeReward;
      if (level % 5 == 0) {
        // Las recompensas gratuitas siempre son cosméticos (no dinero ni diamantes)
        const cosmeticTypes = ['clothes', 'weapon', 'backpack', 'accessory'];
        final rewardType = cosmeticTypes[random.nextInt(cosmeticTypes.length)];
        freeReward = RewardData(
          type: rewardType,
          amount: null,
          item: _getRandomItem(level, rewardType, random),
        );
      }

      // Recompensa premium (cada nivel)
      // Niveles específicos con recompensa de dinero (250)
      final specificMoneyLevels = [1, 2, 6, 7, 8, 11, 12, 16, 17];
      final premiumRewardType = specificMoneyLevels.contains(level)
          ? 'money'
          : _getRandomRewardType(random);
      final premiumReward = RewardData(
        type: premiumRewardType,
        amount: specificMoneyLevels.contains(level)
            ? 250
            : _getRandomAmount(level, random),
        item: premiumRewardType != 'money' && premiumRewardType != 'diamonds'
            ? _getRandomItem(level, premiumRewardType, random)
            : null,
      );

      rewards.add(BattlePassReward(
        level: level,
        free: freeReward,
        premium: premiumReward,
      ));
    }

    _battlePassRewards = rewards;
  }

  // Obtener tipo de recompensa aleatorio
  String _getRandomRewardType(Random random) {
    const types = ['money', 'diamonds', 'clothes', 'weapon', 'backpack', 'accessory'];
    return types[random.nextInt(types.length)];
  }

  // Obtener cantidad aleatoria basada en el nivel
  int _getRandomAmount(int level, Random random) {
    if (level <= 10) return random.nextInt(100) + 50;
    if (level <= 25) return random.nextInt(200) + 100;
    return random.nextInt(500) + 200;
  }

  // Obtener item aleatorio
  Item _getRandomItem(int level, String type, Random random) {
    final names = {
      'clothes': ['Camiseta Élite', 'Chaleco Táctico', 'Uniforme de Combate', 'Traje de Asalto'],
      'weapon': ['Pistola Táctica', 'Rifle de Asalto', 'Subfusil', 'Francotirador'],
      'backpack': ['Mochila Táctica', 'Mochila Militar', 'Mochila de Combate'],
      'accessory': ['Gafas Tácticas', 'Gorra Militar', 'Guantes de Combate', 'Chal de Combate'],
    };

    final typeNames = names[type] ?? ['Item'];
    final itemName = typeNames[random.nextInt(typeNames.length)];

    return Item(
      id: '${type}_${level}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      name: '$itemName Nv.$level',
      rarity: _getRarity(level),
    );
  }

  // Obtener rareza basada en el nivel
  String _getRarity(int level) {
    if (level <= 10) return 'común';
    if (level <= 25) return 'raro';
    if (level <= 40) return 'épico';
    return 'legendario';
  }

  // Obtener recompensa de un nivel
  BattlePassReward? getReward(int level) {
    if (level < 1 || level > _battlePassRewards.length) return null;
    return _battlePassRewards[level - 1];
  }

  // Reclamar recompensa
  Future<Map<String, dynamic>> claimReward(int level, bool isPremium) async {
    final reward = getReward(level);
    if (reward == null) {
      return {'success': false, 'message': 'Nivel inválido'};
    }

    // Verificar si es premium y el jugador lo tiene
    if (isPremium && !_playerData.battlePass.premium) {
      return {'success': false, 'message': 'Necesitas el pase premium'};
    }

    final rewardData = isPremium ? reward.premium : reward.free;
    if (rewardData == null) {
      return {'success': false, 'message': 'No hay recompensa disponible'};
    }

    // Aplicar recompensa
    if (rewardData.type == 'money') {
      await addMoney(rewardData.amount ?? 0);
    } else if (rewardData.type == 'diamonds') {
      await addDiamonds(rewardData.amount ?? 0);
    } else if (rewardData.item != null) {
      // Agregar item al inventario
      await _addItemToInventory(rewardData.item!);
    }

    return {'success': true, 'message': 'Recompensa reclamada', 'reward': rewardData};
  }

  // Agregar item al inventario
  Future<void> _addItemToInventory(Item item) async {
    final inventory = _playerData.inventory;
    Inventory newInventory;

    switch (item.type) {
      case 'clothes':
        final clothes = [...inventory.clothes, item];
        newInventory = Inventory(
          clothes: clothes,
          weapons: inventory.weapons,
          backpacks: inventory.backpacks,
          accessories: inventory.accessories,
        );
        break;
      case 'weapon':
        final weapons = [...inventory.weapons, item];
        newInventory = Inventory(
          clothes: inventory.clothes,
          weapons: weapons,
          backpacks: inventory.backpacks,
          accessories: inventory.accessories,
        );
        break;
      case 'backpack':
        final backpacks = [...inventory.backpacks, item];
        newInventory = Inventory(
          clothes: inventory.clothes,
          weapons: inventory.weapons,
          backpacks: backpacks,
          accessories: inventory.accessories,
        );
        break;
      case 'accessory':
        final accessories = [...inventory.accessories, item];
        newInventory = Inventory(
          clothes: inventory.clothes,
          weapons: inventory.weapons,
          backpacks: inventory.backpacks,
          accessories: accessories,
        );
        break;
      default:
        return;
    }

    _playerData = _playerData.copyWith(inventory: newInventory);
    await savePlayerData();
  }

  // Equipar item
  Future<void> equipItem(String type, String itemId) async {
    final equipped = _playerData.equipped;
    EquippedItems newEquipped;

    if (type == 'accessory') {
      final accessories = [...equipped.accessories];
      if (!accessories.contains(itemId)) {
        accessories.add(itemId);
      }
      newEquipped = EquippedItems(
        clothes: equipped.clothes,
        weapon: equipped.weapon,
        backpack: equipped.backpack,
        accessories: accessories,
      );
    } else {
      newEquipped = EquippedItems(
        clothes: type == 'clothes' ? itemId : equipped.clothes,
        weapon: type == 'weapon' ? itemId : equipped.weapon,
        backpack: type == 'backpack' ? itemId : equipped.backpack,
        accessories: equipped.accessories,
      );
    }

    _playerData = _playerData.copyWith(equipped: newEquipped);
    await savePlayerData();
  }
}

