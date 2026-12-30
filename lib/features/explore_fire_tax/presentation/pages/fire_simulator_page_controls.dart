part of 'fire_simulator_page.dart';

class _FireControls extends StatelessWidget {
  const _FireControls({
    super.key,
    required this.answer,
    required this.draft,
    required this.manual,
    required this.compare,
    required this.loading,
    required this.masked,
    required this.onChanged,
    required this.onCompare,
    required this.onEdit,
    required this.onRestore,
  });

  /// A resposta, repetida ao lado do ajuste quando a do topo sai da vista.
  final FireAnswer? answer;
  final _FireDraft draft;
  final bool manual, compare, loading, masked;
  final ValueChanged<_FireDraft> onChanged;
  final ValueChanged<bool> onCompare;
  final VoidCallback onEdit, onRestore;

  static String _yearly(double value, int decimals) =>
      '${CntFormat.percent(value, decimals: decimals, showPlusSign: false)} ao ano';

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntSectionCard(
      embedded: true,
      title: 'Parâmetros',
      subtitle: masked
          ? 'Mostre os valores para editar'
          : 'Valem enquanto a tela estiver aberta',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x5,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manual ? 'Saldo simulado' : 'Saldo da carteira',
                    style: t.label,
                  ),
                  loading
                      ? const SizedBox(
                          width: CntSpace.x16 * 2,
                          child: CntBone(1, CntSpace.x5),
                        )
                      : CntAmount(
                          draft.currentBalanceBrl,
                          size: CntAmountSize.body,
                        ),
                ],
              ),
              if (!loading)
                Wrap(
                  spacing: CntSpace.x2,
                  children: [
                    CntButton.secondary(
                      label: 'Editar valores',
                      icon: LucideIcons.pencil,
                      size: CntControlSize.sm,
                      onPressed: masked ? null : onEdit,
                    ),
                    CntButton.ghost(
                      label: 'Restaurar padrões',
                      icon: LucideIcons.rotateCcw,
                      size: CntControlSize.sm,
                      onPressed: onRestore,
                    ),
                  ],
                ),
            ],
          ),
          if (loading)
            for (final label in [
              'Aporte mensal',
              'Renda mensal desejada',
              CntTerm.retornoReal.label,
              CntTerm.retiradaAnual.label,
            ])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x3,
                children: [
                  Text(label, style: t.label),
                  const CntBone(1, CntSpace.x4),
                ],
              )
          else ...[
            if (masked)
              for (final label in const [
                'Aporte mensal',
                'Renda mensal desejada',
              ])
                _MaskedSlider(label)
            else ...[
              CntSliderField(
                label: 'Aporte mensal',
                format: CntFormat.brl,
                kind: CntNumberKind.money,
                editable: true,
                min: 0,
                max: math.max(30000, draft.monthlyContributionBrl),
                divisions: 60,
                value: draft.monthlyContributionBrl,
                onChangeEnd: (v) =>
                    onChanged(draft.copyWith(monthlyContributionBrl: v)),
              ),
              CntSliderField(
                label: 'Renda mensal desejada',
                format: CntFormat.brl,
                kind: CntNumberKind.money,
                editable: true,
                min: math.min(500, draft.targetMonthlyIncomeBrl),
                max: math.max(40000, draft.targetMonthlyIncomeBrl),
                divisions: 79,
                value: draft.targetMonthlyIncomeBrl,
                onChangeEnd: (v) =>
                    onChanged(draft.copyWith(targetMonthlyIncomeBrl: v)),
              ),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x2,
              children: [
                CntSliderField(
                  label: CntTerm.retornoReal.label,
                  help: const CntTermHelpButton(CntTerm.retornoReal),
                  format: (v) => _yearly(v, 1),
                  editable: true,
                  min: 0,
                  max: 13,
                  divisions: 26,
                  value: draft.expectedRealReturnPct.clamp(0, 13),
                  onChangeEnd: (v) =>
                      onChanged(draft.copyWith(expectedRealReturnPct: v)),
                ),
                CntChoiceChips<double>(
                  label: CntTerm.retornoReal.label,
                  options: {
                    for (final rate in [4.5, 6.5, 8.5])
                      rate: CntFormat.percent(
                        rate,
                        decimals: 1,
                        showPlusSign: false,
                      ),
                  },
                  value: draft.expectedRealReturnPct,
                  onChanged: (rate) =>
                      onChanged(draft.copyWith(expectedRealReturnPct: rate)),
                ),
              ],
            ),
            CntSliderField(
              label: CntTerm.retiradaAnual.label,
              help: const CntTermHelpButton(CntTerm.retiradaAnual),
              format: (v) => _yearly(v, 2),
              editable: true,
              min: 3,
              max: 7,
              divisions: 16,
              value: draft.swrPct.clamp(3, 7),
              onChangeEnd: (v) => onChanged(draft.copyWith(swrPct: v)),
            ),
            if (answer case final answer?)
              CntKeyValue(
                label: 'Prazo estimado',
                value: CntMaskedValue(
                  answer.brief,
                  placeholder: '•••',
                  maxLines: 2,
                ),
              ),
            CntPreferenceSwitch(
              title: '3 cenários no gráfico',
              value: compare,
              onChanged: onCompare,
            ),
          ],
        ],
      ),
    );
  }
}

