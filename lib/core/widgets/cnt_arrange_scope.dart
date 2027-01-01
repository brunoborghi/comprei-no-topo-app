import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O arranjo na tela. Sem [LayoutCubit] acima vale o padrão, e sem
/// [ArrangeCubit] não há modo Organizar.
extension ArrangeContext on BuildContext {
  /// Na montagem: a tela está no modo Organizar.
  bool get arranging =>
      select<ArrangeCubit?, bool>((cubit) => cubit?.state.active ?? false);

  /// Na montagem: a visão. Sem [LensCubit], a padrão.
  CntLens get arrangeLens =>
      select<LensCubit?, CntLens?>((cubit) => cubit?.state) ?? CntLens.business;

  /// Na montagem: a forma em que o modo abriu ou, fora dele, a da janela.
  CntLayoutForm get arrangeForm =>
      select<ArrangeCubit?, CntLayoutForm?>(
        (cubit) =>
            cubit != null && cubit.state.active ? cubit.state.form : null,
      ) ??
      CntLayoutForm.forWidth(MediaQuery.sizeOf(this).width);

  /// Na montagem: o rascunho, o arranjo da pessoa ou o padrão, nesta ordem.
  ScreenLayout arranged(CntArrangeSurface surface) {
    final lens = arrangeLens, form = arrangeForm, key = surface.keyFor(lens);
    final draft = select<ArrangeCubit?, ScreenLayout?>(
      (cubit) => cubit?.state.draft(key),
    );
    final stored = select<LayoutCubit?, ScreenLayout?>(
      (cubit) => cubit?.state.read(key, form),
    );
    return draft ?? surface.resolve(lens, form, stored);
  }

  /// Num gesto: como [surface] estava ao entrar e o padrão dela.
  Map<String, ArrangeOrigin> arrangeOrigin(
    CntArrangeSurface surface,
    CntLayoutForm form,
  ) {
    final lens = read<LensCubit?>()?.state ?? CntLens.business;
    final key = surface.keyFor(lens);
    final stored = read<LayoutCubit?>()?.state.read(key, form);
    return {
      key: (
        base: surface.resolve(lens, form, stored),
        standard: surface.resolve(lens, form, null),
      ),
    };
  }

  /// Num gesto, com o modo aberto: muda o rascunho de [surface].
  void arrange(CntArrangeSurface surface, ScreenLayout next) {
    final cubit = read<ArrangeCubit>();
    final MapEntry(:key, :value) = arrangeOrigin(
      surface,
      cubit.state.form,
    ).entries.single;
    cubit.change(key, next, value);
  }
}

/// Parte fixa de uma tela: no modo Organizar não recebe toque, foco nem
/// leitura. A estrutura é a mesma fora dele, para nada ser montado de novo.
class CntArrangeInert extends StatelessWidget {
  const CntArrangeInert({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inert = context.arranging;
    return IgnorePointer(
      ignoring: inert,
      child: ExcludeFocus(
        excluding: inert,
        child: ExcludeSemantics(excluding: inert, child: child),
      ),
    );
  }
}

/// Parte fixa com abas ou indicadores que se organizam: a tela não a desliga no
/// modo, e quem a escreve põe o resto dela em [CntArrangeInert].
class CntArrangeLive extends StatelessWidget {
  const CntArrangeLive({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
