import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive overlay for Custom Products & Previdência matching
/// `openspec/_web_ref/src/components/CustomProductsModal.tsx` 1:1.
class CustomProductsOverlay extends StatefulWidget {
  const CustomProductsOverlay({super.key});

  static Future<void> show(BuildContext context) {
    return showCntAdaptivePanel<void>(
      context: context,
      closeLabel: 'Fechar produtos customizados',
      builder: (_) =>
          const SafeArea(top: false, child: CustomProductsOverlay()),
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
  String? _savingId;
  bool get _validRate {
    final v = double.tryParse(_rateCtrl.text.replaceAll(',', '.'));
    return v != null && v.isFinite && v >= 0 && v <= 500;
  }

  String _category = _categories.first;
  String _taxRegime = _taxRegimes.first;
  YieldCurveType _curveType = YieldCurveType.ipcaPlus;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _institutionCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  double get _parsedRate {
    final v = double.tryParse(_rateCtrl.text.replaceAll(',', '.')) ?? 0;
    return v.clamp(0, 500).toDouble();
  }

  String _formatCurveLabel(YieldCurveType type, double rate) {
    final f = rate.toStringAsFixed(2).replaceAll('.', ',');
    return switch (type) {
      YieldCurveType.prefixado => '$f% a.a. (Pré)',
      YieldCurveType.pctCdi => '$f% do CDI',
      YieldCurveType.ipcaPlus => 'IPCA + $f%',
      YieldCurveType.cdiPlus => 'CDI + $f%',
    };
  }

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
    if (context.read<PortfolioBloc>().state.snapshot.customProducts.any(
      (p) => p.code.trim().toUpperCase() == code,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Código já cadastrado. Use um código diferente para cada contrato.',
          ),
        ),
      );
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
    context.read<PortfolioBloc>().add(PortfolioCustomProductSaved(prod));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: isDesktop
            ? const BorderRadius.horizontal(left: Radius.circular(20))
            : const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Produtos não mapeados e Previdência',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Cadastre Previdência Privada (PGBL/VGBL), CDBs ou fundos com curva de juros anualizada.',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(LucideIcons.x, size: 18, color: c.textSecondary),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.borderSubtle),
          Expanded(
            child: BlocConsumer<PortfolioBloc, PortfolioState>(
              listener: (context, state) {
                if (_savingId == null) return;
                if (state.snapshot.customProducts.any(
                  (p) => p.id == _savingId,
                )) {
                  setState(() {
                    _savingId = null;
                    _nameCtrl.clear();
                    _codeCtrl.clear();
                    _institutionCtrl.clear();
                  });
                } else if (state.errorMessage != null) {
                  setState(() => _savingId = null);
                }
              },
              builder: (context, state) {
                final products = state.snapshot.customProducts;
                final positions = {
                  for (final asset in state.snapshot.assets)
                    asset.ticker: asset,
                };
                final loading =
                    (state.readInProgress ||
                        state.status == PortfolioLoadStatus.loading) &&
                    products.isEmpty;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Create Form
                    AbsorbPointer(
                      absorbing: loading || _savingId != null,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: c.elevated.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.borderSubtle, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.briefcase,
                                  size: 16,
                                  color: c.accent,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Cadastrar novo produto customizado',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            CntFieldWell(
                              label: 'Nome do produto',
                              child: TextField(
                                controller: _nameCtrl,
                                onChanged: (_) => setState(() {}),
                                style: context.cntText.body,
                                decoration: CntFieldWell.innerDecoration(
                                  context,
                                  hintText:
                                      'Ex.: SulAmérica Prestige Prev VGBL',
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: CntFieldWell(
                                    label: 'Código / Apelido',
                                    child: TextField(
                                      controller: _codeCtrl,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      style: context.cntText.bodySemiBold,
                                      decoration: CntFieldWell.innerDecoration(
                                        context,
                                        hintText: 'PREV-SULA',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CntFieldWell(
                                    label: 'Instituição',
                                    child: TextField(
                                      controller: _institutionCtrl,
                                      style: context.cntText.body,
                                      decoration: CntFieldWell.innerDecoration(
                                        context,
                                        hintText: 'XP, BTG, Itaú...',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Flex(
                              direction: isDesktop
                                  ? Axis.horizontal
                                  : Axis.vertical,
                              crossAxisAlignment: isDesktop
                                  ? CrossAxisAlignment.center
                                  : CrossAxisAlignment.stretch,
                              children: [
                                Flexible(
                                  flex: isDesktop ? 1 : 0,
                                  child: CntFieldWell(
                                    label: 'Categoria',
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _category,
                                        isExpanded: true,
                                        dropdownColor: c.elevated,
                                        style: context.cntText.body,
                                        items: [
                                          for (final cat in _categories)
                                            DropdownMenuItem(
                                              value: cat,
                                              child: Text(
                                                cat,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                        onChanged: (v) {
                                          if (v != null) {
                                            CntHaptics.selection();
                                            setState(() => _category = v);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10, height: 12),
                                Flexible(
                                  flex: isDesktop ? 1 : 0,
                                  child: CntFieldWell(
                                    label: 'Regime tributário',
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _taxRegime,
                                        isExpanded: true,
                                        dropdownColor: c.elevated,
                                        style: context.cntText.body,
                                        items: [
                                          for (final tr in _taxRegimes)
                                            DropdownMenuItem(
                                              value: tr,
                                              child: Text(
                                                tr,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                        onChanged: (v) {
                                          if (v != null) {
                                            CntHaptics.selection();
                                            setState(() => _taxRegime = v);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: CntFieldWell(
                                    label: 'Curva de juros',
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<YieldCurveType>(
                                        value: _curveType,
                                        isExpanded: true,
                                        dropdownColor: c.elevated,
                                        style: context.cntText.body,
                                        items: [
                                          for (final ct
                                              in YieldCurveType.values)
                                            DropdownMenuItem(
                                              value: ct,
                                              child: Text(
                                                ct.label,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                        onChanged: (v) {
                                          if (v != null) {
                                            CntHaptics.selection();
                                            setState(() => _curveType = v);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CntFieldWell(
                                    label: _curveType == YieldCurveType.pctCdi
                                        ? '% do CDI'
                                        : 'Taxa anual',
                                    suffixText:
                                        _curveType == YieldCurveType.pctCdi
                                        ? '% CDI'
                                        : '% a.a.',
                                    child: TextField(
                                      controller: _rateCtrl,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.,]'),
                                        ),
                                      ],
                                      onChanged: (_) => setState(() {}),
                                      style: context.cntText.tableValue,
                                      decoration: CntFieldWell.innerDecoration(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: c.card,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: 10,
                                runSpacing: 6,
                                children: [
                                  Text(
                                    'Parâmetro contratado',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _validRate
                                        ? _formatCurveLabel(
                                            _curveType,
                                            _parsedRate,
                                          )
                                        : '—',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: c.positive,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (!_validRate)
                              Text(
                                'Informe uma taxa entre 0 e 500.',
                                style: context.cntText.label.copyWith(
                                  color: c.negative,
                                ),
                              )
                            else if (_curveType != YieldCurveType.prefixado)
                              Text(
                                'Simulação com referências fixas de CDI (13,15%) e IPCA (4,50%).',
                                style: context.cntText.micro,
                              ),
                            if (state.errorMessage != null)
                              Text(
                                'Confira os dados da carteira antes de tentar novamente.',
                                style: context.cntText.label.copyWith(
                                  color: c.negative,
                                ),
                              ),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              onPressed:
                                  !loading &&
                                      _savingId == null &&
                                      _validRate &&
                                      _nameCtrl.text.trim().length >= 2
                                  ? () => _handleCreate(context, state.ownerId)
                                  : null,
                              icon: const Icon(LucideIcons.plus, size: 16),
                              label: Text(
                                _savingId == null
                                    ? 'Salvar produto no catálogo'
                                    : 'Salvando…',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Registered Custom Products List
                    Text(
                      loading
                          ? 'Produtos cadastrados'
                          : 'Produtos cadastrados (${products.length})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!loading && products.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: Text(
                          'Nenhum produto customizado cadastrado ainda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: c.textSecondary,
                          ),
                        ),
                      )
                    else
                      for (final prod
                          in loading
                              ? List<CustomProductEntity?>.filled(3, null)
                              : products) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (prod == null)
                                const CntAreaSkeleton.custom(
                                  label: 'Carregando produto',
                                  child: CntBone(.6, 16),
                                )
                              else
                                Text(
                                  '${prod.code} · ${prod.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              const SizedBox(height: 3),
                              if (prod == null)
                                const CntBone(.8, 14)
                              else
                                Text(
                                  '${prod.category} · ${prod.institution} · ${prod.taxRegime}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                              const SizedBox(height: 10),
                              Divider(height: 1, color: c.borderSubtle),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: prod == null
                                        ? const Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            spacing: 4,
                                            children: [
                                              CntBone(.7, 14),
                                              CntBone(.9, 14),
                                            ],
                                          )
                                        : Text(
                                            'Curva: ${_formatCurveLabel(prod.curveType, prod.rateValue)}'
                                            '\n${positions[prod.code]?.pricingLabel ?? "Sem avaliação da posição"}',
                                            style: CntTheme.monoNum(
                                              fontSize: 12,
                                              color: c.textSecondary,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (prod == null)
                                    const SizedBox(
                                      width: 90,
                                      child: CntBone(1, 14),
                                    )
                                  else
                                    CntPressable(
                                      borderRadius: BorderRadius.circular(6),
                                      haptic: CntHapticLevel.medium,
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        QuickComposerSheet.show(
                                          context,
                                          initialTicker: prod.code,
                                          initialAssetClass:
                                              AssetClass.previdenciaOutros,
                                        );
                                      },
                                      child: Text(
                                        '+ Lançar aporte',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: c.accent,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
