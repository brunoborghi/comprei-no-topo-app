import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Previdência, CDBs e fundos sem código de bolsa: o cadastro e a lista, de
/// onde se registra um aporte.
class CustomProductsOverlay extends StatefulWidget {
  const CustomProductsOverlay({super.key, this.unsaved});

  /// Avisa o painel de que há um cadastro começado.
  final ValueNotifier<bool>? unsaved;

  static Future<void> show(BuildContext context) {
    final unsaved = ValueNotifier(false);
    return showCntRightDrawer<void>(
      context: context,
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
  static const _categories = [
    'Previdência Privada (VGBL)',
    'Previdência Privada (PGBL)',
    'Renda Fixa Customizada',
    'Fundo de Investimento',
    'Outro',
  ];

  static const _taxRegimes = ['Regressivo', 'Progressivo', 'Isento', 'Padrão'];

  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _institutionCtrl = TextEditingController();
  final _rateCtrl = TextEditingController(text: '6,5');
  final _codeFocus = FocusNode(debugLabel: 'Código do produto');
  bool _duplicate = false;
  String? _savingId;
  bool _nameEdited = false;
  bool get _validRate {
    final v = double.tryParse(_rateCtrl.text.replaceAll(',', '.'));
    return v != null && v.isFinite && v >= 0 && v <= 500;
  }

  String _category = _categories.first;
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
    _nameCtrl.dispose();
    _codeFocus.dispose();
    _codeCtrl.dispose();
    _institutionCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  double get _parsedRate {
    final v = double.tryParse(_rateCtrl.text.replaceAll(',', '.')) ?? 0;
    return v.clamp(0, 500).toDouble();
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

  void _handleCreate(BuildContext context, String ownerId) {
    final cleanName = _nameCtrl.text.trim();
    if (cleanName.length < 2 || !_validRate || _savingId != null) return;

    final rawCode = _codeCtrl.text.trim().toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9_-]'),
      '',
    );
    final fallbackPrefix = cleanName
        .substring(0, cleanName.length >= 4 ? 4 : cleanName.length)
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), 'X');
    final finalCode = (rawCode.isNotEmpty ? rawCode : 'PREV-$fallbackPrefix');
    final code = finalCode.length > 18 ? finalCode.substring(0, 18) : finalCode;
    if (context.read<PortfolioFeed>().state.snapshot.customProducts.any(
      (p) => p.code.trim().toUpperCase() == code,
    )) {
      setState(() => _duplicate = true);
      focusInvalidField(_codeFocus);
      return;
    }
    final now = DateTime.now();

    final prod = CustomProductEntity(
      id: 'custom-$code',
      ownerId: ownerId,
      code: code,
      name: cleanName.length > 120 ? cleanName.substring(0, 120) : cleanName,
      category: _category,
      institution: _institutionCtrl.text.trim().isEmpty
          ? 'Instituição financeira'
          : _institutionCtrl.text.trim(),
      taxRegime: _taxRegime,
      curveType: _curveType,
      rateValue: _parsedRate,
      createdAt: now,
      updatedAt: now,
    );

