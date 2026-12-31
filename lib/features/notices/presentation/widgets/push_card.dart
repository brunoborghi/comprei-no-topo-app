import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Notificações deste aparelho, na aba Alertas.
class PushCard extends StatelessWidget {
  const PushCard({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<PushCubit, PushState>(
    builder: (context, state) {
      final push = context.read<PushCubit>();
      final (title, message, action) = switch (state.status) {
        PushStatus.unknown => (null, '', null),
        PushStatus.unsupported => (
          'Avisos no app',
          'Os alertas disparados ficam em Avisos, no sino do topo. Este '
              'aparelho não recebe notificações do app.',
          null,
        ),
        PushStatus.denied => (
          'Notificações bloqueadas',
          push.isWeb
              ? 'Para receber, permita as notificações deste site nas '
                    'configurações do navegador. Os alertas disparados '
                    'continuam em Avisos.'
              : 'Para receber, permita as notificações do Comprei no Topo nas '
                    'configurações do Android. Os alertas disparados continuam '
                    'em Avisos.',
          null,
        ),
        PushStatus.off => (
          'Receba os alertas com o app fechado',
          'O aparelho mostra uma notificação quando um alerta dispara, só com '
              'dados de mercado. O alerta também fica em Avisos.',
          CntButton.ghost(
            label: 'Ativar notificações',
            size: CntControlSize.sm,
            loading: state.busy,
            loadingLabel: 'Ativando…',
            onPressed: push.enable,
          ),
        ),
        PushStatus.on => (
          'Notificações ativadas',
          'Este aparelho avisa quando um alerta dispara.',
          CntButton.ghost(
            label: 'Desativar',
            size: CntControlSize.sm,
            loading: state.busy,
            loadingLabel: 'Desativando…',
            onPressed: push.disable,
          ),
        ),
      };
      if (title == null) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          CntNotice(
            type: state.status == PushStatus.denied
                ? CntNoticeType.warning
                : CntNoticeType.info,
            title: title,
            message: message,
            action: action,
          ),
          if (state.error case final error?)
            CntNotice(type: CntNoticeType.error, message: error),
        ],
      );
    },
  );
}
