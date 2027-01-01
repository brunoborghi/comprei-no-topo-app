part of 'security_raiox_pane.dart';

/// O bloco da tese. Nulo fora da carteira, e no catálogo e nos testes sem a
/// composição do app.
Widget? _thesisOf(BuildContext context, _RaioXData data) => data.marketOnly
    ? null
    : context.watch<AssetInsightBuilders?>()?.thesis(
        context,
        asset: data.asset,
      );

/// O que é o negócio, quanto custa e quanto paga.
class _BusinessView extends StatelessWidget {
  const _BusinessView(
    this._data, {
    required this.statements,
    required this.onDesiredYield,
  });

  final _RaioXData _data;
  final CvmFinancialsBloc Function() statements;
  final ValueChanged<double> onDesiredYield;

  @override
  Widget build(BuildContext context) {
    final asset = _data.asset, profile = asset.effectiveDisplayProfile;
    final isFii = profile.isFii;
    // Nulo fora de FII e com os fundamentos desligados.
    final fund = isFii ? context.watch<FiiInsightBloc?>()?.state : null;
    final data = fund == null
        ? _data
        : _data.withFund(fund.data, pending: fund.loading);
    final reported = _isB3Stock(asset);
    final checklist = data.checklist;
    final thesis = _thesisOf(context, data);
    final earningsNote = reported
        ? context.watch<AssetInsightBuilders?>()?.earningsNote(
            context,
            asset: asset,
          )
        : null;
    final analysis = [
      if (checklist != null) ...[
        _Checklist(checklist),
        if (context.settings.aiEnabled)
          context.watch<AssetAnalysisBuilder>()(asset: asset),
      ],
    ];
    if (!profile.hasMultiples &&
        !profile.hasValuation &&
        !profile.hasDividends &&
        !isFii &&
        !reported &&
        analysis.isEmpty) {
      const empty = CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Sem fundamentos deste ativo',
        message:
            'Este tipo de ativo não tem múltiplos, proventos nem '
            'demonstrativos a mostrar.',
      );
      return thesis == null
          ? empty
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x6,
              children: [thesis, empty],
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x6,
      children: [
        if (profile.hasMultiples)
          CntSectionCard(
            embedded: true,
            title: 'Valuation',
            child: data.failed
                ? const _ProfileFailure('os indicadores')
                : _Cost(data, reported: reported),
          ),
        ?thesis,
        if (isFii) ?fiiInsightSlot(asset.ticker),
        if (profile.hasValuation)
          CntSectionCard(
            embedded: true,
            title: 'Preço-teto',
            child: data.failed
                ? const _ProfileFailure('o preço-teto')
                : _PriceCeiling(data, onDesiredYield: onDesiredYield),
          ),
        if (profile.hasDividends) _Dividends(data),
        if (isFii) _MagicNumber(data),
        if (reported)
          CvmFinancialsSection(
            ticker: asset.ticker,
            bloc: statements(),
            dividends: data.market == null
                ? const []
                : provenDividendYears(data.market!, today: DateTime.now()),
            beforeDocuments: earningsNote == null && analysis.isEmpty
                ? null
                : _BeforeDocuments(
                    ticker: asset.ticker,
                    statements: statements(),
                    earningsNote: earningsNote,
                    analysis: analysis,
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
        if (reported) ?ownershipSlot(asset.ticker),
      ],
    );
  }
}

/// O último balanço e a análise. Sem demonstrativo na fonte não há balanço a
/// resumir: o bloco sai, e nada é pedido.
class _BeforeDocuments extends StatelessWidget {
  const _BeforeDocuments({
    required this.ticker,
    required this.statements,
    required this.earningsNote,
    required this.analysis,
  });

  final String ticker;
  final CvmFinancialsBloc statements;
  final Widget? earningsNote;
  final List<Widget> analysis;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CvmFinancialsBloc, CvmFinancialsState, bool>(
        bloc: statements,
        selector: (state) =>
            state.notFound &&
            state.ticker == CvmFinancialsBloc.normalize(ticker),
        builder: (context, missing) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x6,
          children: [if (!missing) ?earningsNote, ...analysis],
        ),
      );
}

/// O bloco que dependia do perfil. Não se passa por ausência de dado. A nova
/// tentativa é uma só, no aviso ou no preço do cabeçalho.
class _ProfileFailure extends StatelessWidget {
  const _ProfileFailure(this.subject);

  final String subject;

  @override
  Widget build(BuildContext context) => CntStateLayout(
    size: CntStateSize.inline,
    title: 'Não foi possível carregar $subject',
    icon: CntNoticeType.error.icon,
    tone: CntTone.negative,
  );
}

