import 'package:flutter/material.dart';

IconData serviceIconData(String iconName) {
  switch (iconName) {
    case 'child_care':
      return Icons.child_care_rounded;
    case 'account_balance_wallet':
      return Icons.account_balance_wallet_rounded;
    case 'directions_car':
      return Icons.directions_car_rounded;
    case 'shopping_basket':
      return Icons.shopping_basket_rounded;
    case 'home_work':
      return Icons.home_work_rounded;
    case 'water_drop':
      return Icons.water_drop_rounded;
    default:
      return Icons.description_rounded;
  }
}
