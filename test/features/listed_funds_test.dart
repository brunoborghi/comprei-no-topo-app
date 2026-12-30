import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/corporate_dividend_canonicalizer.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_listings.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_transaction_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/widgetbook/palette_math.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _funds = AssetClass.fundosListados;
final _now = DateTime.utc(2026, 12, 30, 15);

PortfolioAssetEntity _asset(AssetClass kind) => PortfolioAssetEntity(
  id: 'TEST11',
  ownerId: 'u',
  ticker: 'TEST11',
  name: 'Fundo de teste',
  assetClass: kind,
  sector: '',
  currency: CurrencyCode.brl,
  quantity: 10,
  avgPrice: 90,
  currentPrice: 100,
  fxRate: 1,
  balanceBrl: 1000,
  investedBrl: 900,
  createdAt: _now,
  updatedAt: _now,
);

MarketSearchItemEntity _item(String ticker, String kind) =>
    MarketSearchItemEntity(
      symbol: ticker,
      displayTicker: ticker,
      name: ticker,
      exchange: 'B3',
      quoteType: 'FI-INFRA',
      assetClass: kind,
      currency: 'BRL',
      sector: kind,
      price: 101.5,
    );

/// Uma página por cursor, como o catálogo da API.
class _Catalog extends Fake implements MarketQuotesRepository {
  _Catalog(this.pages);
  final List<List<MarketSearchItemEntity>> pages;
  final asked = <(String, int, String?)>[];

  @override
  Future<Result<MarketCatalogPageEntity>> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
    MarketRead? read,
  }) async {
    asked.add((market, page, cursor));
    final more = page < pages.length;
    return Success(
      MarketCatalogPageEntity(
        items: pages[page - 1],
        totalCount: pages.fold(0, (n, p) => n + p.length),
        status: more ? 'continue' : 'end',
        nextCursor: more ? 'c${page + 1}' : null,
        sectors: const [],
        brapiTokenConfigured: true,
        fetchedAt: _now,
      ),
    );
  }
}

