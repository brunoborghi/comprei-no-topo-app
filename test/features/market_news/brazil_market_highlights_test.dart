import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Market extends Fake implements LiveMarketRepository {
  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) async => const Err(NetworkFailure());
}

/// Os "Destaques" do Mercado seguem a lista da configuração.
void main() {
  Future<void> show(
    WidgetTester tester,
    CatalogRemoteSettings? settings,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = MaterialApp(
      theme: CntTheme.light(),
      home: Scaffold(
        body: BrazilMarketStrip(
          selected: '',
          createReference: () =>
              MarketReferenceBloc(LoadMarketCandles(_Market())),
          onSelect: (_) {},
          paused: false,
        ),
      ),
    );
    await tester.pumpWidget(
      settings == null
          ? app
          : BlocProvider<SettingsCubit>.value(value: settings, child: app),
    );
    await tester.pump();
  }

  CatalogRemoteSettings settingsOf(List<String> highlights) {
    final cubit = CatalogRemoteSettings(RemoteSettings(highlights: highlights));
    addTearDown(cubit.close);
    return cubit;
  }

  List<String> tiles(WidgetTester tester) => [
    for (final tile in tester.widgetList<CntQuoteTile>(
      find.byType(CntQuoteTile),
    ))
      tile.label,
  ];
  List<String> names(List<String> symbols) => [
    for (final symbol in symbols) BrazilReference.bySymbol[symbol]!.name,
  ];
  CntFilterMenu<String> menu(WidgetTester tester) =>
      tester.widget(find.byType(CntFilterMenu<String>));

  testWidgets('sem configuração, a lista de sempre', (tester) async {
    await show(tester, null);
    expect(tiles(tester), names(RemoteSettings.defaults.highlights));
  });

  testWidgets('a lista da configuração, e a mudança dela com a tela aberta', (
    tester,
  ) async {
    final settings = settingsOf(['EWZ', 'NADA', 'FLBR']);
    await show(tester, settings);
    expect(tiles(tester), names(['EWZ', 'FLBR']));
    expect(menu(tester).options['Destaques'], 'Destaques · 2');
    settings.show(const RemoteSettings(highlights: ['BRF']));
    await tester.pump();
    await tester.pump();
    expect(tiles(tester), names(['BRF']));
  });

  testWidgets('sem símbolo conhecido, abre no primeiro grupo', (tester) async {
    await show(tester, settingsOf(['NADA']));
    final first = BrazilReference.groups.keys.first;
    expect(menu(tester).selected, first);
    expect(menu(tester).options, isNot(contains('Destaques')));
    expect(tiles(tester), isNotEmpty);
  });

  testWidgets('o grupo que a pessoa escolheu não muda com a lista', (
    tester,
  ) async {
    final settings = settingsOf(['EWZ']);
    await show(tester, settings);
    final last = BrazilReference.groups.keys.last;
    menu(tester).onSelected(last);
    await tester.pump();
    settings.show(const RemoteSettings(highlights: ['BRF']));
    await tester.pump();
    await tester.pump();
    expect(menu(tester).selected, last);
  });
}
