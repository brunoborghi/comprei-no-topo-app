part of 'security_raiox_pane.dart';

/// O que é o negócio, quanto custa e quanto paga.
class _BusinessView extends StatelessWidget {
  const _BusinessView(
    this.data, {
    required this.statements,
    required this.onDesiredYield,
  });

  final _RaioXData data;
  final CvmFinancialsBloc Function() statements;
  final ValueChanged<int> onDesiredYield;

  @override
  Widget build(BuildContext context) {
    final asset = data.asset, profile = asset.effectiveDisplayProfile;
    final isFii = profile.isFii;
    final reported = profile.profileKind == 'equities_br';
    final checklist = data.checklist;
    final analysis = [
      if (checklist != null) ...[
        _Checklist(checklist),
        context.watch<AssetAnalysisBuilder>()(asset: asset),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x6,
      children: [
        if (profile.hasMultiples)
          CntSectionCard(
            embedded: true,
            title: isFii ? 'Indicadores do fundo' : 'Quanto custa',
            child: _Cost(data, reported: reported),
          ),
        if (profile.hasValuation)
          CntSectionCard(
            embedded: true,
            title: 'Preço-teto',
            child: _PriceCeiling(data, onDesiredYield: onDesiredYield),
          ),
        if (profile.hasDividends) _Dividends(data),
        if (isFii) _MagicNumber(data),
        if (reported)
          CvmFinancialsSection(
            ticker: asset.ticker,
            bloc: statements(),
            beforeDocuments: analysis.isEmpty
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x6,
                    children: analysis,
                  ),
          )
        else ...[
          if (profile.hasMultiples && !isFii && !data.pending)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem histórico de resultados deste ativo',
            ),
          ...analysis,
        ],
      ],
    );
  }
}

/// A data da coleta e a fonte do perfil. Ele não diz a situação de cada número.
CntFreshness? _collected(DynamicAssetProfileEntity? market) => market == null
    ? null
    : CntFreshness.delayed(
        'Coletado em ${CntFormat.dateBr(market.fetchedAt)} · ${market.source}',
      );

class _Cost extends StatelessWidget {
  const _Cost(this.data, {required this.reported});

  final _RaioXData data;

  /// Os demonstrativos trazem o ROE, mais abaixo.
  final bool reported;

  @override
  Widget build(BuildContext context) {
    final asset = data.asset, market = data.market;
    final fundamentals = market?.fundamentals;
    final dy = data.profile.assessment.dy, loading = data.pending;
    final volume = fundamentals?.sessionVolumeUnits, roe = fundamentals?.roePct;
    final cap = fundamentals?.valorMercadoBi;
    // O perfil não traz EV/EBITDA, vacância nem rendimento do FFO.
    final strip = asset.effectiveDisplayProfile.isFii
        ? CntValuationStrip.fund(
            priceBook: fundamentals?.pvp,
            vacancyPct: null,
            ffoYieldPct: null,
            dividendYieldPct: dy,
            without: const {CntTerm.vacancia, CntTerm.rendimentoFfo},
            freshness: _collected(market),
            loading: loading,
          )
        : CntValuationStrip(
            priceEarnings: fundamentals?.pl,
            priceBook: fundamentals?.pvp,
            evEbitda: null,
            dividendYieldPct: dy,
            marketCap: cap == null || cap <= 0 ? null : cap * 1e9,
            loss: fundamentals?.pl == null && (fundamentals?.lpa ?? 0) < 0,
            currency: _currencyOf(asset),
            without: const {CntTerm.valorSobreEbitda},
            freshness: _collected(market),
            loading: loading,
          );
    final more = [
      if (roe != null)
        CntKeyValue(
          label: reported ? 'ROE do perfil de mercado' : 'ROE',
          value: Text(CntFormat.percent(roe, decimals: 1)),
        ),
      if (volume != null)
        CntKeyValue(
          label: 'Volume da sessão (un.)',
          value: Text(CntFormat.decimal(volume, decimals: 0)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        strip,
        if (more.isNotEmpty) CntKeyValueList(children: more),
      ],
    );
  }
}

/// Quanto o ativo paga por ação ou cota, e quanto isso rende.
class _Dividends extends StatelessWidget {
  const _Dividends(this.data);

  final _RaioXData data;

  @override
  Widget build(BuildContext context) {
    final asset = data.asset, market = data.market;
    final profile = asset.effectiveDisplayProfile;
    final years = market == null
        ? const <CntDividendYear>[]
        : provenDividendYears(market, today: DateTime.now());
    final unproven =
        years.isEmpty && (market?.annualDps5y.any((v) => v > 0) ?? false);
    final note = years.isNotEmpty
        ? 'Cada ano soma os proventos pela data ex.'
        : unproven
        ? 'A fonte manda os totais anuais sem dizer de que ano são. Por isso o '
              'gráfico por ano não aparece.'
        : null;
    return CntSectionCard(
      embedded: true,
      title: 'Quanto paga',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntDividendLadder(
            years: years,
            yieldPct: data.profile.assessment.dy,
            costYieldPct: data.marketOnly ? null : asset.yoc12m,
            unit: profile.isFii || profile.isEtf ? 'cota' : 'ação',
            currency: _currencyOf(asset),
            freshness: _collected(market),
            loading: data.pending,
          ),
          if (note != null && !data.pending)
            Text(
              note,
              style: context.cntText.caption.copyWith(
                color: context.cnt.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _MagicNumber extends StatelessWidget {
  const _MagicNumber(this.data);

  final _RaioXData data;

  @override
  Widget build(BuildContext context) {
    final market = data.market;
    return CntSectionCard(
      embedded: true,
      title: 'Número mágico',
      child: CntMagicNumber(
        price: data.profile.assessment.price,
        dividendYield12m: data.profile.assessment.dy,
        held: data.marketOnly ? null : data.asset.quantity,
        monthsMissing: market == null
            ? 0
            : dividendMonthsMissing(market, today: DateTime.now()) ?? 0,
        loading: data.pending,
      ),
    );
  }
}
