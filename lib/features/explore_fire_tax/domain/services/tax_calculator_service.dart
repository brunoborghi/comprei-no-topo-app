import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

final class MonthlyTaxSummary extends Equatable {
  const MonthlyTaxSummary({
    required this.monthKey,
    required this.assetClass,
    required this.grossSalesBrl,
    required this.realizedProfitBrl,
    required this.compensatedLossBrl,
    required this.taxableBaseBrl,
    required this.taxRatePct,
    required this.darfDueBrl,
    required this.statusLabel,
  });

  /// `YYYY-MM`
  final String monthKey;
  final AssetClass assetClass;
  final double grossSalesBrl;
  final double realizedProfitBrl;
  final double compensatedLossBrl;
  final double taxableBaseBrl;
  final double taxRatePct;
  final double darfDueBrl;

  /// `'Isento'`, `'DARF a pagar'`, `'Prejuízo acumulado'`, `'Compensado'`
  final String statusLabel;

  @override
  List<Object?> get props => [
        monthKey,
        assetClass,
        grossSalesBrl,
        realizedProfitBrl,
        compensatedLossBrl,
        taxableBaseBrl,
        taxRatePct,
        darfDueBrl,
        statusLabel,
      ];
}

final class BensEDireitosEntry extends Equatable {
  const BensEDireitosEntry({
    required this.ticker,
    required this.name,
    required this.assetClass,
    required this.quantity,
    required this.avgPrice,
    required this.totalCostBrl,
    required this.grupoCodigo,
    required this.localizacao,
    required this.discriminacao,
    this.avgPtax,
  });

  final String ticker;
  final String name;
  final AssetClass assetClass;
  final double quantity;
  final double avgPrice;
  final double totalCostBrl;
  final String grupoCodigo;
  final String localizacao;
  final String discriminacao;
  final double? avgPtax;

  @override
  List<Object?> get props => [
        ticker,
        name,
        assetClass,
        quantity,
        avgPrice,
        totalCostBrl,
        grupoCodigo,
        localizacao,
        discriminacao,
        avgPtax,
      ];
}

final class TaxReportResult extends Equatable {
  const TaxReportResult({
    required this.monthlyRows,
    required this.totalDarfYearBrl,
    required this.accumulatedLossByClass,
    required this.bensEDireitos,
  });

  final List<MonthlyTaxSummary> monthlyRows;
  final double totalDarfYearBrl;
  final Map<AssetClass, double> accumulatedLossByClass;
  final List<BensEDireitosEntry> bensEDireitos;

  @override
  List<Object?> get props => [
        monthlyRows,
        totalDarfYearBrl,
        accumulatedLossByClass,
        bensEDireitos,
      ];
}

/// Pure Dart Brazilian Tax & DARF Calculator per
/// `openspec/specs/explore-fire-and-tax/spec.md`.
///
/// Rules implemented:
/// - `Ações BR` swing trade: monthly gross sales <= R$ 20.000,00 -> `Isento` (DARF R$ 0,00).
/// - `Ações BR` swing trade (> R$ 20k): 15% over taxable profit after loss compensation.
/// - `FIIs`: 20% over taxable profit after loss compensation (no R$ 20k exemption).
/// - `Stocks EUA`: 15% over realized gain after loss compensation.
/// - Average cost is replayed from the full transaction history, including prior years.
final class TaxCalculatorService {
  const TaxCalculatorService();

  static const double brStocksExemptionLimitBrl = 20000.0;

