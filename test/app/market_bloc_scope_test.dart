import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

class _Market extends Mock implements LiveMarketRepository {}

void main() {
  test(
    'DI isolates each search and shares one price alerts subscription owner',
    () async {
      SharedPreferences.setMockInitialValues({});
      final services = GetIt.asNewInstance();
      addTearDown(services.reset);
      await services.init();
      services.pushNewScope(
        init: (scope) {
          scope.registerSingleton<MarketQuotesRepository>(_Quotes());
          scope.registerSingleton<LiveMarketRepository>(_Market());
        },
      );

      final market = services<MarketSearchBloc>();
      final composer = services<MarketSearchBloc>();
      addTearDown(composer.close);
      expect(composer, isNot(same(market)));
      await market.close();
      expect(composer.isClosed, isFalse);

      final alerts = services<PriceAlertsBloc>();
      addTearDown(alerts.close);
      expect(services<PriceAlertsBloc>(), same(alerts));
    },
  );
}
