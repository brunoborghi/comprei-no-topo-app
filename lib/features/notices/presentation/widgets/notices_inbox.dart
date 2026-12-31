import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Abre a caixa de avisos em painel lateral, ou em folha no celular.
Future<void> showNoticesInbox(BuildContext context) => showCntRightDrawer<void>(
  context: context,
  title: 'Avisos',
  closeLabel: 'Fechar avisos',
  scrollBody: false,
  body: const NoticesInbox(),
);

/// A lista por dia, do mais novo ao mais antigo. O aviso só traz dado público
/// de mercado: aparece inteiro com os valores ocultos.
class NoticesInbox extends StatelessWidget {
  const NoticesInbox({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  /// Completa a margem do painel dentro da rolagem: fora dela, o recorte da
  /// lista cortaria o realce da linha.
  static const _margin = EdgeInsets.symmetric(horizontal: CntSpace.x3);

  /// O dia do aviso, no fuso do aparelho.
  static String dayLabel(DateTime at, DateTime now) {
    final day = at.toLocal(), today = now.toLocal();
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return switch (days) {
      0 => 'Hoje',
      1 => 'Ontem',
      _ => CntFormat.dateBr(day),
    };
  }

  /// Marca como lido e, com um ativo, fecha a caixa e abre o Raio-X.
  static void _open(BuildContext context, NoticeEntity notice) {
    if (!notice.isRead) {
      context.read<NoticesBloc>().add(NoticesMarkedRead([notice]));
    }
    final ticker = notice.ticker;
    final go = ticker == null
        ? null
        : CntPathOpener.actionOf(context, CntPathTarget.asset(ticker));
    if (go == null) return;
    Navigator.of(context).pop();
    go();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<NoticesBloc, NoticesState>(
    builder: (context, state) {
      final bloc = context.read<NoticesBloc>();
      final notices = state.notices;
      void retry() => bloc.add(const NoticesRetried());
      final error = state.loadError;
      if (notices.isEmpty && error != null) {
        return SingleChildScrollView(
          padding: _margin,
          child: CntLoadFailure(
            subject: 'os avisos',
            retrying: state.loading,
            onRetry: retry,
          ),
        );
      }
      final today = now();
      final top = [
        if (error != null)
          CntLoadFailure(
            subject: 'os avisos',
            stale: true,
            retrying: state.loading,
            onRetry: retry,
          ),
        if (state.actionError case final message?)
          CntNotice(type: CntNoticeType.error, message: message),
        if (state.unread > 0)
          Align(
            alignment: Alignment.centerRight,
            child: CntButton.ghost(
              label: 'Marcar todos como lidos',
              size: CntControlSize.sm,
              icon: LucideIcons.checkCheck,
              onPressed: () => bloc.add(NoticesMarkedRead(notices)),
            ),
          ),
      ];
      return CntPending(
        loading: state.loading && notices.isEmpty,
        label: 'Carregando avisos',
        placeholder: const _Waiting(),
        child: notices.isEmpty
            ? SingleChildScrollView(
                padding: _margin,
                child: CntEmptyState(
                  title: CntVoice.of(context).noNotices,
                  message:
                      'Quando um alerta disparar, ele aparece aqui. '
                      'Crie alertas em Explorar ativos.',
                ),
              )
            : ListView.builder(
                padding: _margin,
                itemCount: notices.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x2,
                      children: top,
                    );
                  }
                  final notice = notices[i - 1];
                  final day = dayLabel(notice.createdAt, today);
                  final first =
                      i == 1 ||
                      dayLabel(notices[i - 2].createdAt, today) != day;
                  return Column(
                    key: ValueKey(notice.id),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (first)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: CntSpace.x4,
                            bottom: CntSpace.x1,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(day, style: context.cntText.overline),
                          ),
                        )
                      else
                        const CntDivider(),
                      _NoticeRow(
                        notice,
                        onOpen: notice.isRead && notice.ticker == null
                            ? null
                            : () => _open(context, notice),
                        onDelete: () => bloc.add(NoticeDeleted(notice.id)),
                      ),
                    ],
                  );
                },
              ),
      );
    },
  );
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow(this.notice, {required this.onOpen, required this.onDelete});

  final NoticeEntity notice;
  final VoidCallback? onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final unread = !notice.isRead;
    final time = notice.createdAt.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return Row(
      spacing: CntSpace.x1,
      children: [
        Expanded(
          child: CntDataRow(
            divider: false,
            onTap: onOpen,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x3,
              children: [
                Icon(
                  unread ? LucideIcons.bellDot : LucideIcons.bell,
                  size: CntSize.iconLg,
                  color: unread ? c.primary : c.textSecondary,
                  semanticLabel: unread ? 'Não lido' : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: CntSpace.x0_5,
                    children: [
                      Text(notice.title, style: unread ? t.bodyStrong : t.body),
                      if (notice.body.isNotEmpty)
                        Text(
                          notice.body,
                          style: t.body.copyWith(color: c.textSecondary),
                        ),
                      Text(
                        '${two(time.hour)}:${two(time.minute)}',
                        style: t.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        CntIconButton(
          icon: LucideIcons.trash2,
          tooltip: 'Apagar aviso: ${notice.title}',
          onPressed: onDelete,
        ),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: NoticesInbox._margin,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x5,
      children: [
        for (var i = 0; i < 4; i++)
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [CntBone(.6, CntSpace.x4), CntBone(.9, CntSpace.x3)],
          ),
      ],
    ),
  );
}