  TaxReportResult compute({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    Map<String, double> costBasisOverrideByTicker = const {},
    int? year,
  }) {
    final cutoff = year == null ? null : '$year-12-31';
    final assetsByTicker = <String, PortfolioAssetEntity>{
      for (final asset in assets) asset.ticker.toUpperCase(): asset,
    };
    final positions = <String, _TaxPosition>{};
    final ordered = [...transactions]..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        if (byDate != 0) return byDate;
        return a.createdAt.compareTo(b.createdAt);
      });

    final saleLots = <_RealizedSale>[];
    for (final tx in ordered) {
      if (cutoff != null && tx.date.compareTo(cutoff) > 0) continue;
      final ticker = (tx.ticker ?? '').trim().toUpperCase();
      if (ticker.isEmpty) continue;
      final position = positions.putIfAbsent(ticker, _TaxPosition.new);
      _applyCorporateEvent(position, tx);
      if (tx.type == TransactionType.compra || tx.type == TransactionType.aporte) {
        _applyBuy(position, tx);
        continue;
      }
      if (tx.type != TransactionType.venda) continue;

      final qty = tx.quantity ?? 0.0;
      final proceeds = tx.totalBrl - tx.feesBrl;
      final cost = _saleCostBrl(
        position: position,
        qty: qty,
        sale: tx,
        asset: assetsByTicker[ticker],
        overrideCost: costBasisOverrideByTicker[ticker],
      );
      if (qty > 0 && position.qty > 0) {
        final ratio = (qty / position.qty).clamp(0.0, 1.0);
        position.costBrl *= (1 - ratio);
        position.nativeCost *= (1 - ratio);
        position.qty -= qty;
        if (position.qty < 1e-9) {
          position.qty = 0;
          position.costBrl = 0;
          position.nativeCost = 0;
          position.buyLots.clear();
        }
      }
      final inSelectedYear =
          year == null || tx.date.startsWith('$year');
      if (!inSelectedYear) {
        saleLots.add(
          _RealizedSale(
            monthKey: tx.date.length >= 7 ? tx.date.substring(0, 7) : tx.date,
            assetClass: tx.assetClass,
            grossSalesBrl: tx.totalBrl,
            realizedProfitBrl: proceeds - cost,
            selectedYear: false,
          ),
        );
        continue;
      }
      saleLots.add(
        _RealizedSale(
          monthKey: tx.date.length >= 7 ? tx.date.substring(0, 7) : tx.date,
          assetClass: tx.assetClass,
          grossSalesBrl: tx.totalBrl,
          realizedProfitBrl: proceeds - cost,
          selectedYear: true,
        ),
      );
    }

    final grouped = <String, _MonthBucket>{};
    final bucketOrder = <String>[];
    for (final sale in saleLots) {
      final key = '${sale.monthKey}_${sale.assetClass.label}';
      final bucket = grouped.putIfAbsent(key, () {
        bucketOrder.add(key);
        return _MonthBucket(
          monthKey: sale.monthKey,
          assetClass: sale.assetClass,
        );
      });
      bucket.grossSalesBrl += sale.grossSalesBrl;
      bucket.profitBrl += sale.realizedProfitBrl;
      if (sale.selectedYear) bucket.hasSelectedYearSale = true;
    }

    final lossPool = <AssetClass, double>{};
    final rows = <MonthlyTaxSummary>[];
    var totalDarf = 0.0;

    for (final key in bucketOrder) {
      final bucket = grouped[key]!;
      final assetClass = bucket.assetClass;
      final profit = bucket.profitBrl;
      final ratePct = _taxRatePct(assetClass);

      if (profit < 0) {
        lossPool[assetClass] = (lossPool[assetClass] ?? 0.0) + (-profit);
        if (!bucket.hasSelectedYearSale) continue;
        rows.add(
          MonthlyTaxSummary(
            monthKey: bucket.monthKey,
            assetClass: assetClass,
            grossSalesBrl: bucket.grossSalesBrl,
            realizedProfitBrl: profit,
            compensatedLossBrl: 0.0,
            taxableBaseBrl: 0.0,
            taxRatePct: ratePct,
            darfDueBrl: 0.0,
            statusLabel: 'Prejuízo acumulado',
          ),
        );
        continue;
      }

      if (assetClass == AssetClass.acoesBr &&
          bucket.grossSalesBrl <= brStocksExemptionLimitBrl) {
        if (!bucket.hasSelectedYearSale) continue;
        rows.add(
          MonthlyTaxSummary(
            monthKey: bucket.monthKey,
            assetClass: assetClass,
            grossSalesBrl: bucket.grossSalesBrl,
            realizedProfitBrl: profit,
            compensatedLossBrl: 0.0,
            taxableBaseBrl: 0.0,
            taxRatePct: 0.0,
            darfDueBrl: 0.0,
            statusLabel: 'Isento',
          ),
        );
        continue;
      }

      final availableLoss = lossPool[assetClass] ?? 0.0;
      final compensated = availableLoss >= profit ? profit : availableLoss;
      lossPool[assetClass] = availableLoss - compensated;
      if (!bucket.hasSelectedYearSale) continue;

      final taxableBase = profit - compensated;
      final darf = taxableBase > 0 ? taxableBase * (ratePct / 100.0) : 0.0;
      totalDarf += darf;
      rows.add(
        MonthlyTaxSummary(
          monthKey: bucket.monthKey,
          assetClass: assetClass,
          grossSalesBrl: bucket.grossSalesBrl,
          realizedProfitBrl: profit,
          compensatedLossBrl: compensated,
          taxableBaseBrl: taxableBase,
          taxRatePct: ratePct,
          darfDueBrl: darf,
          statusLabel: darf > 0 ? 'DARF a pagar' : 'Compensado',
        ),
      );
    }

    return TaxReportResult(
      monthlyRows: rows.reversed.toList(growable: false),
      totalDarfYearBrl: totalDarf,
      accumulatedLossByClass: lossPool,
      bensEDireitos: _bensFromPositions(
        positions: positions,
        assetsByTicker: assetsByTicker,
        assets: assets,
        year: year,
      ),
    );
  }

  void _applyBuy(_TaxPosition position, PortfolioTransactionEntity tx) {
    final qty = tx.quantity ?? 0.0;
    if (qty <= 0) return;
    final cost = tx.totalBrl + tx.feesBrl;
    position.qty += qty;
    position.costBrl += cost;
    final nativeUnit = tx.unitPrice ?? 0.0;
    if (nativeUnit > 0) {
      position.nativeCost += qty * nativeUnit;
    }
    final ptax = _needsPtax(tx) ? _impliedPtax(tx) : null;
    position.buyLots.add(
      _BuyLot(
        date: tx.date,
        quantity: qty,
        nativeUnitPrice: nativeUnit,
        costBrl: cost,
        ptax: ptax,
      ),
    );
  }

  void _applyCorporateEvent(_TaxPosition position, PortfolioTransactionEntity tx) {
    if (!tx.type.isCorporateEvent || position.qty <= 0) return;
    final factor = tx.eventFactor ?? 0;
    if (tx.type == TransactionType.desdobramento && factor > 0) {
      position.qty *= factor;
      position.nativeCost *= factor;
    } else if (tx.type == TransactionType.grupamento && factor > 0) {
      position.qty /= factor;
      position.nativeCost /= factor;
    } else if (tx.type == TransactionType.bonificacao) {
      final bonusQty = tx.quantity ?? 0;
      if (bonusQty > 0) position.qty += bonusQty;
    }
  }

  double _saleCostBrl({
    required _TaxPosition position,
    required double qty,
    required PortfolioTransactionEntity sale,
    required PortfolioAssetEntity? asset,
    required double? overrideCost,
  }) {
    if (qty > 0 && position.qty > 0 && position.costBrl > 0) {
      final avg = position.costBrl / position.qty;
      return qty * avg;
    }
    if (overrideCost != null && qty > 0) return qty * overrideCost;
    if (asset != null && qty > 0 && asset.avgPrice > 0) {
      return qty * asset.avgPrice * (asset.fxRate <= 0 ? 1 : asset.fxRate);
    }
    final unit = sale.unitPrice ?? 0;
    if (qty > 0 && unit > 0) return qty * unit;
    return sale.totalBrl;
  }

  bool _needsPtax(PortfolioTransactionEntity tx) {
    return tx.currency == CurrencyCode.usd ||
        tx.assetClass == AssetClass.stocksEua;
  }

  double? _impliedPtax(PortfolioTransactionEntity tx) {
    final qty = tx.quantity ?? 0;
    final unit = tx.unitPrice ?? 0;
    if (qty <= 0 || unit <= 0 || tx.totalBrl <= 0) return null;
    final native = qty * unit;
    if (native <= 0) return null;
    final ptax = tx.totalBrl / native;
    if (ptax < 1.5 || ptax > 20) return null;
    return ptax;
  }

  List<BensEDireitosEntry> _bensFromPositions({
    required Map<String, _TaxPosition> positions,
    required Map<String, PortfolioAssetEntity> assetsByTicker,
    required List<PortfolioAssetEntity> assets,
    required int? year,
  }) {
    final entries = <BensEDireitosEntry>[];
    final seen = <String>{};
    for (final entry in positions.entries) {
      if (entry.value.qty <= 0) continue;
      seen.add(entry.key);
      final asset = assetsByTicker[entry.key];
      entries.add(
        _buildBem(
          ticker: entry.key,
          name: asset?.name ?? entry.key,
          assetClass: asset?.assetClass ?? AssetClass.acoesBr,
          quantity: entry.value.qty,
          totalCostBrl: entry.value.costBrl,
          nativeCost: entry.value.nativeCost,
          buyLots: entry.value.buyLots,
          currency: asset?.currency ?? CurrencyCode.brl,
        ),
      );
    }

    final allowCurrentHoldings =
        year == null || year == DateTime.now().year;
    if (entries.isEmpty && allowCurrentHoldings) {
      for (final asset in assets) {
        if (asset.quantity <= 0) continue;
        entries.add(
          _buildBem(
            ticker: asset.ticker.toUpperCase(),
            name: asset.name,
            assetClass: asset.assetClass,
            quantity: asset.quantity,
            totalCostBrl: asset.investedBrl,
            nativeCost: asset.quantity * asset.avgPrice,
            buyLots: const [],
            currency: asset.currency,
          ),
        );
      }
    } else if (allowCurrentHoldings) {
      for (final asset in assets) {
        final ticker = asset.ticker.toUpperCase();
        if (seen.contains(ticker) || asset.quantity <= 0) continue;
        if (positions.containsKey(ticker)) continue;
        entries.add(
          _buildBem(
            ticker: ticker,
            name: asset.name,
            assetClass: asset.assetClass,
            quantity: asset.quantity,
            totalCostBrl: asset.investedBrl,
            nativeCost: asset.quantity * asset.avgPrice,
            buyLots: const [],
            currency: asset.currency,
          ),
        );
      }
    }

    entries.sort((a, b) => b.totalCostBrl.compareTo(a.totalCostBrl));
    return entries;
  }

  BensEDireitosEntry _buildBem({
    required String ticker,
    required String name,
    required AssetClass assetClass,
    required double quantity,
    required double totalCostBrl,
    required double nativeCost,
    required List<_BuyLot> buyLots,
    required CurrencyCode currency,
  }) {
    final foreign = currency == CurrencyCode.usd ||
        assetClass == AssetClass.stocksEua;
    final avgPrice = quantity > 0 ? nativeCost / quantity : 0.0;
    final avgCostBrl = quantity > 0 ? totalCostBrl / quantity : 0.0;
    final classification = _classifyBem(assetClass, ticker, name);
    final avgPtax = foreign
        ? _averagePtax(buyLots, totalCostBrl, nativeCost, CurrencyCode.usd)
        : null;
    final showUsd = foreign && avgPtax != null && avgPrice > 0;
    final displayCurrency = showUsd ? CurrencyCode.usd : CurrencyCode.brl;
    final unitPrice = showUsd ? avgPrice : avgCostBrl;
    return BensEDireitosEntry(
      ticker: ticker,
      name: name,
      assetClass: assetClass,
      quantity: quantity,
      avgPrice: unitPrice,
      totalCostBrl: totalCostBrl,
      grupoCodigo: classification.grupoCodigo,
      localizacao: classification.localizacao,
      avgPtax: avgPtax,
      discriminacao: _discriminacao(
        ticker: ticker,
        name: name,
        quantity: quantity,
        avgPrice: unitPrice,
        totalCostBrl: totalCostBrl,
        currency: displayCurrency,
        classification: classification,
        avgPtax: avgPtax,
        buyLots: buyLots,
      ),
    );
  }

  double? _averagePtax(
    List<_BuyLot> buyLots,
    double totalCostBrl,
    double nativeCost,
    CurrencyCode currency,
  ) {
    if (currency != CurrencyCode.usd) return null;
    final weighted = buyLots.where((lot) => lot.ptax != null).toList();
    if (weighted.isNotEmpty) {
      final native = weighted.fold<double>(
        0,
        (sum, lot) => sum + lot.quantity * lot.nativeUnitPrice,
      );
      final converted = weighted.fold<double>(
        0,
        (sum, lot) => sum + lot.quantity * lot.nativeUnitPrice * lot.ptax!,
      );
      if (native > 0) return converted / native;
    }
    if (nativeCost > 0 && totalCostBrl > 0) {
      final ptax = totalCostBrl / nativeCost;
      if (ptax >= 1.5 && ptax <= 20) return ptax;
    }
    return null;
  }

  _BemClass _classifyBem(AssetClass assetClass, String ticker, String name) {
    final haystack = '${ticker.toUpperCase()} ${name.toUpperCase()}';
    final isEtf = haystack.contains('ETF') || haystack.contains('FUNDO DE ÍNDICE');
    return switch (assetClass) {
      AssetClass.acoesBr => isEtf
          ? const _BemClass(
              grupoCodigo: '07/06',
              localizacao: '105 - Brasil',
              officialLabel:
                  'Fundos de Índice de Mercado (ETF) de renda variável negociados em bolsa no Brasil',
              unitLabel: 'cotas',
            )
          : const _BemClass(
              grupoCodigo: '03/01',
              localizacao: '105 - Brasil',
              officialLabel: 'Ações (inclusive as listadas em bolsa)',
              unitLabel: 'ações',
            ),
      AssetClass.fiis => haystack.contains('FIAGRO')
          ? const _BemClass(
              grupoCodigo: '07/02',
              localizacao: '105 - Brasil',
              officialLabel:
                  'Fundos de Investimento nas Cadeias Produtivas Agroindustriais (Fiagro)',
              unitLabel: 'cotas',
            )
          : const _BemClass(
              grupoCodigo: '07/03',
              localizacao: '105 - Brasil',
              officialLabel: 'Fundo de Investimento Imobiliário (FII)',
              unitLabel: 'cotas',
            ),
      AssetClass.bdrs => const _BemClass(
          grupoCodigo: '04/04',
          localizacao: '105 - Brasil',
          officialLabel:
              'Ativos negociados em bolsa no Brasil (BDR)',
          unitLabel: 'BDRs',
        ),
      AssetClass.stocksEua => _BemClass(
          grupoCodigo: isEtf ? '07/99' : '03/01',
          localizacao: '249 - Estados Unidos',
          officialLabel: isEtf
              ? 'Outros fundos de investimento no exterior'
              : 'Ações (inclusive as listadas em bolsa)',
          unitLabel: isEtf ? 'cotas' : 'ações',
        ),
      AssetClass.cripto => _BemClass(
          grupoCodigo: ticker.toUpperCase() == 'BTC'
              ? '08/01'
              : _isStablecoin(ticker)
                  ? '08/03'
                  : '08/02',
          localizacao: '105 - Brasil',
          officialLabel: ticker.toUpperCase() == 'BTC'
              ? 'Bitcoin (BTC)'
              : _isStablecoin(ticker)
                  ? 'Stablecoin'
                  : 'Outras criptomoedas (altcoins)',
          unitLabel: 'unidades',
        ),
      AssetClass.tesouro => const _BemClass(
          grupoCodigo: '04/02',
          localizacao: '105 - Brasil',
          officialLabel:
              'Títulos públicos e privados sujeitos à tributação (Tesouro Direto)',
          unitLabel: 'títulos',
        ),
      AssetClass.rendaFixa => _BemClass(
          grupoCodigo: _isTaxExemptFixedIncome(haystack) ? '04/03' : '04/02',
          localizacao: '105 - Brasil',
          officialLabel: _isTaxExemptFixedIncome(haystack)
              ? 'Títulos isentos de tributação (LCI, LCA, CRI, CRA e outros)'
              : 'Títulos públicos e privados sujeitos à tributação (CDB, RDB e outros)',
          unitLabel: 'títulos',
        ),
      AssetClass.previdenciaOutros => _BemClass(
          grupoCodigo: haystack.contains('VGBL') ? '99/06' : '99/99',
          localizacao: '105 - Brasil',
          officialLabel: haystack.contains('VGBL')
              ? 'VGBL - Vida Gerador de Benefício Livre'
              : haystack.contains('PGBL')
                  ? 'PGBL informado em Pagamentos Efetuados, não em Bens e Direitos'
                  : 'Outros bens e direitos',
          unitLabel: 'cotas',
        ),
    };
  }

  bool _isStablecoin(String ticker) {
    const stables = {'USDT', 'USDC', 'DAI', 'BUSD', 'TUSD', 'BRZ'};
    return stables.contains(ticker.toUpperCase());
  }

  bool _isTaxExemptFixedIncome(String haystack) {
    return haystack.contains('LCI') ||
        haystack.contains('LCA') ||
        haystack.contains('CRI') ||
        haystack.contains('CRA') ||
        haystack.contains('LIG');
  }

  String _discriminacao({
    required String ticker,
    required String name,
    required double quantity,
    required double avgPrice,
    required double totalCostBrl,
    required CurrencyCode currency,
    required _BemClass classification,
    required double? avgPtax,
    required List<_BuyLot> buyLots,
  }) {
    final qtyLabel = _qtyLabel(quantity);
    final costBrl = _brl(totalCostBrl);
    final buffer = StringBuffer()
      ..write('Grupo/Código ${classification.grupoCodigo} — ${classification.officialLabel}. ')
      ..write('Localização: ${classification.localizacao}. ')
      ..write('$qtyLabel ${classification.unitLabel} de $ticker ($name). ');

    if (currency == CurrencyCode.usd && avgPtax != null) {
      buffer.write('Preço médio de aquisição: US\$ ${_num(avgPrice)}. ');
      buffer.write(
        'Custo convertido para reais pela PTAX de venda do Banco Central na data de cada aquisição',
      );
      final dated = buyLots.where((lot) => lot.ptax != null).toList();
      if (dated.isNotEmpty) {
        buffer.write(': ');
        buffer.write(
          dated
              .map(
                (lot) =>
                    '${_dateBr(lot.date)} — ${_qtyLabel(lot.quantity)} a US\$ ${_num(lot.nativeUnitPrice)}, PTAX ${_num(lot.ptax!, decimals: 4)}, custo ${_brl(lot.costBrl)}',
              )
              .join('; '),
        );
      } else {
        buffer.write(' (PTAX média ${_num(avgPtax, decimals: 4)})');
      }
      buffer.write('. ');
    } else if (classification.localizacao.contains('Estados Unidos')) {
      buffer.write(
        'Preço médio de aquisição em reais: R\$ ${_num(avgPrice)}. O custo de cada aquisição deve ser convertido pela PTAX de venda do Banco Central na data da compra. ',
      );
    } else {
      buffer.write('Preço médio de aquisição: R\$ ${_num(avgPrice)}. ');
    }

    buffer.write(
      'Custo total de aquisição: $costBrl. Situação informada pelo custo de aquisição, sem atualização a valor de mercado.',
    );
    return buffer.toString();
  }

  String _qtyLabel(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toStringAsFixed(0);
    }
    return quantity.toStringAsFixed(4).replaceAll('.', ',');
  }

  String _num(double value, {int decimals = 2}) {
    return value.toStringAsFixed(decimals).replaceAll('.', ',');
  }

  String _brl(double value) => 'R\$ ${_num(value)}';

  String _dateBr(String iso) {
    if (iso.length < 10) return iso;
    return '${iso.substring(8, 10)}/${iso.substring(5, 7)}/${iso.substring(0, 4)}';
  }

  double _taxRatePct(AssetClass assetClass) => switch (assetClass) {
        AssetClass.fiis => 20.0,
        AssetClass.acoesBr => 15.0,
        AssetClass.bdrs => 15.0,
        AssetClass.stocksEua => 15.0,
        AssetClass.cripto => 15.0,
        AssetClass.tesouro => 15.0,
        AssetClass.rendaFixa => 15.0,
        AssetClass.previdenciaOutros => 10.0,
      };
}

