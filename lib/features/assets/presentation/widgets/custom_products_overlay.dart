import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A taxa contratada fica com as casas que a pessoa digitou.
const _rateDecimals = 12;

/// Previdência, CDBs e fundos sem código de bolsa: o cadastro e a lista, de
/// onde se registra um aporte.
class CustomProductsOverlay extends StatefulWidget {
  const CustomProductsOverlay({super.key, this.unsaved});

  /// Avisa o painel de que há um cadastro começado.
  final ValueNotifier<bool>? unsaved;

  static Future<void> show(
    BuildContext context, {
    bool useRootNavigator = true,
  }) {
    final unsaved = ValueNotifier(false);
    return showCntRightDrawer<void>(
      context: context,
      useRootNavigator: useRootNavigator,
      title: 'Produtos sem código',
      subtitle: 'Previdência, CDBs e fundos com juros anualizados',
      closeLabel: 'Fechar produtos sem código',
      size: CntPanelSize.md,
      unsaved: unsaved,
      body: CustomProductsOverlay(unsaved: unsaved),
    );
  }

  @override
  State<CustomProductsOverlay> createState() => _CustomProductsOverlayState();
}

class _CustomProductsOverlayState extends State<CustomProductsOverlay> {
  static const _taxRegimes = ['Regressivo', 'Progressivo', 'Isento', 'Padrão'];

  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _institutionCtrl = TextEditingController();
  final _nameFocus = FocusNode(debugLabel: 'Nome do produto');
  final _codeFocus = FocusNode(debugLabel: 'Código do produto');
  final _rateFocus = FocusNode(debugLabel: 'Taxa do produto');
  double? _rate = 6.5;

  /// Erros à vista. Entram ao sair do campo ou ao salvar e saem na correção.
  bool _nameWrong = false, _duplicate = false, _rateWrong = false;
  String? _savingId;

  /// Por que o último produto não foi salvo.
  String? _saveError;

  bool get _validName => _nameCtrl.text.trim().length >= 2;
  bool get _validRate {
    final rate = _rate;
    return rate != null && rate.isFinite && rate >= 0 && rate <= 500;
  }

  String _category = customCategoryLabels.keys.first;
  String _taxRegime = _taxRegimes.first;
  YieldCurveType _curveType = YieldCurveType.ipcaPlus;

  @override
  void initState() {
    super.initState();
    for (final field in [_nameCtrl, _codeCtrl, _institutionCtrl]) {
      field.addListener(_edited);
    }
  }

  @override
  void dispose() {
    for (final node in [_nameFocus, _codeFocus, _rateFocus]) {
      node.dispose();
    }
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _institutionCtrl.dispose();
    super.dispose();
  }

  static String _formatCurveLabel(YieldCurveType type, double rate) {
    final f = CntFormat.percent(rate);
    return switch (type) {
      YieldCurveType.prefixado => '$f ao ano, prefixado',
      YieldCurveType.pctCdi => '$f do CDI',
      YieldCurveType.ipcaPlus => 'IPCA + $f',
      YieldCurveType.cdiPlus => 'CDI + $f',
    };
  }

  /// O que a pessoa escreveu. As escolhas prontas não contam.
  void _edited() => widget.unsaved?.value = [
    _nameCtrl,
    _codeCtrl,
    _institutionCtrl,
  ].any((field) => field.text.trim().isNotEmpty);

