import 'package:flutter/material.dart';

/// WalkQuest brand accents that aren't part of the Material color scheme,
/// the text colors here hit 4.5:1 contrast on their containers and on cards
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({
    required this.reward,
    required this.rewardContainer,
    required this.onRewardContainer,
    required this.streak,
  });

  /// gold for icons and fills, a fixed accent: same in light and dark
  final Color reward;

  /// soft gold background (points pills, balance card)
  final Color rewardContainer;

  /// readable gold-brown text on [rewardContainer] and on cards
  final Color onRewardContainer;

  /// streak flame
  final Color streak;

  static const light = BrandColors(
    reward: Color(0xFFF5A524),
    rewardContainer: Color(0xFFFFEDC2),
    onRewardContainer: Color(0xFF5C3B00),
    streak: Color(0xFFE8590C),
  );

  static const dark = BrandColors(
    reward: Color(0xFFF5A524),
    rewardContainer: Color(0xFF4A3300),
    onRewardContainer: Color(0xFFFFDFA0),
    streak: Color(0xFFFF8A4C),
  );

  @override
  BrandColors copyWith({
    Color? reward,
    Color? rewardContainer,
    Color? onRewardContainer,
    Color? streak,
  }) =>
      BrandColors(
        reward: reward ?? this.reward,
        rewardContainer: rewardContainer ?? this.rewardContainer,
        onRewardContainer: onRewardContainer ?? this.onRewardContainer,
        streak: streak ?? this.streak,
      );

  @override
  BrandColors lerp(BrandColors? other, double t) {
    if (other == null) return this;
    return BrandColors(
      reward: Color.lerp(reward, other.reward, t)!,
      rewardContainer: Color.lerp(rewardContainer, other.rewardContainer, t)!,
      onRewardContainer:
          Color.lerp(onRewardContainer, other.onRewardContainer, t)!,
      streak: Color.lerp(streak, other.streak, t)!,
    );
  }
}

extension BrandColorsContext on BuildContext {
  BrandColors get brand => Theme.of(this).extension<BrandColors>()!;
}
