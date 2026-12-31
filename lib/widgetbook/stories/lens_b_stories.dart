import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dividend_ladder.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_magic_number.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_payout_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_small_multiples.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_valuation_strip.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

Widget _card(Widget child) => CntCardSurface(child: child);

final _origin = CntOrigin(
  status: CntOriginStatus.current,
  source: 'CVM, demonstrações do 3º trimestre',
  period: 'Até 30/09/2026',
  published: DateTime(2026, 11, 12),
);
const _collected = CntFreshness.delayed('Coletado em 26/12/2026');

const _dividends = [
  CntDividendYear(2021, 1.02),
  CntDividendYear(2022, 1.18),
  CntDividendYear(2023, 1.09),
  CntDividendYear(2024, 1.31),
  CntDividendYear(2025, 1.42),
  CntDividendYear(2026, .96, expected: .52, open: true),
];

const _bn = 1e9;

/// Uma empresa fictícia.
final _years = [
  for (final (i, (revenue, profit, ebitda, equity, debt, cash)) in const [
    (41.2, 3.1, 8.9, 28.4, 12.1, 2.2),
    (44.8, 3.6, 10.1, 30.2, 11.4, 2.9),
    (47.1, -1.4, 6.2, 27.9, 15.8, -1.1),
    (52.6, 2.8, 10.6, 29.6, 14.2, 1.8),
    (58.3, 5.1, 14.3, 33.0, 9.6, 4.4),
    (56.9, 4.7, 13.1, 35.8, 6.1, 5.0),
    (64.0, 6.2, 16.4, 39.1, 2.3, 6.3),
    (71.5, 7.0, 18.9, 43.2, -1.9, 7.1),
    (78.2, 7.4, 20.1, 47.7, -4.2, 6.8),
    (86.9, 8.6, 23.0, 52.4, -6.6, 8.2),
  ].indexed)
    CntBusinessYear(
      2016 + i,
      revenue: revenue * _bn,
      netIncome: profit * _bn,
      ebitda: ebitda * _bn,
      equity: equity * _bn,
      netDebt: debt * _bn,
      freeCashFlow: cash * _bn,
    ),
];

/// Sem 2019 e sem EBITDA nem dívida.
final _partial = [
  for (final year in _years)
    if (year.year != 2019)
      CntBusinessYear(
        year.year,
        revenue: year.revenue,
        netIncome: year.netIncome,
        equity: year.equity,
        freeCashFlow: year.freeCashFlow,
      ),
];