    setState(() => _savingId = prod.id);
    context.read<PortfolioProducts>().saveCustomProduct(prod);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PortfolioFeed, PortfolioView>(
        listener: (context, state) {
          if (_savingId == null) return;
          if (state.snapshot.customProducts.any((p) => p.id == _savingId)) {
            setState(() {
              _savingId = null;
              _nameEdited = false;
              _duplicate = false;
              _nameCtrl.clear();
              _codeCtrl.clear();
              _institutionCtrl.clear();
            });
          } else if (state.errorMessage != null) {
            setState(() => _savingId = null);
          }
        },
        builder: (context, state) {
          final loading =
              (state.readInProgress ||
                  state.status == PortfolioLoadStatus.loading) &&
              state.snapshot.customProducts.isEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x6,
            children: [
              _form(context, state, loading: loading),
              _products(context, state, loading: loading),
            ],
          );
        },
      );

  Widget _form(
    BuildContext context,
    PortfolioView state, {
    required bool loading,
  }) {
    final saving = _savingId != null;
    final cdi = _curveType == YieldCurveType.pctCdi;
    return CntSectionCard(
      title: 'Novo produto',
      child: AbsorbPointer(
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
              textInputAction: TextInputAction.next,
              onBlur: () => setState(() => _nameEdited = true),
              onChanged: (_) => setState(() {
                if (_codeCtrl.text.trim().isEmpty) _duplicate = false;
              }),
              error: _nameEdited && _nameCtrl.text.trim().length < 2
                  ? 'Informe um nome com pelo menos 2 caracteres.'
                  : null,
            ),
            CntFieldPair(
              first: CntTextField(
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
              second: CntTextField(
                label: 'Instituição',
                hint: 'XP, BTG ou Itaú',
                optional: true,
                reserveMessage: false,
                controller: _institutionCtrl,
                textInputAction: TextInputAction.next,
              ),
            ),
            CntFieldPair(
              first: CntSelectField<String>(
                label: 'Categoria',
                value: _category,
                options: {for (final item in _categories) item: item},
                onChanged: (item) => setState(() => _category = item),
              ),
              second: CntSelectField<String>(
                label: 'Regime tributário',
                value: _taxRegime,
                options: {for (final item in _taxRegimes) item: item},
                onChanged: (item) => setState(() => _taxRegime = item),
              ),
            ),
            CntFieldPair(
              first: CntSelectField<YieldCurveType>(
                label: 'Curva de juros',
                value: _curveType,
                options: {
                  for (final type in YieldCurveType.values) type: type.label,
                },
                onChanged: (type) => setState(() => _curveType = type),
              ),
              second: CntTextField(
                label: cdi ? 'Percentual do CDI' : 'Taxa anual',
                suffix: cdi ? '% do CDI' : '% ao ano',
                reserveMessage: false,
                controller: _rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                ],
                onChanged: (_) => setState(() {}),
                error: _validRate ? null : 'Informe uma taxa entre 0 e 500.',
              ),
            ),
            CntKeyValue(
              label: 'Taxa contratada',
              value: Text(
                _validRate
                    ? _formatCurveLabel(_curveType, _parsedRate)
                    : CntFormat.missing,
              ),
            ),
            if (_validRate && _curveType != YieldCurveType.prefixado)
              Text(
                'Simulação com referências fixas de CDI (13,15%) e IPCA (4,50%).',
                style: context.cntText.caption.copyWith(
                  color: context.cnt.textSecondary,
                ),
              ),
            if (state.errorMessage != null)
              const CntNotice(
                type: CntNoticeType.error,
                message: 'Confira os dados da carteira e tente de novo.',
              ),
            CntButton(
              label: 'Salvar produto',
              icon: CntIcons.register,
              expand: true,
              loading: saving,
              loadingLabel: 'Salvando…',
              onPressed:
                  !loading && _validRate && _nameCtrl.text.trim().length >= 2
                  ? () => _handleCreate(context, state.ownerId)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _products(
    BuildContext context,
    PortfolioView state, {
    required bool loading,
  }) {
    final products = state.snapshot.customProducts;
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
          ? const CntEmptyState(
              title: 'Nenhum produto cadastrado',
              message: 'Preencha acima os dados do primeiro produto.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                for (final product in products)
                  CntLinkCard(
                    icon: LucideIcons.briefcase,
                    title: '${product.code} · ${product.name}',
                    subtitle: [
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
    CntHaptics.medium();
    await navigator.maybePop();
    if (route?.isActive == true || !navigator.mounted) return;
    await QuickComposerSheet.show(
      navigator.context,
      initialTicker: product.code,
      initialAssetClass: AssetClass.previdenciaOutros,
    );
  }
}