/// O lugar do deslizante de dinheiro com os valores ocultos. A alça fica no
/// começo, para a posição não dizer o número.
class _MaskedSlider extends StatelessWidget {
  const _MaskedSlider(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Semantics(
      label: '$label, $maskedValueLabel',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x1,
            children: [
              Text(label, style: t.label),
              // A altura do campo, para nada se mover ao ocultar.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: CntFieldWell.heightOf(context),
                ),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text.rich(maskedSpan(r'R$ •••', t.bodyStrong)),
                ),
              ),
            ],
          ),
          const CntSlider(value: 0, min: 0, max: 1, onChanged: null),
        ],
      ),
    );
  }
}

typedef _FireAmounts = ({double balance, double contribution, double income});

/// Valores exatos, inclusive acima do que os deslizantes alcançam.
class _FireAmountsForm extends StatefulWidget {
  const _FireAmountsForm({
    super.key,
    required this.initial,
    required this.unsaved,
  });

  final _FireAmounts initial;

  /// Há número diferente do que o painel abriu.
  final ValueNotifier<bool> unsaved;

  @override
  State<_FireAmountsForm> createState() => _FireAmountsFormState();
}

class _FireAmountsFormState extends State<_FireAmountsForm> {
  static const _labels = [
    'Saldo inicial',
    'Aporte mensal',
    'Renda mensal desejada',
  ];

  late final _start = <double?>[
    widget.initial.balance,
    widget.initial.contribution,
    widget.initial.income,
  ];
  late final _values = [..._start];
  final _focus = List.generate(_labels.length, (_) => FocusNode());

  /// O erro aparece ao sair do campo ou ao enviar, nunca durante a digitação.
  final _checked = <int>{};

  @override
  void dispose() {
    for (final node in _focus) {
      node.dispose();
    }
    super.dispose();
  }

  String? _error(int i) {
    final value = _values[i];
    if (value == null || value < 0 || !value.isFinite) {
      return 'Informe um valor válido';
    }
    return i == 2 && value == 0 ? 'A renda deve ser positiva' : null;
  }

  void submit() {
    final invalid = List.generate(
      _labels.length,
      _error,
    ).indexWhere((error) => error != null);
    if (invalid >= 0) {
      setState(() => _checked.addAll([0, 1, 2]));
      focusInvalidField(_focus[invalid]);
      return;
    }
    Navigator.pop(context, (
      balance: _values[0]!,
      contribution: _values[1]!,
      income: _values[2]!,
    ));
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x2,
    children: [
      for (final (i, label) in _labels.indexed)
        CntNumberField(
          label: label,
          value: _values[i],
          focusNode: _focus[i],
          error: _checked.contains(i) ? _error(i) : null,
          textInputAction: i == _labels.length - 1
              ? TextInputAction.done
              : TextInputAction.next,
          onChanged: (value) {
            setState(() => _values[i] = value);
            widget.unsaved.value = !listEquals(_values, _start);
          },
          onBlur: () {
            if (mounted) setState(() => _checked.add(i));
          },
          onSubmitted: i == _labels.length - 1 ? submit : null,
        ),
    ],
  );
}