final lensBStories = <CatalogStory>[
  CatalogStory(
    'CntValuationStrip',
    StoryFamily.data,
    'Quanto custa a empresa ou o fundo, com a origem de cada número.\n'
        'Sem cor de bom ou ruim. Múltiplo negativo vira travessão com o motivo.',
    (_) => [
      (
        'Empresa',
        _card(
          CntValuationStrip(
            priceEarnings: 8.42,
            priceBook: 1.31,
            evEbitda: 5.17,
            dividendYieldPct: 6.84,
            marketCap: 72.4 * _bn,
            origin: _origin,
            freshness: _collected,
          ),
        ),
      ),
      (
        'Prejuízo, sem EV/EBITDA e valor estimado',
        _card(
          CntValuationStrip(
            priceEarnings: -3.2,
            priceBook: .74,
            evEbitda: null,
            dividendYieldPct: 0,
            marketCap: 940e6,
            origin: _origin,
            origins: const {
              CntTerm.valorMercado: CntOrigin(
                status: CntOriginStatus.estimated,
                reason: 'Ações em circulação do trimestre anterior.',
              ),
            },
          ),
        ),
      ),
      (
        'Sem a situação do dado e sem EV/EBITDA na fonte',
        _card(
          const CntValuationStrip(
            priceEarnings: 8.42,
            priceBook: .96,
            evEbitda: null,
            dividendYieldPct: 6.84,
            marketCap: null,
            without: {CntTerm.valorSobreEbitda},
            freshness: _collected,
          ),
        ),
      ),
      (
        'Fundo imobiliário',
        _card(
          CntValuationStrip.fund(
            priceBook: .96,
            vacancyPct: 5.4,
            ffoYieldPct: 9.1,
            dividendYieldPct: 8.7,
            origin: _origin,
            freshness: _collected,
          ),
        ),
      ),
      (
        'Fundo com a vacância do gestor e o DY de outra leitura',
        _card(
          const CntValuationStrip.fund(
            priceBook: .96,
            vacancyPct: 1.4,
            vacancyTerm: CntTerm.vacanciaFinanceira,
            ffoYieldPct: null,
            dividendYieldPct: 8.7,
            without: {CntTerm.rendimentoFfo},
            captions: {
              CntTerm.vacanciaFinanceira: 'Relatório do gestor',
              CntTerm.rendimento12m: 'Referência: nov/2026',
            },
            freshness: _collected,
          ),
        ),
      ),
      (
        'No celular',
        StoryPhone(
          _card(
            CntValuationStrip.fund(
              priceBook: .96,
              vacancyPct: null,
              ffoYieldPct: 9.1,
              dividendYieldPct: 8.7,
              origin: _origin,
            ),
          ),
        ),
      ),
      (
        'Carregando',
        _card(
          CntValuationStrip(
            priceEarnings: null,
            priceBook: null,
            evEbitda: null,
            dividendYieldPct: null,
            marketCap: null,
            origin: _origin,
            loading: true,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntDividendLadder',
    StoryFamily.charts,
    'Proventos por ação nos últimos cinco anos e quanto eles rendem.\n'
        'O ano corrente tem hachura no que falta receber e fica fora do crescimento.',
    (_) => [
      (
        'Na carteira, com o ano corrente',
        _card(
          const CntDividendLadder(
            years: _dividends,
            yieldPct: 6.84,
            costYieldPct: 9.12,
            freshness: _collected,
          ),
        ),
      ),
      (
        'Fora da carteira, com ano sem provento e ano sem dado',
        _card(
          const CntDividendLadder(
            years: [
              CntDividendYear(2021, .84),
              CntDividendYear(2022, 0),
              CntDividendYear(2024, .61),
              CntDividendYear(2025, .7),
            ],
            yieldPct: 3.1,
          ),
        ),
      ),
      (
        'Fundo, no celular',
        StoryPhone(
          _card(
            const CntDividendLadder(
              years: _dividends,
              yieldPct: 8.7,
              costYieldPct: 9.4,
              unit: 'cota',
            ),
          ),
        ),
      ),
      ('Sem dado', _card(const CntDividendLadder(years: [], yieldPct: null))),
      (
        'Carregando',
        _card(
          const CntDividendLadder(years: [], yieldPct: null, loading: true),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntPayoutBar',
    StoryFamily.data,
    'Quanto do lucro virou provento, em duas partes.\n'
        'Acima de 100%, a marca mostra onde o lucro acaba.',
    (_) => [
      (
        'Normal',
        _card(
          CntPayoutBar(
            dividendsPerShare: 1.42,
            earningsPerShare: 2.29,
            origin: _origin,
          ),
        ),
      ),
      (
        'Acima do lucro',
        _card(
          CntPayoutBar(
            dividendsPerShare: 2.84,
            earningsPerShare: 2.29,
            origin: _origin,
          ),
        ),
      ),
      (
        'Prejuízo',
        _card(
          CntPayoutBar(
            dividendsPerShare: .3,
            earningsPerShare: -1.1,
            origin: _origin,
          ),
        ),
      ),
      (
        'Sem dado',
        _card(
          const CntPayoutBar(dividendsPerShare: null, earningsPerShare: 2.29),
        ),
      ),
      (
        'Carregando',
        _card(
          const CntPayoutBar(
            dividendsPerShare: null,
            earningsPerShare: null,
            loading: true,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntSmallMultiples',
    StoryFamily.charts,
    'Seis medidas da empresa em dez anos, na mesma escala de tempo.\n'
        'O cursor de um quadro marca o mesmo ano nos seis.',
    (_) => [
      (
        'Dez anos',
        _card(CntSmallMultiples(years: _years, freshness: _collected)),
      ),
      (
        'Com lacuna e medidas indisponíveis',
        _card(CntSmallMultiples(years: _partial)),
      ),
      (
        'Seis quadros numa linha, em área larga',
        StoryStage(
          size: const Size(1600, 340),
          child: SingleChildScrollView(
            child: _card(CntSmallMultiples(years: _years)),
          ),
        ),
      ),
      ('No celular', StoryPhone(_card(CntSmallMultiples(years: _years)))),
      ('Sem dado', _card(const CntSmallMultiples(years: []))),
      ('Carregando', _card(const CntSmallMultiples(years: [], loading: true))),
    ],
  ),
  CatalogStory(
    'CntMagicNumber',
    StoryFamily.data,
    'Quantas cotas faltam para o rendimento de um mês comprar mais uma.\n'
        'A quantidade e a barra somem com os valores ocultos.',
    (_) => [
      (
        'Faltam cotas',
        _card(
          const CntMagicNumber(price: 160, dividendYield12m: 8.7, held: 92),
        ),
      ),
      (
        'Alcançado',
        _card(
          const CntMagicNumber(price: 9.8, dividendYield12m: 12, held: 340),
        ),
      ),
      (
        'Fora da carteira',
        _card(const CntMagicNumber(price: 104.2, dividendYield12m: 10.8)),
      ),
      (
        'Sem um ano de proventos',
        _card(
          const CntMagicNumber(
            price: 104.2,
            dividendYield12m: null,
            held: 20,
            monthsMissing: 4,
          ),
        ),
      ),
      (
        'Carregando',
        _card(
          const CntMagicNumber(
            price: null,
            dividendYield12m: null,
            loading: true,
          ),
        ),
      ),
    ],
  ),
];
