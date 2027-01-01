part of 'cnt_chart_frame.dart';

/// Leitura, legenda, tooltip, tabela e esqueleto da moldura.
extension on _CntChartFrameState {
  int get _lead => _highlight ?? widget.primaryIndex;

  double? _leadValue(int i) =>
      widget.kind == CntPlotKind.stacked && _highlight == null
      ? widget._stack(i)
      : widget.series[_lead].at(i);

  double _leadTotal() =>
      widget.kind == CntPlotKind.stacked && _highlight == null
      ? widget.series.fold(0, (sum, line) => sum + widget._sum(line))
      : widget._sum(widget.series[_lead]);

  /// O valor em destaque, de que série e de quando é, e a variação.
  Widget _reading(BuildContext context, double scale, double width) {
    final c = context.cnt, t = context.cntText;
    final hover = _preview.value;
    final resting = _unchosen(hover);
    final caption = t.caption.copyWith(color: c.textSecondary);
    final line = scale * t.kpiSm.fontSize! * t.kpiSm.height!;
    // Uma frase tem perto de sessenta letras.
    final rows = (CntChartTheme.mediumWidth * scale / width).ceil().clamp(1, 4);
    final total = resting && widget.totalLabel != null;
    final answer =
        widget.showReadout &&
            ((widget.readout?.notice ?? false) || CntReadings.of(context))
        ? widget.readout
        : null;
    final lineStyle = answer == null ? t.label : t.body;
    final span = hover == null ? _measured.value : null;
    final i = hover ?? span?.to ?? index;
    final value = total ? _leadTotal() : _leadValue(i);
    final delta = total ? null : _delta(context, i, span);
    final stacked = widget.kind == CntPlotKind.stacked && _highlight == null;
    final names = [
      if (total)
        widget.totalLabel!
      else ...[
        if (stacked)
          (widget.series.length > 1 ? 'Total' : widget.series.first.label)
        else
          widget.series[_lead].label,
        span == null
            ? widget.labels[i]
            : '${widget.labels[span.from]} – ${widget.labels[span.to]}',
        if (!resting && span == null) ?widget.moment?.call(i),
      ],
    ];
    final partial = switch (widget.partialFrom) {
      final from? => !total && i >= from,
      _ => false,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final (at, name) in names.indexed) ...[
              if (at > 0) Text(' · ', style: caption, semanticsLabel: ''),
              Flexible(
                child: Text(
                  name,
                  style: caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: CntSpace.x1),
        SizedBox(
          height: line,
          // Encolhe por inteiro: o valor e a variação mantêm a proporção.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              spacing: CntSpace.x2,
              children: [
                if (value == null)
                  Text(
                    widget.missing,
                    style: t.kpiSm,
                    semanticsLabel: widget.missing == CntFormat.missing
                        ? 'sem dado'
                        : null,
                  )
                else if (widget._isMoney)
                  CntAmount(
                    value,
                    size: CntAmountSize.kpiSm,
                    masked: widget.masked,
                  )
                else if (widget.masked)
                  Text.rich(
                    maskedSpan(CntChartFrame.maskedAmount, t.kpiSm),
                    semanticsLabel: maskedValueLabel,
                  )
                else
                  Text(widget.format(value), style: t.kpiSm),
                ?delta,
                if (partial) const CntBadge('Parcial'),
                if (!total && (widget.estimated?.call(i) ?? false))
                  CntBadge.status(CntStatus.estimated),
              ],
            ),
          ),
        ),
        if (widget.note != null || answer != null)
          // O espaço não depende da frase: o desenho não se move.
          SizedBox(
            height:
                CntSpace.x1 +
                scale * lineStyle.fontSize! * lineStyle.height! * rows,
            child: Padding(
              padding: const EdgeInsets.only(top: CntSpace.x1),
              child: resting && answer != null
                  // O desenho já diz a frase ao leitor de tela.
                  ? ExcludeSemantics(
                      child: CntReadoutText(answer, maxLines: rows),
                    )
                  : Text(
                      span == null
                          ? widget.note?.call(total ? null : i) ?? ''
                          : '',
                      style: t.label,
                      maxLines: rows,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
      ],
    );
  }

  /// Variação do trecho medido ou, onde o gráfico pede, desde o começo.
  Widget? _delta(BuildContext context, int i, _Span? span) {
    if (span == null && widget.change == CntReadingChange.none) return null;
    var from = span?.from ?? 0;
    while (span == null && from < i && _leadValue(from) == null) {
      from++;
    }
    if (from == i) return null;
    final change = chartChange(_leadValue(from), _leadValue(i));
    if (change == null) return null;
    final neutral = widget.change != CntReadingChange.gain;
    // Com texto grande, o começo do período cede lugar ao número.
    final roomy = MediaQuery.textScalerOf(context).scale(12) <= 15;
    final period = span == null && roomy
        ? 'desde ${widget.labels[from]}'
        : null;
    if (widget._isMoney) {
      // Oculto, o dinheiro não vira percentual: com aportes no meio, ele
      // pareceria rentabilidade.
      if (widget.masked) return null;
      return CntDelta.money(
        change.amount,
        neutral: neutral,
        period: period,
        private: false,
      );
    }
    if (widget.axisSuffix == '%') {
      return CntDelta.points(
        change.amount,
        decimals: 2,
        neutral: neutral,
        period: period,
      );
    }
    return CntDelta(change.percent, neutral: neutral, period: period);
  }

  CntLegendItem _item(int j, {String? value, String? hint}) {
    final line = widget.series[j];
    final patterned =
        context.cnt.highContrast &&
        widget.kind != CntPlotKind.line &&
        line.pattern != CntAreaPattern.solid;
    return CntLegendItem(
      label: line.shortLabel,
      color: line.color,
      mark: switch (line.form) {
        CntSeriesForm.band => CntLegendMark.square,
        CntSeriesForm.line => CntLegendMark.line,
        _ when widget.kind == CntPlotKind.line => CntLegendMark.line,
        _ when line.hatched || patterned || line.fill < 1 =>
          CntLegendMark.square,
        _ => CntLegendMark.dot,
      },
      dash: line.dash,
      hatched: line.hatched,
      fill: line.form == CntSeriesForm.band
          ? CntChartTheme.bandFill
          : line.fill,
      pattern: patterned ? line.pattern : CntAreaPattern.solid,
      patternInk: patterned ? context.cntChart.inkOn(line.color) : null,
      value: value,
      masked: widget.masked,
      hint: hint,
    );
  }

  /// A série em destaque já tem o valor na leitura. As outras o mostram aqui.
  Widget _legend(BuildContext context, {required bool hidden}) {
    final hover = _preview.value;
    final resting = _unchosen(hover);
    final total = resting && widget.totalLabel != null;
    final i = hover ?? _measured.value?.to ?? index;
    final stacked = widget.kind == CntPlotKind.stacked;
    final legend = CntLegend(
      isolated: _isolated,
      onIsolate: hidden ? null : _isolate,
      onHover: hidden ? null : _hoverSeries,
      items: [
        for (final (j, line) in widget.series.indexed)
          _item(
            j,
            value: !stacked && j == _lead
                ? null
                : total
                ? widget.total(line)
                : widget.reading(line, i),
            hint: hidden ? null : _isolateHint(j),
          ),
      ],
    );
    return Visibility(
      visible: !hidden,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      // Oculta, a legenda não tem alvo de toque. O mínimo guarda o lugar dele.
      child: hidden
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: CntSize.touch),
              child: legend,
            )
          : legend,
    );
  }

  Widget _tooltip(
    BuildContext context,
    int i,
    CntPlotLayout layout,
    Rect area,
    double height,
  ) {
    final c = context.cnt, t = context.cntText;
    final x = layout.x(i - layout.start);
    final onLeft = x > layout.width / 2;
    // O ponto em foco nunca fica embaixo: a camada cabe no lado mais largo.
    final room = math.max(x, layout.width - x) - CntSpace.x4;
    final width = math.min(
      room,
      (widget.axisPrefix.isEmpty
              ? CntChartTheme.tooltipMin + CntSpace.x5
              : CntChartTheme.tooltipMax) *
          layout.scale,
    );
    final lines = [
      for (final (j, line) in widget.series.indexed)
        (series: j, line: line, value: line.at(i)),
    ];
    // Mascarada, a ordem revelaria qual valor é maior.
    if (!widget.masked) {
      lines.sort(
        (a, b) => a.value == null || b.value == null
            ? (a.value == null ? 1 : 0) - (b.value == null ? 1 : 0)
            : b.value!.compareTo(a.value!),
      );
    }
    final caption = t.caption.copyWith(color: c.textSecondary);
    final strong = t.bodyStrong;
    Widget row(Widget? mark, String name, InlineSpan value) => Padding(
      padding: const EdgeInsets.only(top: CntSpace.x1_5),
      child: Row(
        spacing: CntSpace.x2,
        children: [
          ?mark,
          Expanded(child: Text(name, style: caption)),
          Text.rich(value, maxLines: 1, style: strong),
        ],
      ),
    );
    final footer = widget.masked ? null : _tooltipFooter(i);
    final action = widget.onBarTap == null ? null : widget.barTapLabel?.call(i);
    return Positioned(
      top: CntSpace.x1_5,
      bottom: math.min(CntSpace.x1_5, height / 4),
      left: onLeft ? x - width - CntSpace.x4 : x + CntSpace.x4,
      width: width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: Container(
          key: const ValueKey('cnt-chart-tooltip'),
          width: width,
          padding: const EdgeInsets.all(CntChartTheme.tooltipPadding),
          decoration: CntElevation.raised.decoration(c, CntRadius.controls),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [widget.labels[i], ?widget.moment?.call(i)].join(' · '),
                style: caption,
              ),
              for (final (:series, :line, value: _) in lines)
                row(
                  CustomPaint(
                    size: CntLegendMarkPainter.sizeOf(_item(series).mark),
                    painter: CntLegendMarkPainter(_item(series)),
                  ),
                  line.label,
                  widget.masked
                      ? maskedSpan(CntChartFrame.maskedAmount, strong)
                      : TextSpan(text: widget.reading(line, i)),
                ),
              for (final (name, value)
                  in widget.details?.call(i) ?? const <(String, String)>[])
                row(
                  null,
                  name,
                  widget.masked
                      ? maskedSpan(CntChartFrame.maskedAmount, strong)
                      : TextSpan(text: value),
                ),
              for (final pin in widget._pins(i))
                Padding(
                  padding: const EdgeInsets.only(top: CntSpace.x2),
                  child: pin.label(context),
                ),
              if (footer != null) ...[
                const SizedBox(height: CntSpace.x2),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.borderSubtle)),
                  ),
                  child: row(null, footer.$1, TextSpan(text: footer.$2)),
                ),
              ],
              if (action != null)
                Padding(
                  padding: const EdgeInsets.only(top: CntSpace.x2),
                  child: Text(action, style: caption),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// O total da pilha ou, com duas séries, a diferença entre elas.
  (String, String)? _tooltipFooter(int i) {
    final series = widget.series;
    if (widget.kind == CntPlotKind.stacked) {
      final sum = series.length > 1 ? widget._stack(i) : null;
      return sum == null ? null : ('Total', widget.format(sum));
    }
    if (series.length != 2 ||
        series.any(
          (line) => line.reference || line.form != CntSeriesForm.auto,
        )) {
      return null;
    }
    final change = chartChange(
      series[1 - widget.primaryIndex].at(i),
      series[widget.primaryIndex].at(i),
    );
    if (change == null) return null;
    final difference = change.amount;
    return (
      'Diferença',
      widget.axisSuffix == '%'
          ? '${CntFormat.percent(difference, showPlusSign: true).replaceFirst('%', '')} p.p.'
          : widget.format(difference),
    );
  }

  /// Os mesmos pontos em linhas e colunas, no lugar do desenho.
  Widget _data(
    BuildContext context,
    double width,
    double height,
    double scale,
  ) {
    final t = context.cntText;
    final period = 104 * scale;
    final column = (widget.axisPrefix.isEmpty ? 96 : 124) * scale;
    final needed =
        period +
        column * widget.series.length +
        CntSpace.x3 * 2 +
        CntDataRow.arrowWidth;
    Widget cells(Widget first, Iterable<Widget> others) => Row(
      children: [
        SizedBox(width: period, child: first),
        for (final cell in others)
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: cell),
          ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Dados · ${last + 1} registros',
                style: t.labelStrong,
              ),
            ),
            _button(
              'Voltar ao gráfico',
              LucideIcons.chartLine,
              () => _showChart(),
              active: true,
            ),
          ],
        ),
        SizedBox(
          height: math.max(height, CntChartTheme.heightMedium),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(width, needed),
              child: Column(
                children: [
                  CntTableHeader(
                    inset: CntSpace.x3,
                    arrow: true,
                    child: cells(const Text('Período'), [
                      for (final line in widget.series)
                        Text(line.shortLabel, textAlign: TextAlign.end),
                    ]),
                  ),
                  Expanded(
                    child: ListView.builder(
                      primary: false,
                      padding: EdgeInsets.zero,
                      itemCount: last + 1,
                      itemBuilder: (context, i) => Semantics(
                        label: [
                          widget.labels[i],
                          for (final line in widget.series)
                            '${line.label} ${widget._spoken(line, i)}',
                        ].join(', '),
                        button: true,
                        selected: i == index,
                        excludeSemantics: true,
                        onTap: () => select(i),
                        child: CntDataRow(
                          dense: true,
                          // A lista recorta: o respiro fica dentro da linha.
                          inset: CntSpace.x3,
                          selected: i == index,
                          onTap: () => select(i),
                          child: cells(Text(widget.labels[i], style: t.label), [
                            for (final line in widget.series)
                              widget.masked
                                  ? Text.rich(
                                      maskedSpan(
                                        CntChartFrame.maskedAmount,
                                        t.bodyStrong,
                                      ),
                                    )
                                  : Text(
                                      widget.reading(line, i),
                                      textAlign: TextAlign.end,
                                      style: t.bodyStrong,
                                    ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// A forma do tipo de gráfico sobre a grade parada.
  Widget _loading(
    BuildContext context,
    double width,
    double height,
    bool compact,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final area = CntPlotLayout(
      width,
      scaler.scale(12) / 12,
      1,
      0,
      widget.kind,
    ).bounds(height);
    final shape = widget.kind == CntPlotKind.line
        ? const CntShapedSkeleton.curve()
        : const CntShapedSkeleton.columns();
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: height,
          child: CustomPaint(
            painter: _Grid(
              area: area,
              color: context.cntChart.grid,
              zeroColor: context.cntChart.zeroLine,
              lines: [
                for (var i = 0; i < 4; i++) area.top + area.height * i / 3,
              ],
            ),
          ),
        ),
        CntAreaSkeleton.custom(
          label: 'Carregando ${widget.title ?? 'gráfico'}',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact) ...[
                CntBone(.22, scaler.scale(CntSpace.x3)),
                const SizedBox(height: CntSpace.x2),
                CntBone(.36, scaler.scale(CntSpace.x5)),
                const SizedBox(height: CntSpace.x4),
              ],
              SizedBox(
                height: height,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    area.left,
                    area.top,
                    math.max(0, width - area.right),
                    math.max(0, height - area.bottom),
                  ),
                  child: shape,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
