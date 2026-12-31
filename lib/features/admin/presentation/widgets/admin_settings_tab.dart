import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_settings_bloc.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_setting_labels.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_section.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_setting_editor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Todas as chaves, por grupo. Editar deixa a alteração pendente: quem grava é
/// [AdminSettingsBar].
class AdminSettingsTab extends StatefulWidget {
  const AdminSettingsTab({super.key});

  @override
  State<AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends State<AdminSettingsTab> {
  void _load() =>
      context.read<AdminSettingsBloc>().add(const AdminSettingsRequested());

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<AdminSettingsBloc, AdminSettingsState>(
    listenWhen: (before, now) =>
        now is AdminSettingsReady &&
        now.outcome != null &&
        (before is! AdminSettingsReady || before.outcome != now.outcome),
    listener: (context, state) {
      final (type, message) = _toast((state as AdminSettingsReady).outcome!);
      ScaffoldMessenger.of(context)
          .showSnackBar(cntSnackBar(message, type: type));
    },
    builder: (context, state) => switch (state) {
      AdminSettingsLoading() => const AdminLoading(
        titles: ['Tempos', 'Pregão'],
        label: 'Carregando a configuração',
      ),
      AdminSettingsFailed(:final failure, :final retrying) => CntLoadFailure(
        subject: 'a configuração',
        cause: failure.message,
        retrying: retrying,
        onRetry: _load,
      ),
      AdminSettingsReady(:final data) when data.settings.isEmpty =>
        CntEmptyState(
          kind: CntEmptyKind.unavailable,
          title: 'Nenhuma chave de configuração',
          message: 'O servidor respondeu sem chaves. Tente de novo em alguns minutos.',
          actionLabel: 'Tentar de novo',
          onAction: _load,
        ),
      final AdminSettingsReady ready => _content(ready),
    },
  );

  static (CntNoticeType, String) _toast(AdminSaveOutcome outcome) =>
      switch (outcome) {
        AdminSaveDone() => (
          CntNoticeType.success,
          'Configuração salva. A API adota os valores em até 1 minuto.',
        ),
        AdminSaveConflict() => (
          CntNoticeType.warning,
          'A configuração mudou antes de você salvar. Nada foi gravado.',
        ),
        AdminSaveFromDeploy() => (
          CntNoticeType.warning,
          'O deploy está no comando. Nada foi gravado.',
        ),
        AdminSaveRefused() => (
          CntNoticeType.error,
          'Há valores recusados. Nada foi gravado.',
        ),
        AdminSaveFailed(:final failure) => (
          CntNoticeType.error,
          failure.message,
        ),
      };

  Widget _content(AdminSettingsReady ready) {
    final groups = <String, List<AdminSetting>>{
      for (final group in settingGroups.keys) group: [],
    };
    for (final setting in ready.data.settings) {
      (groups[setting.group] ??= []).add(setting);
    }
    final notice = _notice(ready);
    return AdminSections(
      children: [
        ?notice,
        if (ready.staleFailure case final failure?)
          CntLoadFailure(
            subject: 'a configuração',
            cause: failure.message,
            stale: true,
            retrying: ready.refreshing,
            onRetry: _load,
          ),
        for (final MapEntry(key: group, value: settings) in groups.entries)
          if (settings.isNotEmpty)
            CntSectionCard(
              key: ValueKey('admin-grupo-$group'),
              title: groupName(group),
              count: settings.length,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, setting) in settings.indexed)
                    _SettingRow(
                      key: ValueKey(setting.key),
                      setting: setting,
                      divider: i < settings.length - 1,
                      pending: ready.pending.containsKey(setting.key),
                      next: ready.pending[setting.key],
                      problem: ready.refused[setting.key],
                      onEdit:
                          ready.data.fromDeploy ||
                              ready.saving ||
                              setting.type == SettingType.unknown
                          ? null
                          : () => _edit(setting, ready.pending[setting.key]),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Widget? _notice(AdminSettingsReady ready) {
    if (ready.data.fromDeploy) {
      return const CntReadingWidth(
        child: CntNotice(
          type: CntNoticeType.info,
          title: 'O deploy está no comando',
          message: 'A API ignora os valores gravados aqui e usa só os do deploy. As chaves ficam para leitura.',
        ),
      );
    }
    final (type, title, message) = switch (ready.outcome) {
      AdminSaveConflict(reloaded: false) => (
        CntNoticeType.warning,
        'A configuração mudou',
        'Outra pessoa gravou antes, e os valores atuais ainda não puderam ser lidos. Suas alterações continuam aqui.',
      ),
      AdminSaveConflict() when ready.pending.isEmpty => (
        CntNoticeType.info,
        'A configuração mudou',
        'Outra pessoa já gravou as mesmas alterações. Não há mais nada para salvar.',
      ),
      AdminSaveConflict() => (
        CntNoticeType.warning,
        'A configuração mudou',
        'Outra pessoa gravou antes. Os valores foram lidos de novo e suas alterações continuam aqui. Revise e salve outra vez.',
      ),
      AdminSaveRefused() => (
        CntNoticeType.error,
        'Há valores recusados',
        _refusedKeys(ready),
      ),
      AdminSaveFailed(:final failure) => (
        CntNoticeType.error,
        'Não foi possível salvar',
        '${failure.message} Suas alterações continuam aqui.',
      ),
      _ => (CntNoticeType.info, '', ''),
    };
    if (title.isEmpty) return null;
    return CntReadingWidth(
      child: CntNotice(type: type, title: title, message: message),
    );
  }

  static String _refusedKeys(AdminSettingsReady ready) {
    final names = ready.refused.keys.map(settingName).join(', ');
    return names.isEmpty
        ? 'O servidor não aceitou as alterações. Nada foi gravado.'
        : 'Corrija antes de salvar: $names.';
  }

  Future<void> _edit(AdminSetting setting, Object? pending) async {
    final bloc = context.read<AdminSettingsBloc>();
    final edit = await showSettingEditor(
      context,
      setting: setting,
      current: pending ?? setting.value,
    );
    if (edit == null || bloc.isClosed) return;
    final value = edit.value;
    bloc.add(
      value == null
          ? AdminSettingReset(setting.key)
          : AdminSettingEdited(setting.key, value),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    super.key,
    required this.setting,
    required this.divider,
    required this.pending,
    required this.next,
    required this.problem,
    required this.onEdit,
  });

  final AdminSetting setting;
  final bool divider, pending;

  /// O valor pendente. Nulo com [pending] volta ao padrão.
  final Object? next;
  final RefusedField? problem;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final quiet = t.caption.copyWith(color: c.textSecondary);
    final help = setting.type == SettingType.unknown
        ? 'Esta versão do app não sabe editar este tipo de valor.'
        : settingLabels[setting.key]?.help;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x0_5,
      children: [
        Text(settingName(setting.key), style: t.bodyStrong),
        if (help != null) CntReadingWidth(child: Text(help, style: quiet)),
      ],
    );
    Widget value(CrossAxisAlignment side, TextAlign align) => Column(
      crossAxisAlignment: side,
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x0_5,
      children: [
        Text(
          settingText(setting.key, setting.value),
          style: pending
              ? t.body.copyWith(color: c.textSecondary)
              : t.bodyStrong,
          textAlign: align,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (pending)
          Text(
            'Novo: ${pendingText(setting, next)}',
            style: t.bodyStrong.copyWith(color: c.primary),
            textAlign: align,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        if (problem case final problem?)
          Text(
            settingProblemText(setting, problem),
            style: t.caption.copyWith(color: c.negative),
            textAlign: align,
          ),
      ],
    );
    final origin = CntBadge(
      originName(setting.origin),
      tone: switch (setting.origin) {
        SettingOrigin.platform => CntTone.brand,
        SettingOrigin.env => CntTone.info,
        SettingOrigin.standard => CntTone.neutral,
      },
    );
    return CntDataRow(
      divider: divider,
      onTap: onEdit,
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          if (box.maxWidth < 620 * scale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x1_5,
              children: [
                copy,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x3,
                  children: [
                    Expanded(
                      child: value(CrossAxisAlignment.start, TextAlign.start),
                    ),
                    origin,
                  ],
                ),
              ],
            );
          }
          return Row(
            spacing: CntSpace.x6,
            children: [
              Expanded(flex: 5, child: copy),
              Expanded(
                flex: 4,
                child: value(CrossAxisAlignment.end, TextAlign.end),
              ),
              SizedBox(
                width: 88 * scale,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: origin,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

String pendingText(AdminSetting setting, Object? next) => next == null
    ? 'padrão, ${settingText(setting.key, setting.defaultValue)}'
    : settingText(setting.key, next);

/// Preso ao pé da página enquanto há alterações pendentes.
class AdminSettingsBar extends StatelessWidget {
  const AdminSettingsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminSettingsBloc>().state;
    if (state is! AdminSettingsReady) return const SizedBox.shrink();
    final count = state.pending.length;
    return CntActionBar(
      busyMessage: state.saving ? 'Salvando a configuração…' : null,
      leading: Semantics(
        liveRegion: true,
        child: Text(
          CntFormat.plural(count, 'alteração pendente', 'alterações pendentes'),
          style: context.cntText.bodyStrong,
        ),
      ),
      primary: CntButton(
        label: 'Revisar e salvar',
        loading: state.saving,
        loadingLabel: 'Salvando…',
        onPressed: () => _review(context, state),
      ),
      secondary: CntButton.quiet(
        label: 'Descartar',
        onPressed: state.saving ? null : () => _discard(context, count),
      ),
    );
  }

  static Future<void> _discard(BuildContext context, int count) async {
    final bloc = context.read<AdminSettingsBloc>();
    final sure = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: count == 1
            ? 'Descartar a alteração?'
            : 'Descartar as $count alterações?',
        content: const Text('Os valores em uso continuam como estão.'),
        action: 'Descartar',
        destructive: true,
      ),
    );
    if (sure == true && !bloc.isClosed) {
      bloc.add(const AdminSettingsDiscarded());
    }
  }

  static Future<void> _review(
    BuildContext context,
    AdminSettingsReady ready,
  ) async {
    final bloc = context.read<AdminSettingsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showCntRightDrawer<bool>(
      context: context,
      title: 'Revisar alterações',
      subtitle: 'Todas valem juntas. A API adota os valores em até 1 minuto.',
      body: _Review(ready),
      footer: Builder(
        builder: (context) => CntActionBar(
          primary: CntButton(
            label: ready.pending.length == 1
                ? 'Salvar 1 alteração'
                : 'Salvar ${ready.pending.length} alterações',
            onPressed: ready.refused.isEmpty
                ? () => Navigator.of(context).pop(true)
                : null,
          ),
          secondary: CntButton.quiet(
            label: 'Voltar',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
    if (sure != true || bloc.isClosed) return;
    final now = bloc.state;
    // O que se confirmou é o que estava à vista.
    if (now is AdminSettingsReady && now.data.revision == ready.data.revision) {
      bloc.add(const AdminSettingsSaveRequested());
    } else {
      messenger.showSnackBar(
        cntSnackBar(
          'A configuração mudou durante a revisão. Revise de novo.',
          type: CntNoticeType.warning,
        ),
      );
    }
  }
}

class _Review extends StatelessWidget {
  const _Review(this.ready);
  final AdminSettingsReady ready;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final changed = [
      for (final setting in ready.data.settings)
        if (ready.pending.containsKey(setting.key)) setting,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (ready.refused.isNotEmpty)
          const CntNotice(
            type: CntNoticeType.error,
            size: CntNoticeSize.sm,
            message: 'Corrija os valores marcados antes de salvar.',
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, setting) in changed.indexed)
              CntDataRow(
                divider: i < changed.length - 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x0_5,
                  children: [
                    Text(settingName(setting.key), style: t.bodyStrong),
                    Text(
                      setting.key,
                      style: t.caption.copyWith(color: c.textTertiary),
                    ),
                    Text(
                      'Atual: ${settingText(setting.key, setting.value)}',
                      style: t.body.copyWith(color: c.textSecondary),
                    ),
                    Text(
                      'Novo: ${pendingText(setting, ready.pending[setting.key])}',
                      style: t.bodyStrong,
                    ),
                    if (ready.refused[setting.key] case final problem?)
                      Text(
                        settingProblemText(setting, problem),
                        style: t.caption.copyWith(color: c.negative),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