  /// O código que será gravado. Sem um código, usa o começo do nome.
  String _codeFor(String cleanName) {
    final rawCode = _codeCtrl.text.trim().toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9_-]'),
      '',
    );
    final fallbackPrefix = cleanName
        .substring(0, cleanName.length >= 4 ? 4 : cleanName.length)
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), 'X');
    final finalCode = (rawCode.isNotEmpty ? rawCode : 'PREV-$fallbackPrefix');
    return finalCode.length > 18 ? finalCode.substring(0, 18) : finalCode;
  }

  void _save() {
    final state = context.read<PortfolioFeed>().state;
    if (_savingId != null ||
        context.settingsNow.pauseTransactions ||
        _loading(state)) {
      return;
    }
    final cleanName = _nameCtrl.text.trim();
    final code = _validName ? _codeFor(cleanName) : null;
    setState(() {
      _nameWrong = !_validName;
      _duplicate = state.snapshot.customProducts.any(
        (p) => p.code.trim().toUpperCase() == code,
      );
      _rateWrong = !_validRate;
    });
    final invalid = _nameWrong
        ? _nameFocus
        : _duplicate
        ? _codeFocus
        : _rateWrong
        ? _rateFocus
        : null;
    if (code == null || invalid != null) {
      focusInvalidField(invalid ?? _nameFocus);
      return;
    }
    FocusScope.of(context).unfocus();
    final now = DateTime.now();

    final prod = CustomProductEntity(
      id: 'custom-$code',
      ownerId: state.ownerId,
      code: code,
      name: cleanName.length > 120 ? cleanName.substring(0, 120) : cleanName,
      category: _category,
      institution: _institutionCtrl.text.trim().isEmpty
          ? 'Instituição financeira'
          : _institutionCtrl.text.trim(),
      taxRegime: _taxRegime,
      curveType: _curveType,
      rateValue: _rate!,
      createdAt: now,
      updatedAt: now,
    );

    setState(() {
      _savingId = prod.id;
      _saveError = null;
    });
    context.read<PortfolioProducts>().saveCustomProduct(prod);
  }

  /// A lista ainda não chegou. O que já está na tela continua valendo durante
  /// uma nova leitura.
  static bool _loading(PortfolioView state) =>
      !state.unavailable &&
      (state.readInProgress ||
          state.status == PortfolioLoadStatus.initial ||
          state.status == PortfolioLoadStatus.loading) &&
      state.snapshot.customProducts.isEmpty;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PortfolioFeed, PortfolioView>(
        listener: (context, state) {
          if (_savingId == null) return;
          if (state.snapshot.customProducts.any((p) => p.id == _savingId)) {
            setState(() {
              _savingId = null;
              _nameWrong = false;
              _duplicate = false;
              _nameCtrl.clear();
              _codeCtrl.clear();
              _institutionCtrl.clear();
            });
          } else if (state.errorMessage != null) {
            setState(() {
              _savingId = null;
              _saveError = state.errorMessage;
            });
          }
        },
        builder: (context, state) {
          final loading = _loading(state);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x6,
            children: [
              _form(context, loading: loading),
              _products(context, state, loading: loading),
            ],
          );
        },
      );

  Widget _form(BuildContext context, {required bool loading}) {
    final saving = _savingId != null;
    final saveError = _saveError, pause = context.entryPause;
    final cdi = _curveType == YieldCurveType.pctCdi;
    final settings = context.settings;
    return CntSectionCard(
      title: 'Novo produto',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          AbsorbPointer(
            absorbing: loading || saving,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                CntTextField(
                  label: 'Nome do produto',
                  hint: 'Ex.: SulAmérica Prestige Prev VGBL',
                  reserveMessage: false,
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  textInputAction: TextInputAction.next,
                  onBlur: () {
                    if (_nameCtrl.text.trim().isEmpty || _validName) return;
                    setState(() => _nameWrong = true);
                  },
                  onChanged: (_) => setState(() {
                    if (_validName) _nameWrong = false;
                    if (_codeCtrl.text.trim().isEmpty) _duplicate = false;
                  }),
                  error: _nameWrong
                      ? 'Informe um nome com pelo menos 2 caracteres.'
                      : null,
                ),
                CntTextField(
                  label: 'Código ou apelido',
                  hint: 'PREV-SULA',
                  optional: true,
                  reserveMessage: false,
                  controller: _codeCtrl,
                  focusNode: _codeFocus,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) {
                    if (_duplicate) setState(() => _duplicate = false);
                  },
                  error: _duplicate
                      ? 'Código já cadastrado. Use um código diferente para cada contrato.'
                      : null,
                ),
                CntTextField(
                  label: 'Instituição',
                  hint: 'XP, BTG ou Itaú',
                  optional: true,
                  reserveMessage: false,
                  controller: _institutionCtrl,
                  textInputAction: TextInputAction.next,
                ),
                CntSelectField<String>(
                  label: 'Categoria',
                  value: _category,
                  options: customCategoryLabels,
                  onChanged: (item) => setState(() => _category = item),
                ),
                CntSelectField<String>(
                  label: 'Regime tributário',
                  value: _taxRegime,
                  options: {for (final item in _taxRegimes) item: item},
                  onChanged: (item) => setState(() => _taxRegime = item),
                ),
                CntFieldPair(
                  first: CntSelectField<YieldCurveType>(
                    label: 'Curva de juros',
                    value: _curveType,
                    options: {
                      for (final type in YieldCurveType.values)
                        type: type.label,
                    },
                    onChanged: (type) => setState(() => _curveType = type),
                  ),
                  second: CntNumberField(
                    label: 'Taxa',
                    kind: CntNumberKind.percent,
                    decimals: _rateDecimals,
                    suffix: cdi ? '% do CDI' : '% ao ano',
                    reserveMessage: false,
                    value: _rate,
                    focusNode: _rateFocus,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _save,
                    onBlur: () {
                      if (!_validRate) setState(() => _rateWrong = true);
                    },
                    onChanged: (rate) => setState(() {
                      _rate = rate;
                      if (_validRate) _rateWrong = false;
                    }),
                    error: _rateWrong
                        ? 'Informe uma taxa entre 0 e 500.'
                        : null,
                  ),
                ),
                CntKeyValue(
                  label: 'Taxa contratada',
                  value: Text(
                    _validRate
                        ? _formatCurveLabel(_curveType, _rate!)
                        : CntFormat.missing,
                  ),
                ),
                if (_validRate && _curveType != YieldCurveType.prefixado)
                  Text(
                    'Simulação com referências fixas de CDI '
                    '(${CntFormat.percent(settings.cdiFallbackPct)}) e IPCA '
                    '(${CntFormat.percent(settings.ipcaFallbackPct)}).',
                    style: context.cntText.caption.copyWith(
                      color: context.cnt.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (pause != null)
            CntNotice(type: CntNoticeType.info, message: pause)
          else if (saveError != null)
            CntNotice(
              type: CntNoticeType.error,
              title: 'Não foi possível salvar o produto',
              message: saveError,
            ),
          CntActionBar(
            busyMessage: saving ? 'Gravando o produto na carteira…' : null,
            secondary: CntButton.quiet(
              label: 'Cancelar',
              onPressed: saving ? null : () => Navigator.of(context).maybePop(),
            ),
            primary: CntButton(
              label: 'Salvar produto',
              icon: CntIcons.register,
              loading: saving,
              loadingLabel: 'Salvando…',
              onPressed: loading || pause != null ? null : _save,
            ),
          ),
        ],
      ),
    );
  }

  Widget _products(
    BuildContext context,
    PortfolioView state, {
    required bool loading,
  }) {
    final products = state.snapshot.customProducts;
    final failure = !state.unavailable
        ? null
        : CntLoadFailure(
            subject: 'os produtos',
            stale: products.isNotEmpty,
            onRetry: () => context.read<PortfolioRefresh>().retry(
              context.read<PortfolioFeed>().state,
            ),
          );
    final positions = {
      for (final asset in state.snapshot.assets) asset.ticker: asset,
    };
    return CntSectionCard(
      embedded: true,
      title: 'Produtos cadastrados',
      count: products.isEmpty ? null : products.length,
      child: loading
          ? const CntAreaSkeleton.custom(
              label: 'Carregando produtos',
              child: CntShapedSkeleton.lines(count: 3),
            )
          : products.isEmpty
          ? failure ??
                const CntEmptyState(
                  title: 'Nenhum produto cadastrado',
                  message: 'Preencha acima os dados do primeiro produto.',
                )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                ?failure,
                for (final product in products)
                  CntLinkCard(
                    icon: LucideIcons.briefcase,
                    title: '${product.code} · ${product.name}',
                    subtitle: [
                      customCategoryLabels[product.category] ??
                          product.category,
                      product.institution,
                      _formatCurveLabel(product.curveType, product.rateValue),
                      positions[product.code]?.pricingLabel ??
                          'Sem avaliação da posição',
                    ].join(' · '),
                    value: Text(
                      'Registrar aporte',
                      style: context.cntText.labelStrong.copyWith(
                        color: context.cnt.primary,
                      ),
                    ),
                    onTap: () => _contribute(product),
                  ),
              ],
            ),
    );
  }

  /// O registro abre no lugar do painel. Com um cadastro começado, o painel
  /// pergunta antes e continua aberto.
  Future<void> _contribute(CustomProductEntity product) async {
    final navigator = Navigator.of(context), route = ModalRoute.of(context);
    final root = navigator == Navigator.of(context, rootNavigator: true);
    await navigator.maybePop();
    if (route?.isActive == true || !navigator.mounted) return;
    await QuickComposerSheet.show(
      navigator.context,
      useRootNavigator: root,
      initialTicker: product.code,
      initialAssetClass: AssetClass.previdenciaOutros,
    );
  }
}
