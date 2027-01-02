import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/street_texts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// "Confirmar nova biometria", na aba Segurança. Só em rede segura, e só
/// enquanto há o que confirmar.
class StreetBiometricsNotice extends StatefulWidget {
  const StreetBiometricsNotice({super.key});

  @override
  State<StreetBiometricsNotice> createState() => _StreetBiometricsNoticeState();
}

class _StreetBiometricsNoticeState extends State<StreetBiometricsNotice> {
  ({CntNoticeType type, String message})? _answer;

  Future<void> _confirm() async {
    setState(() => _answer = null);
    final result = await context.read<StreetCubit>().confirmBiometrics();
    if (!mounted) return;
    setState(
      () => _answer = switch (result.failureOrNull) {
        null => (
          type: CntNoticeType.success,
          message: StreetTexts.biometricsConfirmed,
        ),
        // Cancelar não é erro.
        AuthFailure(isCancelled: true) => null,
        final failure => (type: CntNoticeType.error, message: failure.message),
      },
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<StreetCubit, StreetStateView>(
        builder: (_, state) {
          final pending =
              state.status == StreetStatus.home && state.biometricsChanged;
          final answer = _answer;
          if (!pending && answer == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: CntSpace.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x2,
              children: [
                if (pending)
                  CntNotice(
                    type: CntNoticeType.warning,
                    message: StreetTexts.biometricsChanged,
                    action: CntButton.ghost(
                      label: StreetTexts.confirmBiometrics,
                      size: CntControlSize.sm,
                      loading: state.busy,
                      onPressed: _confirm,
                    ),
                  ),
                if (answer != null)
                  CntNotice(type: answer.type, message: answer.message),
              ],
            ),
          );
        },
      );
}
