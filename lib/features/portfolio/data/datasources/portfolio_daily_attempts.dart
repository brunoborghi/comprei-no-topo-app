import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: PortfolioDailyAttempts)
final class DevicePortfolioDailyAttempts implements PortfolioDailyAttempts {
  const DevicePortfolioDailyAttempts();

  @override
  Future<bool> reserve(String owner, String day) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'portfolio.dailyTwr.${sha256.convert(utf8.encode(owner))}';
    if (prefs.getString(key) == day) return false;
    return prefs.setString(key, day);
  }
}
