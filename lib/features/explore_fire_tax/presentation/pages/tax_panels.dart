part of 'tax_report_page.dart';

/// Um painel vale para uma consulta. Se ela muda ou se os valores são ocultos,
/// [builder] dá lugar ao motivo ou, no rodapé, a [closed].
class _PanelGate extends StatelessWidget {
  const _PanelGate({
    required this.bloc,
    required this.privacy,
    required this.isValid,
    required this.report,
    required this.builder,
    this.closed,
  });
  final TaxReportBloc bloc;
  final PrivacyCubit privacy;

  /// Falso depois que a tela que abriu o painel sai.
  final ValueGetter<bool> isValid;
  final TaxData report;

  /// [waiting]: a consulta está sendo refeita e o formulário não pode enviar.
  final Widget Function(BuildContext context, bool waiting) builder;
  final Widget? closed;

  @override
  Widget build(BuildContext context) => BlocProvider<PrivacyCubit>.value(
    value: privacy,
    child: BlocBuilder<PrivacyCubit, bool>(
      builder: (_, hidden) => BlocBuilder<TaxReportBloc, TaxReportState>(
        bloc: bloc,
        builder: (context, state) {
          if (!isValid() || !identical(state.report?.fields, report)) {
            return closed ??
                const CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  title: 'A consulta mudou',
                  message: 'Feche o painel e abra de novo pelo relatório.',
                );
          }
          if (hidden) {
            return closed ??
                CntEmptyState(
                  kind: CntEmptyKind.masked,
                  title: 'Valores ocultos',
                  message: 'Mostre os valores para continuar.',
                  onAction: () => privacy.setMasked(false),
                );
          }
          return builder(context, state.refreshing);
        },
      ),
    ),
  );
}

/// O formulário fica no corpo do painel e as ações, no rodapé. O corpo liga as
/// ações aqui, e os dois acompanham a espera e a etapa.
class _PanelForm {
  final busy = ValueNotifier(false);
  final editing = ValueNotifier(false);
  VoidCallback? onStart, onSubmit, onExport, onBack;
}

class _PanelClose extends StatelessWidget {
  const _PanelClose();
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: CntButton.quiet(
      label: 'Fechar',
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// Rodapé de um painel que só tem uma ação principal.
class _PanelActions extends StatelessWidget {
  const _PanelActions({
    required this.form,
    required this.waiting,
    required this.label,
    required this.loadingLabel,
    required this.busyMessage,
    this.cancelLabel = 'Cancelar',
    this.icon,
  });
  final _PanelForm form;
  final bool waiting;
  final String label, loadingLabel, busyMessage, cancelLabel;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: form.busy,
    builder: (context, busy, _) => CntActionBar(
      busyMessage: busy ? busyMessage : null,
      primary: CntButton(
        label: label,
        loadingLabel: loadingLabel,
        loading: busy,
        icon: icon,
        onPressed: waiting ? null : () => form.onSubmit?.call(),
      ),
      secondary: CntButton.quiet(
        label: cancelLabel,
        onPressed: busy ? null : () => Navigator.of(context).maybePop(),
      ),
    ),
  );
}

/// Um campo recusado no envio. Só o primeiro leva o foco, e uma vez.
class _Rejection {
  _Rejection(this.error, {this.focus = true});
  final TaxFieldError error;

  /// Ainda falta levar o foco.
  bool focus;

  bool _takeFocus() {
    final take = focus;
    focus = false;
    return take;
  }

  /// O que o campo mostra, ou nulo quando o erro é de outro.
  _Rejection? at(Object record, String field) =>
      identical(error.record, record) && error.field == field ? this : null;
}

/// Leva o foco ao controle de dentro quando o envio recusa este campo.
class _RejectedFocus extends StatefulWidget {
  const _RejectedFocus({required this.rejection, required this.child});
  final _Rejection? rejection;
  final Widget child;
  @override
  State<_RejectedFocus> createState() => _RejectedFocusState();
}

class _RejectedFocusState extends State<_RejectedFocus> {
  final node = FocusNode(canRequestFocus: false, skipTraversal: true);

