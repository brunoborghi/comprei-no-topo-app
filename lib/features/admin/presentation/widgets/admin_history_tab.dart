import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_history_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_setting_labels.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Quem mudou a configuração, o quê e quando. A mais recente vem primeiro.
class AdminHistoryTab extends StatefulWidget {
  const AdminHistoryTab({super.key});

  @override
  State<AdminHistoryTab> createState() => _AdminHistoryTabState();
}

class _AdminHistoryTabState extends State<AdminHistoryTab> {
  void _load() => context.read<AdminHistoryCubit>().load();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AdminHistoryCubit, AdminHistoryState>(
        builder: (context, state) => switch (state) {
          AdminHistoryLoading() => const AdminLoading(
            titles: ['Alterações'],
            label: 'Carregando o histórico',
          ),
          AdminHistoryFailed(:final failure, :final retrying) => CntLoadFailure(
            subject: 'o histórico',
            cause: failure.message,
            retrying: retrying,
            onRetry: _load,
          ),
          AdminHistoryReady(:final revisions) when revisions.isEmpty =>
            const CntEmptyState(
              title: 'Nenhuma alteração',
              message: 'As mudanças feitas na aba Configuração aparecem aqui.',
            ),
          final AdminHistoryReady ready => _content(ready),
        },
      );

  Widget _content(AdminHistoryReady ready) => AdminSections(
    children: [
      if (ready.failure case final failure?)
        CntLoadFailure(
          subject: 'o histórico',
          cause: failure.message,
          stale: true,
          onRetry: _load,
        ),
      CntSectionCard(
        title: 'Alterações',
        subtitle: 'Só da configuração. As listas de acesso não têm histórico.',
        footer: ready.hasMore
            ? Align(
                child: CntButton.ghost(
                  label: 'Carregar mais',
                  loading: ready.loadingMore,
                  loadingLabel: 'Carregando…',
                  onPressed: context.read<AdminHistoryCubit>().more,
                ),
              )
            : ready.capped
            ? Text(
                'São as ${ready.revisions.length} mais recentes. O servidor não devolve as anteriores.',
                style: context.cntText.caption.copyWith(
                  color: context.cnt.textSecondary,
                ),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, revision) in ready.revisions.indexed)
              _Revision(
                revision,
                key: ValueKey(revision.revision),
                divider: i < ready.revisions.length - 1,
              ),
          ],
        ),
      ),
    ],
  );
}

class _Revision extends StatelessWidget {
  const _Revision(this.revision, {super.key, required this.divider});
  final SettingsRevision revision;
  final bool divider;

  static String _value(String key, Object? value) =>
      value == null ? 'sem valor da plataforma' : settingText(key, value);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final at = revision.updatedAt;
    return CntDataRow(
      divider: divider,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          Row(
            spacing: CntSpace.x3,
            children: [
              Expanded(
                child: Text(
                  '${at == null ? 'Data não informada' : CntFormat.dateTimeBr(at)}'
                  ' · ${revision.updatedBy ?? 'autor não informado'}',
                  style: t.bodyStrong,
                ),
              ),
              CntBadge('Revisão ${revision.revision}'),
            ],
          ),
          for (final change in revision.changes)
            Text.rich(
              TextSpan(
                text: '${settingName(change.key)}: ',
                style: t.label.copyWith(color: c.textPrimary),
                children: [
                  TextSpan(
                    text: 'de ${_value(change.key, change.before)} para ',
                    style: t.label.copyWith(color: c.textSecondary),
                  ),
                  TextSpan(
                    text: _value(change.key, change.after),
                    style: t.labelStrong.copyWith(color: c.textPrimary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
