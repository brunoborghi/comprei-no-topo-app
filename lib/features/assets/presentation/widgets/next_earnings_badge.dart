import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/next_earnings_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O encaixe do próximo resultado, o último selo do cabeçalho do Raio-X. O
/// Raio-X só o chama para ação da B3. Nulo, não ocupa espaço.
Widget? nextEarningsSlot(String ticker) {
  final load = ScreenFactory.loadNextEarnings();
  return load == null
      ? null
      : NextEarningsBadge(ticker: ticker, load: load, key: ValueKey(ticker));
}

/// "Resultado em 24/02 · estimada". Só a data confirmada pela empresa vai sem
/// ressalva. O ano aparece quando não é o de [today].
String nextEarningsLabel(MarketEventEntity event, {required DateTime today}) {
  final date = CntFormat.dateBr(event.date);
  final sameYear = date.endsWith('/${today.year}');
  return [
    'Resultado em ${sameYear ? date.substring(0, 5) : date}',
    ?switch (event.confirmation) {
      'confirmed' => null,
      'estimated' => 'estimada',
      _ => 'a confirmar',
    },
  ].join(' · ');
}

/// O dono da leitura: uma por ativo, que o cabeçalho refeito não repete.
class NextEarningsBadge extends StatefulWidget {
  const NextEarningsBadge({
    super.key,
    required this.ticker,
    required this.load,
  });

  final String ticker;
  final LoadNextEarnings load;

  @override
  State<NextEarningsBadge> createState() => _NextEarningsBadgeState();
}

class _NextEarningsBadgeState extends State<NextEarningsBadge> {
  late final _cubit = NextEarningsCubit(widget.load);

  /// Largura aproximada do selo, enquanto a data não chega.
  static const _width = 160.0;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load(widget.ticker));
  }

  @override
  void didUpdateWidget(NextEarningsBadge old) {
    super.didUpdateWidget(old);
    if (old.ticker != widget.ticker) unawaited(_cubit.load(widget.ticker));
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NextEarningsCubit, NextEarningsState>(
        bloc: _cubit,
        builder: (context, state) => switch (state) {
          (event: final event?, loading: _) => CntBadge(
            nextEarningsLabel(event, today: clock.now()),
            variant: CntBadgeVariant.outline,
          ),
          (event: null, loading: true) => const CntSkeleton(
            width: _width,
            height: CntSpace.x6,
          ),
          _ => const SizedBox.shrink(),
        },
      );
}
