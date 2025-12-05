// Modelo de datos del jugador
class PlayerData {
  final String name;
  final int level;
  final int experience;
  final int money;
  final int diamonds;
  final int cristalcoin;
  final Inventory inventory;
  final EquippedItems equipped;
  final BattlePass battlePass;

  PlayerData({
    required this.name,
    required this.level,
    required this.experience,
    required this.money,
    required this.diamonds,
    required this.cristalcoin,
    required this.inventory,
    required this.equipped,
    required this.battlePass,
  });

  // Crear datos iniciales
  factory PlayerData.initial() {
    return PlayerData(
      name: "Don Matón",
      level: 1,
      experience: 0,
      money: 1000,
      diamonds: 50,
      cristalcoin: 0,
      inventory: Inventory.initial(),
      equipped: EquippedItems.initial(),
      battlePass: BattlePass.initial(),
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'level': level,
      'experience': experience,
      'money': money,
      'diamonds': diamonds,
      'cristalcoin': cristalcoin,
      'inventory': inventory.toJson(),
      'equipped': equipped.toJson(),
      'battlePass': battlePass.toJson(),
    };
  }

  // Crear desde JSON
  factory PlayerData.fromJson(Map<String, dynamic> json) {
    return PlayerData(
      name: json['name'] ?? 'Don Matón',
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      money: json['money'] ?? 1000,
      diamonds: json['diamonds'] ?? 50,
      cristalcoin: json['cristalcoin'] ?? 0,
      inventory: Inventory.fromJson(json['inventory'] ?? {}),
      equipped: EquippedItems.fromJson(json['equipped'] ?? {}),
      battlePass: BattlePass.fromJson(json['battlePass'] ?? {}),
    );
  }

  // Copiar con cambios
  PlayerData copyWith({
    String? name,
    int? level,
    int? experience,
    int? money,
    int? diamonds,
    int? cristalcoin,
    Inventory? inventory,
    EquippedItems? equipped,
    BattlePass? battlePass,
  }) {
    return PlayerData(
      name: name ?? this.name,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      money: money ?? this.money,
      diamonds: diamonds ?? this.diamonds,
      cristalcoin: cristalcoin ?? this.cristalcoin,
      inventory: inventory ?? this.inventory,
      equipped: equipped ?? this.equipped,
      battlePass: battlePass ?? this.battlePass,
    );
  }
}

// Inventario
class Inventory {
  final List<Item> clothes;
  final List<Item> weapons;
  final List<Item> backpacks;
  final List<Item> accessories;

  Inventory({
    required this.clothes,
    required this.weapons,
    required this.backpacks,
    required this.accessories,
  });

  factory Inventory.initial() {
    return Inventory(
      clothes: [],
      weapons: [],
      backpacks: [],
      accessories: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clothes': clothes.map((item) => item.toJson()).toList(),
      'weapons': weapons.map((item) => item.toJson()).toList(),
      'backpacks': backpacks.map((item) => item.toJson()).toList(),
      'accessories': accessories.map((item) => item.toJson()).toList(),
    };
  }

  factory Inventory.fromJson(Map<String, dynamic> json) {
    return Inventory(
      clothes: (json['clothes'] as List<dynamic>?)
              ?.map((item) => Item.fromJson(item))
              .toList() ??
          [],
      weapons: (json['weapons'] as List<dynamic>?)
              ?.map((item) => Item.fromJson(item))
              .toList() ??
          [],
      backpacks: (json['backpacks'] as List<dynamic>?)
              ?.map((item) => Item.fromJson(item))
              .toList() ??
          [],
      accessories: (json['accessories'] as List<dynamic>?)
              ?.map((item) => Item.fromJson(item))
              .toList() ??
          [],
    );
  }
}

// Items equipados
class EquippedItems {
  final String? clothes;
  final String? weapon;
  final String? backpack;
  final List<String> accessories;

  EquippedItems({
    this.clothes,
    this.weapon,
    this.backpack,
    required this.accessories,
  });

  factory EquippedItems.initial() {
    return EquippedItems(
      clothes: null,
      weapon: null,
      backpack: null,
      accessories: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clothes': clothes,
      'weapon': weapon,
      'backpack': backpack,
      'accessories': accessories,
    };
  }

  factory EquippedItems.fromJson(Map<String, dynamic> json) {
    return EquippedItems(
      clothes: json['clothes'],
      weapon: json['weapon'],
      backpack: json['backpack'],
      accessories: (json['accessories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

// Item
class Item {
  final String id;
  final String type;
  final String name;
  final String rarity;

  Item({
    required this.id,
    required this.type,
    required this.name,
    required this.rarity,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'rarity': rarity,
    };
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      rarity: json['rarity'] ?? 'común',
    );
  }
}

// Pase de Batalla
class BattlePass {
  final int level;
  final int experience;
  final bool premium;
  final int bonusLevels; // Niveles extra del pase premium plus

  BattlePass({
    required this.level,
    required this.experience,
    required this.premium,
    this.bonusLevels = 0,
  });

  factory BattlePass.initial() {
    return BattlePass(
      level: 1,
      experience: 0,
      premium: false,
      bonusLevels: 0,
    );
  }

  // Nivel máximo considerando bonus
  int get maxLevel => 50 + bonusLevels;

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'experience': experience,
      'premium': premium,
      'bonusLevels': bonusLevels,
    };
  }

  factory BattlePass.fromJson(Map<String, dynamic> json) {
    return BattlePass(
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      premium: json['premium'] ?? false,
      bonusLevels: json['bonusLevels'] ?? 0,
    );
  }

  BattlePass copyWith({
    int? level,
    int? experience,
    bool? premium,
    int? bonusLevels,
  }) {
    return BattlePass(
      level: level ?? this.level,
      experience: experience ?? this.experience,
      premium: premium ?? this.premium,
      bonusLevels: bonusLevels ?? this.bonusLevels,
    );
  }
}

// Extensión para copiar Inventory
extension InventoryExtension on Inventory {
  Inventory copyWith({
    List<Item>? clothes,
    List<Item>? weapons,
    List<Item>? backpacks,
    List<Item>? accessories,
  }) {
    return Inventory(
      clothes: clothes ?? this.clothes,
      weapons: weapons ?? this.weapons,
      backpacks: backpacks ?? this.backpacks,
      accessories: accessories ?? this.accessories,
    );
  }
}

// Extensión para copiar EquippedItems
extension EquippedItemsExtension on EquippedItems {
  EquippedItems copyWith({
    String? clothes,
    String? weapon,
    String? backpack,
    List<String>? accessories,
  }) {
    return EquippedItems(
      clothes: clothes ?? this.clothes,
      weapon: weapon ?? this.weapon,
      backpack: backpack ?? this.backpack,
      accessories: accessories ?? this.accessories,
    );
  }
}

