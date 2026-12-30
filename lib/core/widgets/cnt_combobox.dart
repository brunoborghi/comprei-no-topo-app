import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Uma linha da lista: o ativo em [CntAssetCell], preço e variação.
class CntSuggestion<T> {
  const CntSuggestion({
    required this.value,
    required this.title,
    this.subtitle,
    this.brandCode = '',
    this.accentColor,
    this.trailing,
  });

  final T value;

  /// Código do ativo. Vai para o campo ao escolher.
  final String title;

  /// Nome, ou bolsa e classe.
  final String? subtitle;
  final String brandCode;
  final Color? accentColor;
  final Widget? trailing;
}

enum CntSuggestionStatus { ready, loading, failed }

/// Campo de busca com sugestões ancoradas. As setas percorrem, Enter escolhe e
/// Esc fecha sem apagar o texto. O foco não sai do campo.
class CntCombobox<T> extends StatefulWidget {
  const CntCombobox({
    super.key,
    required this.label,
    required this.hint,
    required this.suggestions,
    required this.onSearch,
    required this.onSelected,
    this.labelVisible = true,
    this.status = CntSuggestionStatus.ready,
    this.onRetry,
    this.emptyAction = 'Buscar no mercado',
    this.onEmptyAction,
    this.onSubmitted,
    this.onOpenChanged,
    this.controller,
    this.focusNode,
    this.helper,
    this.error,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label, hint;
  final bool labelVisible;
  final List<CntSuggestion<T>> suggestions;
  final CntSuggestionStatus status;

  /// Chega depois da espera de digitação.
  final ValueChanged<String> onSearch;
  final ValueChanged<T> onSelected;
  final VoidCallback? onRetry;

  /// Ação da lista sem resultado, que recebe o texto buscado.
  final String emptyAction;
  final ValueChanged<String>? onEmptyAction;

  /// Enter sem sugestão percorrida, para quem já sabe o código.
  final ValueChanged<String>? onSubmitted;

  /// A lista abriu ou fechou. Ela não é uma rota: quem tem uma visão nativa
  /// embaixo, como o gráfico do TradingView na Web, usa para soltar o ponteiro.
  final ValueChanged<bool>? onOpenChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? helper, error;
  final bool enabled, autofocus;

  static const maxHeight = 360.0;

  @override
  State<CntCombobox<T>> createState() => _CntComboboxState<T>();
}

class _CntComboboxState<T> extends State<CntCombobox<T>>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _active = GlobalKey();
  TextEditingController? _ownText;
  FocusNode? _ownNode;
  late FocusNode _node;
  late final AnimationController _motion;
  late final CurvedAnimation _curved;
  bool _dismissed = false;
  int _at = -1;

  /// A lista aberta, sem contar a saída.
  bool _listed = false;

  /// O que a lista mostrava ao fechar. A escolha troca as sugestões, e o texto
  /// não pode mudar enquanto ela some.
  List<Widget> _shown = const [];

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  String get _query => _text.text.trim();

  bool get _open =>
      _node.hasFocus &&
      !_dismissed &&
      widget.enabled &&
      (_query.isNotEmpty ||
          widget.suggestions.isNotEmpty ||
          widget.status != CntSuggestionStatus.ready);

  /// Sem sugestões, a ação do estado é a única parada das setas.
  VoidCallback? get _action => switch (widget.status) {
    CntSuggestionStatus.loading => null,
    CntSuggestionStatus.failed => widget.onRetry,
    CntSuggestionStatus.ready =>
      widget.suggestions.isNotEmpty || widget.onEmptyAction == null
          ? null
          : () {
              _close();
              widget.onEmptyAction!(_query);
            },
  };

  int get _stops =>
      widget.status == CntSuggestionStatus.ready &&
          widget.suggestions.isNotEmpty
      ? widget.suggestions.length
      : _action == null
      ? 0
      : 1;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this);
    _curved = CurvedAnimation(
      parent: _motion,
      curve: CntMotion.enter,
      reverseCurve: CntMotion.exit.flipped,
    );
    _node = widget.focusNode ?? (_ownNode ??= FocusNode());
    _node.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(CntCombobox<T> old) {
    super.didUpdateWidget(old);
    final node = widget.focusNode ?? (_ownNode ??= FocusNode());
    if (node != _node) {
      _node.removeListener(_onFocus);
      _node = node..addListener(_onFocus);
    }
    if (widget.suggestions != old.suggestions || widget.status != old.status) {
      _at = -1;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    _ownNode?.dispose();
    _ownText?.dispose();
    _curved.dispose();
    _motion.dispose();
    super.dispose();
  }

  void _sync() {
    if (!mounted || _listed == _open) return;
    _listed = _open;
    if (_listed) {
      final CntMotion(:base, :fast) = CntMotion.of(context);
      _portal.show();
      _motion
        ..duration = base
        ..reverseDuration = fast
        ..forward();
    } else {
      _motion.reverse().then((_) {
        if (mounted && !_listed) _portal.hide();
      });
    }
    widget.onOpenChanged?.call(_listed);
  }

  void _update(VoidCallback change) {
    setState(change);
    _sync();
  }

  void _onFocus() => _update(() {
    _dismissed = false;
    _at = -1;
  });

  void _close() => _update(() {
    _dismissed = true;
    _at = -1;
  });

  void _move(int step) {
    if (!_open) {
      _update(() => _dismissed = false);
      return;
    }
    if (_stops == 0) return;
    setState(
      () => _at = _at < 0 ? (step > 0 ? 0 : _stops - 1) : (_at + step) % _stops,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _active.currentContext;
      if (row == null || !row.mounted) return;
      for (final edge in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(row, alignmentPolicy: edge);
      }
    });
  }