/// A data da coleta e a fonte. O perfil não diz a situação de cada número.
CntFreshness _collectedAt(DateTime at, String source) =>
    CntFreshness.delayed('Coletado em ${CntFormat.dateBr(at)} · $source');

CntFreshness? _collected(DynamicAssetProfileEntity? market) =>
    market == null ? null : _collectedAt(market.fetchedAt, market.source);

class _Cost extends StatelessWidget {
  const _Cost(this.data, {required this.reported});

  final _RaioXData data;

  /// Os demonstrativos trazem o ROE e o ROIC do exercício, mais abaixo.
  final bool reported;

  static const _terms = {
    FundamentalKey.pl: CntTerm.precoLucro,
    FundamentalKey.pvp: CntTerm.precoPatrimonio,
    FundamentalKey.evEbitda: CntTerm.valorSobreEbitda,
    FundamentalKey.dividendYieldPct: CntTerm.rendimento12m,
    FundamentalKey.ffoYieldPct: CntTerm.rendimentoFfo,
    FundamentalKey.vacancyPct: CntTerm.vacanciaFisica,
  };

  static const _managerReport = 'Relatório do gestor';

  static String _sourceName(String source) =>
      source == IndicatorOrigin.provider ? 'BRAPI' : source;

  CntKeyValue _rate(FundamentalKey key, CntTerm term, double? value) {
    final label = reported ? '${term.label} do perfil de mercado' : term.label;
    final shown = value == null
        ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
        : Text(CntFormat.percent(value, decimals: 1));
    final origin =
        data.originOf(key) ??
        (value != null
            ? null
            : CntOrigin(
                status: CntOriginStatus.unavailable,
                reason: readingReasonLabel('not_available'),
              ));
    return CntKeyValue(
      label: label,
      term: term,
      value: origin == null
          ? shown
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                shown,
                CntProvenance(origin, label: label),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = data.asset, market = data.market;
    final fundamentals = market?.fundamentals;
    final reading = data.indicators.data, loading = data.measuring;
    final isFii = asset.effectiveDisplayProfile.isFii;
    final volume = fundamentals?.sessionVolumeUnits;
    final cap = fundamentals?.valorMercadoBi;
    final pl = data.indicator(FundamentalKey.pl, fundamentals?.pl);
    final lpa = data.indicator(FundamentalKey.lpa, fundamentals?.lpa);
    final roe = data.indicator(FundamentalKey.roePct, fundamentals?.roePct);
    final ffo = data.indicator(FundamentalKey.ffoYieldPct, null);
    // Sem resposta, não se afirma que falta o dado.
    final answered = data.indicators.answered || data.indicators.loading;
    final valuation = data.valuation, fund = data.fund;
    final vacancy = valuation.vacancyPct;
    final financial = valuation.financialVacancy;
    final declared = valuation.yieldOrigin;
    // O que veio da leitura do fundo tem outra fonte e outra data.
    final borrowed = {
      if (valuation.vacancyFromFund)
        CntTerm.vacanciaFisica: fund?.vacancy?.referenceDate,
      if (valuation.yieldFromFund) CntTerm.rendimento12m: fund?.asOfDate,
    };
    final gap = isFii ? reading?.providerGap : null;
    final gapOrigin = gap == null
        ? null
        : CntOrigin(
            status: CntOriginStatus.unavailable,
            reason: readingReasonLabel(gap.code),
          );
    final pvp = data.indicator(FundamentalKey.pvp, fundamentals?.pvp);
    final origins = {
      if (gapOrigin != null) ...{
        if (pvp == null) CntTerm.precoPatrimonio: gapOrigin,
        // Sem imóveis, não há vacância a informar.
        if (vacancy == null && !(fund?.hasNoProperties ?? false))
          CntTerm.vacanciaFisica: gapOrigin,
        if (data.dividendYield == null) CntTerm.rendimento12m: gapOrigin,
      },
      if (declared != null)
        CntTerm.rendimento12m: CntOrigin(
          status: declared.stale
              ? CntOriginStatus.stale
              : CntOriginStatus.current,
          reason: declared.stale
              ? readingReasonLabel(ProviderGap.stale.code)
              : null,
          source: _sourceName(declared.source),
          period: switch (declared.referenceDate) {
            final at? => CntFormat.dateBr(at),
            null => null,
          },
          collected: declared.collectedAt,
        ),
      for (final MapEntry(:key, :value) in _terms.entries)
        value: ?data.originOf(key),
      if (financial != null)
        CntTerm.vacanciaFinanceira: CntOrigin(
          status: CntOriginStatus.current,
          source: financial.fromManager ? _managerReport : null,
          period: CntFormat.month(financial.referenceMonth),
          onOpenDocument: switch (financial.document) {
            final url? => () => openExternalArticle(context, url),
            null => null,
          },
          documentLabel: 'Abrir relatório',
        ),
      if (fund != null)
        for (final MapEntry(key: term, value: at) in borrowed.entries)
          term: CntOrigin(
            status: CntOriginStatus.current,
            source: _sourceName(fund.source),
            period: at == null ? null : CntFormat.month(at),
            collected: fund.fetchedAt,
          ),
    };
    final freshness = reading == null
        ? _collected(market)
        : _collectedAt(reading.collectedAt, reading.source);
    final strip = isFii
        ? CntValuationStrip.fund(
            priceBook: pvp,
            vacancyPct: vacancy,
            financialVacancyPct: financial?.valuePct,
            ffoYieldPct: ffo,
            dividendYieldPct: data.dividendYield,
            origins: origins,
            captions: {
              if (financial != null)
                CntTerm.vacanciaFinanceira: [
                  if (financial.fromManager) _managerReport,
                  CntFormat.month(financial.referenceMonth),
                ].join(' · '),
              for (final MapEntry(key: term, value: at) in {
                CntTerm.rendimento12m: declared?.referenceDate,
                ...borrowed,
              }.entries)
                if (at != null) term: 'Referência: ${CntFormat.month(at)}',
            },
            without: {
              if (!answered && vacancy == null) CntTerm.vacanciaFisica,
              // A fonte principal não tem o FFO: só aparece quando vem.
              if (ffo == null) CntTerm.rendimentoFfo,
            },
            freshness: freshness,
            loading: loading,
          )
        : CntValuationStrip(
            priceEarnings: pl,
            priceBook: pvp,
            evEbitda: data.indicator(FundamentalKey.evEbitda, null),
            dividendYieldPct: data.dividendYield,
            marketCap: cap == null || cap <= 0 ? null : cap * 1e9,
            loss:
                pl == null &&
                !(reading?.withheld(FundamentalKey.pl) ?? false) &&
                (lpa ?? 0) < 0,
            currency: _currencyOf(asset),
            origins: origins,
            without: {if (!answered) CntTerm.valorSobreEbitda},
            freshness: freshness,
            loading: loading,
          );
    final more = [
      if (!loading) ...[
        if (roe != null || (reading != null && !isFii))
          _rate(FundamentalKey.roePct, CntTerm.retornoPatrimonio, roe),
        if (answered && !isFii)
          _rate(
            FundamentalKey.roicPct,
            CntTerm.retornoCapital,
            data.indicator(FundamentalKey.roicPct, null),
          ),
      ],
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
        if (more.isNotEmpty) _KeyValueGrid(more),
        // A vacância que a seção do fundo trouxe não faltou.
        if (data.indicators.failed && !(isFii && vacancy != null))
          CntLoadFailure(
            subject: isFii
                ? 'a ${CntTerm.vacancia.label.toLowerCase()}'
                : '${CntTerm.valorSobreEbitda.label} e '
                      '${CntTerm.retornoCapital.label}',
            size: CntStateSize.inline,
            onRetry: data.onRetryIndicators,
          ),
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
        ? 'Soma anual por data ex.'
        : unproven
        ? 'Sem gráfico anual: a fonte não informa o ano de cada total.'
        : null;
    return CntSectionCard(
      embedded: true,
      title: 'Dividendos',
      child: data.failed
          ? const _ProfileFailure('os dividendos')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                CntDividendLadder(
                  years: years,
                  yieldPct: data.dividendYield,
                  costYieldPct: data.marketOnly ? null : asset.yoc12m,
                  unit: profile.isFii || profile.isEtf ? 'cota' : 'ação',
                  currency: _currencyOf(asset),
                  freshness: _collected(market),
                  loading: data.measuring,
                ),
                if (note != null && !data.measuring)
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
      title: 'Magic Number',
      child: data.failed
          ? const _ProfileFailure('o Magic Number')
          : CntMagicNumber(
              price: data.profile.assessment.price,
              dividendYield12m: data.dividendYield,
              held: data.marketOnly ? null : data.asset.quantity,
              monthsMissing: market == null
                  ? 0
                  : dividendMonthsMissing(market, today: DateTime.now()) ?? 0,
              loading: data.measuring,
            ),
    );
  }
}
