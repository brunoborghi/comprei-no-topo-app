import 'dart:async';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'assets_surfaces.dart';

/// As colunas da Tabela que a pessoa escolheu, na forma aberta de [BenchLayout].
/// Ficam no arranjo da conta. Sem [LayoutCubit] acima, só neste aparelho, e sem
/// ordem própria.
abstract final class BenchChoice {
  static bool ordered(BuildContext context) =>
      context.read<LayoutCubit?>() != null;

  /// Na montagem.
  static ScreenLayout of(BuildContext context, CntLens lens) {
    if (ordered(context)) {
      return BenchLayout.open(lens, context.arranged(BenchLayout.surface));
    }
    final columns = context.select<BenchCubit?, List<String>?>(
      (cubit) => cubit?.state.columns[lens],
    );
    return columns == null
        ? BenchLayout.standard(lens)
        : BenchLayout.fromDevice(lens, columns);
  }

  /// Num gesto. Nulo volta ao padrão da visão.
  static void save(BuildContext context, CntLens lens, ScreenLayout? next) {
    if (context.read<LayoutCubit?>() case final layouts?) {
      unawaited(
        layouts.save(CntLayoutForm.large, {
          BenchLayout.surface.keyFor(lens): next == null
              ? null
              : BenchLayout.toSave(lens, next),
        }),
      );
      return;
    }
    unawaited(
      context.read<BenchCubit?>()?.setColumns(
            lens,
            next == null
                ? null
                : [
                    for (final column in BenchLayout.columns(
                      next,
                      BenchColumn.values.toSet(),
                    ))
                      column.name,
                  ],
          ) ??
          Future.value(),
    );
  }

  /// Leva as colunas escolhidas neste aparelho para a conta de [ownerId], uma
  /// vez por conta. As do aparelho ficam onde estão.
  static void adoptDevice(BuildContext context, String ownerId) {
    final layouts = context.read<LayoutCubit?>();
    final chosen = context.read<BenchCubit?>()?.state.columns;
    final preferences = ScreenFactory.devicePreferences();
    if (layouts == null || chosen == null || preferences == null) return;
    final document = layouts.state.document;
    if (document.foreign) return;
    final moved = <String, ScreenLayout?>{};
    for (final MapEntry(key: lens, value: columns) in chosen.entries) {
      final event = 'tabela/$ownerId/${lens.value}';
      if (preferences.momentSeen(event)) continue;
      unawaited(preferences.markMomentSeen(event));
      final key = BenchLayout.surface.keyFor(lens);
      if (document.read(key, CntLayoutForm.large) != null) continue;
      final layout = BenchLayout.toSave(
        lens,
        BenchLayout.fromDevice(lens, columns),
      );
      if (layout != null) moved[key] = layout;
    }
    if (moved.isNotEmpty) unawaited(layouts.save(CntLayoutForm.large, moved));
  }
}
