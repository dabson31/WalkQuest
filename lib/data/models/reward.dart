enum RewardCategory { voucher, gear, experience, charity }

/// something a walker can buy with points, usually provided by a sponsor
class Reward {
  const Reward({
    required this.id,
    required this.title,
    required this.partner,
    required this.description,
    required this.cost,
    required this.category,
  });

  final String id;
  final String title;
  final String partner;
  final String description;
  final int cost;
  final RewardCategory category;
}

/// a reward the walker has redeemed, with the code they show the partner
class Redemption {
  const Redemption({
    required this.reward,
    required this.code,
    required this.redeemedAt,
  });

  final Reward reward;
  final String code;
  final DateTime redeemedAt;
}