  void _choose(int index) {
    if (_action case final action?) return action();
    final item = widget.suggestions[index];
    _text.value = TextEditingValue(
      text: item.title,
      selection: TextSelection.collapsed(offset: item.title.length),
    );
    _close();
    widget.onSelected(item.value);
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _open) _close();
      },
      child: TapRegion(
        groupId: this,
        onTapOutside: open ? (_) => _close() : null,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
            // Fechada, a tecla segue para o painel em volta.
            if (open) const SingleActivator(LogicalKeyboardKey.escape): _close,
            if (open && _at >= 0)
              const SingleActivator(LogicalKeyboardKey.enter): () =>
                  _choose(_at),
          },
          child: CntSearchField(
            label: widget.label,
            labelVisible: widget.labelVisible,
            hint: widget.hint,
            helper: widget.helper,
            error: widget.error,
            controller: _text,
            focusNode: _node,
            autofocus: widget.autofocus,
            enabled: widget.enabled,
            loading: open && widget.status == CntSuggestionStatus.loading,
            keepFocus: true,
            onChanged: (_) => _update(() {
              _dismissed = false;
              _at = -1;
            }),
            onSearch: widget.onSearch,
            onSubmitted: (text) {
              if (_open && _at >= 0) {
                _choose(_at);
              } else {
                widget.onSubmitted?.call(text);
              }
            },
            wrapWell: (well) => OverlayPortal.overlayChildLayoutBuilder(
              controller: _portal,
              overlayChildBuilder: _buildList,
              child: well,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, OverlayChildLayoutInfo info) {
    final c = context.cnt;
    final open = _open;
    if (open) _shown = _rows(context);
    final media = MediaQuery.of(context);
    final rect = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    const gap = CntSpace.x1, edge = CntSpace.x2;
    final below =
        info.overlaySize.height -
        math.max(media.viewInsets.bottom, media.padding.bottom) -
        rect.bottom -
        gap -
        edge;
    final above = rect.top - media.padding.top - gap - edge;
    final up = below < CntSize.touch * 4 && above > below;
    final height = math.min(CntCombobox.maxHeight, up ? above : below);
    return Padding(
      padding: EdgeInsets.only(
        left: math.max(0, rect.left),
        top: up ? 0 : math.max(0, rect.bottom + gap),
        bottom: up ? math.max(0, info.overlaySize.height - rect.top + gap) : 0,
      ),
      child: Align(
        alignment: up ? Alignment.bottomLeft : Alignment.topLeft,
        child: TapRegion(
          groupId: this,
          child: TextFieldTapRegion(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: rect.width,
                maxWidth: rect.width,
                maxHeight: math.max(CntSize.touch, height),
              ),
              child: IgnorePointer(
                ignoring: !open,
                child: ExcludeSemantics(
                  excluding: !open,
                  child: cntGrow(
                    _curved,
                    up ? Alignment.bottomLeft : Alignment.topLeft,
                    DecoratedBox(
                      decoration: CntElevation.raised.decoration(
                        c,
                        CntRadius.panels,
                      ),
                      child: ClipRSuperellipse(
                        borderRadius: CntRadius.panels,
                        child: Material(
                          type: MaterialType.transparency,
                          child: ExcludeFocus(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(CntSpace.x1),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: _shown,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _rows(BuildContext context) {
    final items = widget.suggestions;
    return switch (widget.status) {
      CntSuggestionStatus.loading => [
        Semantics(
          liveRegion: true,
          label: 'Buscando',
          child: const Column(
            children: [_WaitingRow(), _WaitingRow(), _WaitingRow()],
          ),
        ),
      ],
      CntSuggestionStatus.failed => [
        _message(
          context,
          'Não foi possível buscar agora.',
          widget.onRetry == null ? null : 'Tentar de novo',
        ),
      ],
      CntSuggestionStatus.ready when items.isEmpty => [
        _message(
          context,
          'Nada encontrado para “$_query”',
          widget.onEmptyAction == null ? null : widget.emptyAction,
        ),
      ],
      CntSuggestionStatus.ready => [
        // Quantas são, para quem não vê a lista abrir.
        Semantics(
          liveRegion: true,
          label: CntFormat.plural(items.length, 'sugestão', 'sugestões'),
          child: const SizedBox(width: double.infinity),
        ),
        for (final (i, item) in items.indexed)
          _SuggestionRow(
            key: i == _at ? _active : null,
            item: item,
            active: i == _at,
            onTap: () => _choose(i),
          ),
      ],
    };
  }

  Widget _message(BuildContext context, String text, String? action) => Padding(
    padding: const EdgeInsets.all(CntSpace.x3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(text, style: context.cntText.body),
        ),
        if (action != null)
          CntFocusRing(
            focused: _at == 0,
            child: Semantics(
              liveRegion: _at == 0,
              child: CntButton.secondary(
                key: _at == 0 ? _active : null,
                label: action,
                size: CntControlSize.sm,
                onPressed: _action,
              ),
            ),
          ),
      ],
    ),
  );
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    super.key,
    required this.item,
    required this.active,
    required this.onTap,
  });

  final CntSuggestion<Object?> item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        // A linha percorrida é anunciada sem tirar o foco do campo.
        liveRegion: active,
        child: CntFocusRing(
          focused: active,
          inset: true,
          child: CntPressable(
            borderRadius: CntRadius.controls,
            haptic: CntHapticLevel.selection,
            selected: active,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: CntSize.touch),
              padding: const EdgeInsets.symmetric(
                horizontal: CntSpace.x2,
                vertical: CntSpace.x2,
              ),
              color: active ? context.cnt.hover : null,
              child: Row(
                spacing: CntSpace.x3,
                children: [
                  Expanded(
                    child: CntAssetCell(
                      ticker: item.title,
                      name: item.subtitle,
                      brandCode: item.brandCode,
                      accentColor: item.accentColor,
                    ),
                  ),
                  ?item.trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WaitingRow extends StatelessWidget {
  const _WaitingRow();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: CntSpace.x12,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: CntSpace.x2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: CntSpace.x1_5,
        children: [CntBone(.5, CntSpace.x3), CntBone(.3, CntSpace.x2)],
      ),
    ),
  );
}