  void _check() {
    if (widget.rejection?._takeFocus() != true) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = node.traversalDescendants.firstOrNull;
      if (target != null) focusInvalidField(target);
    });
  }

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(_RejectedFocus old) {
    super.didUpdateWidget(old);
    _check();
  }

  @override
  void dispose() {
    node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: node, includeSemantics: false, child: widget.child);
}

/// Chave de liga e desliga com o erro logo abaixo.
class _TaxSwitch extends StatelessWidget {
  const _TaxSwitch({
    required this.title,
    required this.value,
    required this.onChanged,
    this.rejection,
  });
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final _Rejection? rejection;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _RejectedFocus(
        rejection: rejection,
        child: CntPreferenceSwitch(
          title: title,
          value: value,
          onChanged: onChanged,
        ),
      ),
      if (rejection case final rejection?)
        CntNotice(
          type: CntNoticeType.error,
          size: CntNoticeSize.sm,
          message: rejection.error.fix,
        ),
    ],
  );
}

/// Campo que guarda o texto como foi escrito: vazio é diferente de zero e quem
/// lê o número é o rascunho.
class _TaxField extends StatefulWidget {
  const _TaxField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initial = '',
    this.kind = _TaxFieldKind.text,
    this.enabled = true,
    this.hint,
    this.prefix,
    this.rejection,
  });
  final String label, initial;
  final ValueChanged<String> onChanged;
  final _TaxFieldKind kind;
  final bool enabled;
  final String? hint, prefix;
  final _Rejection? rejection;
  @override
  State<_TaxField> createState() => _TaxFieldState();
}

enum _TaxFieldKind {
  text(null),
  amount(TextInputType.numberWithOptions(decimal: true)),
  units(TextInputType.numberWithOptions(decimal: true, signed: true)),
  integer(TextInputType.number),
  time(TextInputType.datetime);

  const _TaxFieldKind(this.keyboard);
  final TextInputType? keyboard;

  static _TaxFieldKind of(String field) => field == '_time'
      ? time
      : TaxDraft.isAmount(field)
      ? amount
      : TaxDraft.isUnits(field)
      ? units
      : text;

  /// O que está errado ao sair do campo. Vazio sempre vale.
  String? check(String text) {
    if (this != amount && this != units) return null;
    try {
      TaxDraft.number(text, units: this == units);
      return null;
    } on FormatException {
      return this == units ? TaxDraft.unitsFix : TaxDraft.amountFix;
    }
  }
}

class _TaxFieldState extends State<_TaxField> {
  late final controller = TextEditingController(text: widget.initial);
  String? _problem;

  /// A recusa que a pessoa já começou a corrigir.
  _Rejection? _answered;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rejection = widget.rejection;
    return Padding(
      padding: const EdgeInsets.only(top: CntSpace.x3),
      child: _RejectedFocus(
        rejection: rejection,
        child: CntTextField(
          label: widget.label,
          controller: controller,
          hint: widget.hint,
          prefix: widget.prefix,
          enabled: widget.enabled,
          reserveMessage: false,
          error:
              _problem ??
              (identical(rejection, _answered) ? null : rejection?.error.fix),
          keyboardType: widget.kind.keyboard,
          inputFormatters: widget.kind == _TaxFieldKind.time
              ? const [TaxTimeFormatter()]
              : null,
          onBlur: () =>
              setState(() => _problem = widget.kind.check(controller.text)),
          onChanged: (text) {
            if (_problem != null || !identical(rejection, _answered)) {
              setState(() {
                _problem = null;
                _answered = rejection;
              });
            }
            widget.onChanged(text);
          },
        ),
      ),
    );
  }
}