class ComputeTaxReportUseCase {
  const ComputeTaxReportUseCase(this._service);

  final TaxCalculatorService _service;

  TaxReportResult call({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    Map<String, double> costBasisOverrideByTicker = const {},
    int? year,
  }) {
    return _service.compute(
      assets: assets,
      transactions: transactions,
      costBasisOverrideByTicker: costBasisOverrideByTicker,
      year: year,
    );
  }
}

final class _TaxPosition {
  double qty = 0;
  double costBrl = 0;
  double nativeCost = 0;
  final List<_BuyLot> buyLots = [];
}

final class _BuyLot {
  const _BuyLot({
    required this.date,
    required this.quantity,
    required this.nativeUnitPrice,
    required this.costBrl,
    required this.ptax,
  });

  final String date;
  final double quantity;
  final double nativeUnitPrice;
  final double costBrl;
  final double? ptax;
}

final class _RealizedSale {
  const _RealizedSale({
    required this.monthKey,
    required this.assetClass,
    required this.grossSalesBrl,
    required this.realizedProfitBrl,
    required this.selectedYear,
  });

  final String monthKey;
  final AssetClass assetClass;
  final double grossSalesBrl;
  final double realizedProfitBrl;
  final bool selectedYear;
}

final class _MonthBucket {
  _MonthBucket({required this.monthKey, required this.assetClass});

  final String monthKey;
  final AssetClass assetClass;
  double grossSalesBrl = 0;
  double profitBrl = 0;
  bool hasSelectedYearSale = false;
}

final class _BemClass {
  const _BemClass({
    required this.grupoCodigo,
    required this.localizacao,
    required this.officialLabel,
    required this.unitLabel,
  });

  final String grupoCodigo;
  final String localizacao;
  final String officialLabel;
  final String unitLabel;
}
