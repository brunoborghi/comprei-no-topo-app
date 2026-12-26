import 'package:shared_preferences/shared_preferences.dart';

import 'portfolio_lock_native.dart'
    if (dart.library.js_interop) 'portfolio_lock_web.dart'
    as platform;

Future<T> withPortfolioLock<T>(String owner, Future<T> Function() intent) =>
    platform.withPortfolioLock(owner, () async {
      if (const bool.fromEnvironment('dart.library.js_interop')) {
        // The per-tab preferences cache must see any other tab's receipt.
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
      }
      return intent();
    });
