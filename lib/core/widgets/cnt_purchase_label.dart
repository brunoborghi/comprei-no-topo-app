import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O que se lê sobre um alfinete ou sobre um movimento nas velas: data,
/// quantidade, preço e a variação desde então. A quantidade e o preço somem com
/// os valores ocultos.
class CntPurchaseLabel extends StatelessWidget {
  const CntPurchaseLabel({
    super.key,
    this.name = 'Compra',
    this.plural = 'compras',
    required this.date,
    this.until,
    this.quantity,
    this.price,
    this.currency = CntCurrency.brl,
    this.changePct,
    this.nearTop = false,
    this.count = 1,
    this.nearTopCount = 0,
    this.playful = true,
  });

  /// O movimento, no singular e no plural.
  final String name, plural;
  final DateTime date;

  /// Fim do período de um grupo.
  final DateTime? until;
  final double? quantity, price;
  final CntCurrency currency;
  final double? changePct;
  final bool nearTop;
  final int count, nearTopCount;

  /// Tom descontraído: a compra perto da máxima abre com a frase da marca.
  final bool playful;

  static String _day(DateTime at) =>
      CntFormat.dateBr(at.toIso8601String().substring(0, 10));

  String get _when {
    final end = until;
    return end == null || end == date
        ? _day(date)
        : '${_day(date)} a ${_day(end)}';
  }

  String get _what => count > 1 ? '$count $plural' : name;

  String _paid({required bool masked}) {
    final each = price, amount = quantity;
    if (each == null) return '';
    final cost = masked
        ? '${currency.symbol} •••••'
        : currency == CntCurrency.usd
        ? CntFormat.usd(each)
        : CntFormat.brl(each);
    final units = amount == null
        ? null
        : masked
        ? '•••••'
        : CntFormat.quantity(amount);
    return units == null
        ? cost
        : count > 1
        ? '$units a $cost em média'
        : '$units a $cost';
  }

  /// A mesma leitura em uma linha, para o leitor de tela e para onde não cabe
  /// uma etiqueta.
  String spoken({required bool masked}) => [
    '$_what em $_when',
    if (price != null)
      masked ? 'quantidade e preço ocultos' : _paid(masked: false),
    if (changePct case final change?)
      '${CntFormat.percent(change, showPlusSign: true)} desde então',
    if (count > 1 && nearTopCount > 0)
      '$nearTopCount perto da máxima de 52 semanas'
    else if (nearTop)
      'perto da máxima de 52 semanas',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final caption = t.caption.copyWith(color: c.textSecondary);
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    return Semantics(
      label: spoken(masked: masked),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x0_5,
        children: [
          if (nearTop && playful)
            Text('Você comprou aqui', style: t.labelStrong),
          Text('$_what · $_when', style: caption),
          if (price != null)
            masked
                ? Text.rich(maskedSpan(_paid(masked: true), t.tableValue))
                : Text(_paid(masked: false), style: t.tableValue),
          if (changePct != null) CntDelta(changePct, period: 'desde então'),
          if (count > 1 && nearTopCount > 0)
            Text('$nearTopCount perto da máxima', style: caption),
        ],
      ),
    );
  }
}