void main() {
  group('Contrato', () {
    test('o rótulo e os sinônimos viram Fundos Listados', () {
      expect(_funds.label, 'Fundos Listados');
      for (final raw in [
        'Fundos Listados',
        ' fundos listados ',
        'Fundo Listado',
        'FI-Infra',
        'FI-Agro',
        'Fiagro',
        'FIP',
        'FIDC',
      ]) {
        expect(AssetClass.fromContract(raw), _funds, reason: raw);
      }
      expect(AssetClass.fromContract('FII'), AssetClass.fiis);
      expect(AssetClass.fromContract('ETF'), AssetClass.etfs);
      expect(AssetClass.fromContract('desconhecida'), AssetClass.acoesBr);
    });

    test('a meta padrão da classe é zero e a soma continua 100', () {
      const targets = PortfolioSnapshot.defaultClassTargets;
      expect(targets.keys.toSet(), AssetClass.values.toSet());
      expect(targets[_funds], 0);
      expect(targets.values.reduce((a, b) => a + b), 100);
    });
  });

  // 1F.6: a leitura não migra a classe gravada.
  test('uma posição gravada como FIIs continua FIIs', () {
    final stored = {
      ...PortfolioAssetModel.fromEntity(_asset(AssetClass.fiis)).toJson(),
      'name': 'Fundo de infraestrutura FI-Infra',
      'sector': 'FI-Infra',
    };
    expect(stored['assetClass'], 'FIIs');
    expect(
      PortfolioAssetModel.fromJson(stored).toEntity().assetClass,
      AssetClass.fiis,
    );
    final trade = PortfolioTransactionModel.fromJson(const {
      'id': 't',
      'ownerId': 'u',
      'date': '2025-01-10',
      'group': 'Negociação',
      'type': 'Compra',
      'ticker': 'TEST11',
      'assetClass': 'FIIs',
      'quantity': 10,
      'unitPrice': 90,
      'totalBrl': 900,
      'notes': 'FI-Infra',
    }).toEntity();
    expect(trade.assetClass, AssetClass.fiis);
  });

  test('uma posição da classe nova vai e volta com o mesmo rótulo', () {
    final json = PortfolioAssetModel.fromEntity(_asset(_funds)).toJson();
    expect(json['assetClass'], 'Fundos Listados');
    expect(PortfolioAssetModel.fromJson(json).toEntity().assetClass, _funds);
  });

  group('Precificação e exibição', () {
    test('é cotado em bolsa, como FIIs, e não tem curva própria', () {
      final asset = _asset(_funds);
      expect(asset.isCustomCurveAsset, isFalse);
      expect(asset.listed, isTrue);
      final priced = const PortfolioValuationService().applyLiveQuotes(
        assets: [asset],
        quotes: {'TEST11': const QuoteUpdateInput(price: 110)},
      );
      expect(priced.single.balanceBrl, 1100);
      expect(
        DividendLedgerService.isListedTicker('TEST11', assetClass: _funds),
        isTrue,
      );
    });

    test('o perfil é o de FII, sem a aba de vacância, imóveis e FFO', () {
      final fund = AssetDisplayProfileEntity.fallbackForAssetClass(_funds);
      final fii = AssetDisplayProfileEntity.fallbackForAssetClass(
        AssetClass.fiis,
      );
      expect(fund.toJson()..remove('tabs'), fii.toJson()..remove('tabs'));
      expect(fund.tabs, ['valuation', 'dividends_statement']);
    });

    test('o choque de mercado atinge a classe', () {
      final result = RiskCerradoService.simulate(
        rows: const RiskCerradoService().computeCerradoContribution(
          assets: [_asset(_funds)],
          cerradoNotes: const {},
          newContributionBrl: 0,
        ),
        total: 1000,
        equityShock: -.2,
      );
      expect((result.exposed, result.projected), (1000, 800));
    });

    test('proventos seguem a regra de FIIs: um rendimento por mês', () {
      CorporateEventEntity event(String id, String source) =>
          CorporateEventEntity(
            id: id,
            ticker: 'TEST11',
            kind: CorporateEventKind.dividend,
            exDate: '2026-01-05',
            paymentDate: '2026-01-15',
            amountPerShare: 1,
            currency: 'BRL',
            label: '',
            source: source,
          );
      final events = [event('a', 'yahoo'), event('b', 'b3')];
      for (final kind in [AssetClass.fiis, _funds]) {
        expect(
          const CorporateDividendCanonicalizer()
              .canonicalize(events: events, assetClass: kind)
              .map((e) => e.id),
          ['b'],
          reason: kind.label,
        );
      }
    });
  });

  group('Explorar', () {
    test('a classe da API vale para o item do catálogo', () {
      final item = ExploreListings.fromCatalog(
        _item('INFR11', 'Fundos Listados'),
        _now,
      );
      expect((item.assetClass, item.price), (_funds, 101.5));
      expect(
        ExploreListings.fromCatalog(_item('IMOB11', 'FIIs'), _now).assetClass,
        AssetClass.fiis,
      );
    });

    test('o filtro só traz a classe e segue as páginas até achá-la', () async {
      final catalog = _Catalog([
        [_item('ACAO3', 'Ações BR'), _item('IMOB11', 'FIIs')],
        [_item('INFR11', 'Fundos Listados'), _item('INDX11', 'ETFs')],
        [_item('AGRO11', 'Fundos Listados')],
      ]);
      final result = await QueryExploreCatalog(catalog)(
        LatestMarketRead().start(),
        assetClass: _funds,
        query: '',
      );
      final page = result.dataOrNull!;
      expect(page.items.map((i) => i.ticker), ['INFR11', 'AGRO11']);
      expect((page.status, page.total, page.next), ('end', 2, null));
      // A API não tem filtro para a classe.
      expect(catalog.asked, [
        ('todos', 1, null),
        ('todos', 2, 'c2'),
        ('todos', 3, 'c3'),
      ]);
    });

    test('a busca do filtro tem limite de páginas e pode continuar', () async {
      final catalog = _Catalog([
        for (var i = 0; i < 40; i++) [_item('ACAO$i', 'Ações BR')],
      ]);
      final page = (await QueryExploreCatalog(catalog)(
        LatestMarketRead().start(),
        assetClass: _funds,
        query: '',
      )).dataOrNull!;
      expect(catalog.asked, hasLength(25));
      expect((page.status, page.next, page.page), ('continue', 'c26', 25));
    });

    test('as outras classes continuam em uma página por vez', () async {
      final catalog = _Catalog([
        [_item('IMOB11', 'FIIs')],
        [_item('IMOB12', 'FIIs')],
      ]);
      await QueryExploreCatalog(catalog)(
        LatestMarketRead().start(),
        assetClass: AssetClass.fiis,
        query: '',
      );
      expect(catalog.asked, [('fiis', 1, null)]);
    });
  });

  // 1F.5: vale até o titular decidir a regra por tipo de fundo.
  test('no imposto, a conferência trata a classe como FIIs', () {
    final fund = TaxFolder('Fundos Listados', 'TEST11', null);
    final fii = TaxFolder('FIIs', 'TEST11', null);
    expect(
      (fund.market, fund.units, fund.foreign),
      (fii.market, fii.units, fii.foreign),
    );
    expect(fund.market, isTrue);
  });

  group('Metas', () {
    late List<Object?> sent;
    Future<Map<AssetClass, double>> save(
      Map<AssetClass, double> targets,
      Map<String, double> reply,
    ) {
      sent = [];
      final dio = Dio();
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            sent.add((request.data as Map)['classTargets']);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'updated': true,
                  'targetRevision': 8,
                  'classTargets': reply,
                },
              ),
            );
          },
        ),
      );
      return PortfolioApiDataSourceImpl(dio)
          .updateClassTargets(targets, 'u', 7);
    }

    final others = {
      for (final c in AssetClass.values)
        if (c != _funds) c.label: c == AssetClass.fiis ? 100.0 : 0.0,
    };

    test(
      'zerada, a classe não vai no pedido nem é exigida na resposta',
      () async {
        final result = await save({
          for (final c in AssetClass.values) c: c == AssetClass.fiis ? 100 : 0,
        }, others);
        expect((sent.single! as Map).keys, isNot(contains('Fundos Listados')));
        expect(result[_funds], 0);
        expect(result, hasLength(AssetClass.values.length));
      },
    );

    test('com meta, a classe vai e volta', () async {
      final result = await save(
        {AssetClass.fiis: 60, _funds: 40},
        {...others, 'FIIs': 60, 'Fundos Listados': 40},
      );
      expect((sent.single! as Map)['Fundos Listados'], 40);
      expect(result[_funds], 40);
    });

    test('a falta de outra classe continua sendo erro', () async {
      await expectLater(
        save({AssetClass.fiis: 100}, {...others}..remove('Cripto')),
        throwsFormatException,
      );
    });
  });

  test('cor com contraste de texto e distinta de FIIs e ETFs', () {
    for (final c in [CntColors.dark, CntColors.light]) {
      final own = c.assetClass['Fundos Listados']!.toARGB32();
      expect(
        contrast(own, c.card.toARGB32()),
        greaterThanOrEqualTo(textContrast),
      );
      for (final other in ['FIIs', 'ETFs']) {
        for (final vision in Vision.values) {
          expect(
            distance(own, c.assetClassColor(other).toARGB32(), vision),
            greaterThanOrEqualTo(dataDistance),
          );
        }
      }
    }
    final dash = CntChartTheme.classDash['Fundos Listados'];
    expect(dash, isNotNull);
    expect(
      CntChartTheme.classDash.values.map((d) => '$d').toSet(),
      hasLength(CntChartTheme.classDash.length),
    );
    final pattern = CntChartTheme.classPattern['Fundos Listados'];
    expect(
      CntChartTheme.classPattern.values.where((p) => p == pattern),
      hasLength(1),
    );
  });
}
