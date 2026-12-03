import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'platform.dart';

/// icons per platform, Material Symbols on Android and SF style Cupertino
/// icons on iOS, use it like `AppIcons.of(context).today`
class AppIcons {
  const AppIcons._(this._ios);

  factory AppIcons.of(BuildContext context) => AppIcons._(context.isCupertino);

  final bool _ios;

  // navigation
  IconData get today => _ios ? CupertinoIcons.house : Icons.directions_walk_outlined;
  IconData get todaySelected => _ios ? CupertinoIcons.house_fill : Icons.directions_walk;
  IconData get compete => _ios ? CupertinoIcons.rosette : Icons.emoji_events_outlined;
  IconData get competeSelected => _ios ? CupertinoIcons.rosette : Icons.emoji_events;
  IconData get leagues => _ios ? CupertinoIcons.person_3 : Icons.groups_outlined;
  IconData get leaguesSelected => _ios ? CupertinoIcons.person_3_fill : Icons.groups;
  IconData get rewards => _ios ? CupertinoIcons.gift : Icons.redeem_outlined;
  IconData get rewardsSelected => _ios ? CupertinoIcons.gift_fill : Icons.redeem;

  // common
  IconData get back => _ios ? CupertinoIcons.chevron_back : Icons.arrow_back;
  IconData get chevron => _ios ? CupertinoIcons.chevron_right : Icons.chevron_right;
  IconData get add => _ios ? CupertinoIcons.plus : Icons.add;
  IconData get copy => _ios ? CupertinoIcons.doc_on_doc : Icons.copy;
  IconData get calendar => _ios ? CupertinoIcons.calendar : Icons.calendar_today_outlined;
  IconData get timer => _ios ? CupertinoIcons.timer : Icons.timer_outlined;
  IconData get people => _ios ? CupertinoIcons.person_2 : Icons.people_outline;
  IconData get flag => _ios ? CupertinoIcons.flag : Icons.flag_outlined;
  IconData get gift => _ios ? CupertinoIcons.gift : Icons.card_giftcard;
  IconData get ticket => _ios ? CupertinoIcons.ticket : Icons.confirmation_number_outlined;
  IconData get business => _ios ? CupertinoIcons.briefcase : Icons.add_business_outlined;
  IconData get join => _ios ? CupertinoIcons.person_add : Icons.vpn_key_outlined;
  IconData get success => _ios ? CupertinoIcons.checkmark_seal_fill : Icons.celebration;

  // activity
  IconData get walk => Icons.directions_walk;
  IconData get goalReached => _ios ? CupertinoIcons.checkmark_seal_fill : Icons.check_rounded;
  IconData get streak => _ios ? CupertinoIcons.flame_fill : Icons.local_fire_department;
  IconData get points => _ios ? CupertinoIcons.star_fill : Icons.stars_rounded;
  IconData get play => _ios ? CupertinoIcons.play_fill : Icons.play_arrow_rounded;
  IconData get stop => _ios ? CupertinoIcons.stop_fill : Icons.stop_rounded;
  IconData get sensor =>
      _ios ? CupertinoIcons.antenna_radiowaves_left_right : Icons.sensors;
  IconData get sensorOff =>
      _ios ? CupertinoIcons.exclamationmark_triangle : Icons.sensors_off;
  IconData get lock => _ios ? CupertinoIcons.lock : Icons.lock_outline;
  IconData get waiting => _ios ? CupertinoIcons.hourglass : Icons.hourglass_top;
  IconData get chart => _ios ? CupertinoIcons.chart_bar : Icons.bar_chart_rounded;
  IconData get insights => _ios ? CupertinoIcons.chart_bar : Icons.insights;
  IconData get trendUp => _ios ? CupertinoIcons.arrow_up_right : Icons.trending_up;
  IconData get trendDown => _ios ? CupertinoIcons.arrow_down_right : Icons.trending_down;
  IconData get idea => _ios ? CupertinoIcons.lightbulb : Icons.lightbulb_outline;

  // reward categories
  IconData get voucher => _ios ? CupertinoIcons.ticket : Icons.local_cafe_outlined;
  IconData get gear => _ios ? CupertinoIcons.bag : Icons.shopping_bag_outlined;
  IconData get experience => _ios ? CupertinoIcons.sportscourt : Icons.fitness_center;
  IconData get charity => _ios ? CupertinoIcons.tree : Icons.park_outlined;
}
