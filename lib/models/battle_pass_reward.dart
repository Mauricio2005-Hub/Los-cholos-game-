import 'player_data.dart';

// Modelo de recompensa del pase de batalla
class BattlePassReward {
  final int level;
  final RewardData? free;
  final RewardData? premium;

  BattlePassReward({
    required this.level,
    this.free,
    this.premium,
  });

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'free': free?.toJson(),
      'premium': premium?.toJson(),
    };
  }

  factory BattlePassReward.fromJson(Map<String, dynamic> json) {
    return BattlePassReward(
      level: json['level'] ?? 1,
      free: json['free'] != null
          ? RewardData.fromJson(json['free'])
          : null,
      premium: json['premium'] != null
          ? RewardData.fromJson(json['premium'])
          : null,
    );
  }
}

// Datos de recompensa
class RewardData {
  final String type; // 'money', 'diamonds', 'clothes', 'weapon', 'backpack', 'accessory'
  final int? amount;
  final Item? item;

  RewardData({
    required this.type,
    this.amount,
    this.item,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
      'item': item?.toJson(),
    };
  }

  factory RewardData.fromJson(Map<String, dynamic> json) {
    return RewardData(
      type: json['type'] ?? 'money',
      amount: json['amount'],
      item: json['item'] != null ? Item.fromJson(json['item']) : null,
    );
  }
}

