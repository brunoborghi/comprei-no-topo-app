import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_access_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Quem entra e quem administra. O que vem do deploy e o próprio e-mail ficam
/// travados, com o motivo.
class AdminAccessTab extends StatefulWidget {
  const AdminAccessTab({super.key});

  @override
  State<AdminAccessTab> createState() => _AdminAccessTabState();
}

class _AdminAccessTabState extends State<AdminAccessTab> {
  void _load() => context.read<AdminAccessCubit>().load();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AdminAccessCubit, AdminAccessState>(
        listenWhen: (before, now) =>
            now is AdminAccessReady &&
            now.outcome != null &&
            before is AdminAccessReady &&
            before.saving,
        listener: (context, state) {
          final (type, message) = _toast((state as AdminAccessReady).outcome!);
          ScaffoldMessenger.of(context)
              .showSnackBar(cntSnackBar(message, type: type));
        },
        builder: (context, state) => switch (state) {
          AdminAccessLoading() => const AdminLoading(
            titles: ['Liberados', 'Administradores'],
            label: 'Carregando as listas de acesso',
          ),
          AdminAccessFailed(:final failure, :final retrying) => CntLoadFailure(
            subject: 'as listas de acesso',
            cause: failure.message,
            retrying: retrying,
            onRetry: _load,
          ),
          final AdminAccessReady ready => _content(ready),
        },
      );

  static (CntNoticeType, String) _toast(AccessOutcome outcome) =>
      switch (outcome) {
        AccessSaved() => (CntNoticeType.success, 'Acesso atualizado.'),
        AccessConflict(reloaded: true) => (
          CntNoticeType.warning,
          'As listas mudaram antes de você salvar. Nada foi gravado. Confira a versão atual e repita.',
        ),
        AccessConflict() => (
          CntNoticeType.warning,
          'As listas mudaram antes de você salvar. Nada foi gravado. Abra a aba de novo para ver a versão atual.',
        ),
        AccessFromDeploy() => (
          CntNoticeType.warning,
          'O deploy está no comando do acesso. Nada foi gravado.',
        ),
        AccessRefused(:final code) => (
          CntNoticeType.error,
          switch (code) {
            'self_removal' => 'Você não pode retirar o próprio acesso.',
            'bad_format' => 'O servidor não aceitou o formato do e-mail.',
            'too_many' => 'A lista chegou ao limite de e-mails.',
            'cross_check' =>
              'Quem administra também precisa estar entre os liberados.',
            _ => 'O servidor não aceitou a mudança.',
          },
        ),
        AccessSaveFailed(:final failure) => (
          CntNoticeType.error,
          failure.message,
        ),
      };

  static String _time(Duration duration) => duration.inMinutes < 60
      ? CntFormat.plural(duration.inMinutes, 'minuto', 'minutos')
      : CntFormat.plural(duration.inHours, 'hora', 'horas');

  Widget _content(AdminAccessReady ready) {
    final lists = ready.lists;
    final allowed = _AccessCard(
      key: const ValueKey('admin-liberados'),
      role: AccessRole.allowed,
      title: 'Liberados',
      subtitle: 'Quem pode entrar no app.',
      ready: ready,
    );
    final admins = _AccessCard(
      key: const ValueKey('admin-administradores'),
      role: AccessRole.admins,
      title: 'Administradores',
      subtitle:
          'Quem pode abrir esta página. Incluir aqui também libera a entrada.',
      ready: ready,
    );
    return AdminSections(
      children: [
        CntReadingWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: [
              if (ready.readOnly)
                const CntNotice(
                  type: CntNoticeType.info,
                  title: 'O deploy está no comando',
                  message: 'A API usa só as listas do deploy. Aqui elas ficam para leitura.',
                ),
              CntNotice(
                type: CntNoticeType.info,
                title: 'Quando a mudança vale',
                message:
                    'A retirada vale em até ${_time(lists.takesEffect)}. '
                    'O acesso já em curso termina em até ${_time(lists.tokenLifetime)}.',
              ),
              const CntNotice(
                type: CntNoticeType.warning,
                title: 'A carteira ainda depende do deploy',
                message: 'Quem for liberado só por aqui entra no app, mas ainda não lê a própria carteira direto do banco. As regras do banco são publicadas com o deploy.',
              ),
            ],
          ),
        ),
        if (ready.staleFailure case final failure?)
          CntLoadFailure(
            subject: 'as listas de acesso',
            cause: failure.message,
            stale: true,
            onRetry: _load,
          ),
        LayoutBuilder(
          builder: (context, box) {
            final gap = context.cntDensity.sectionGap;
            final scale = MediaQuery.textScalerOf(context).scale(1);
            if (box.maxWidth < 880 * scale) {
              return AdminSections(children: [allowed, admins]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                Expanded(child: allowed),
                Expanded(child: admins),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AccessCard extends StatefulWidget {
  const _AccessCard({
    super.key,
    required this.role,
    required this.title,
    required this.subtitle,
    required this.ready,
  });

  final AccessRole role;
  final String title, subtitle;
  final AdminAccessReady ready;

  @override
  State<_AccessCard> createState() => _AccessCardState();
}

class _AccessCardState extends State<_AccessCard> {
  final _email = TextEditingController();
  final _focus = FocusNode(debugLabel: 'E-mail a incluir');
  String? _error;

  /// O e-mail enviado. O campo só se limpa quando ele entra na lista.
  String? _sent;

  bool get _admins => widget.role == AccessRole.admins;
  List<AccessEntry> get _entries =>
      _admins ? widget.ready.lists.admins : widget.ready.lists.allowed;

  @override
  void didUpdateWidget(_AccessCard old) {
    super.didUpdateWidget(old);
    final sent = _sent;
    if (sent == null || widget.ready.saving) return;
    _sent = null;
    if (_entries.any((entry) => entry.email == sent)) _email.clear();
  }

  @override
  void dispose() {
    _email.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _include() {
    final cubit = context.read<AdminAccessCubit>();
    final problem = cubit.problemOf(widget.role, _email.text);
    setState(
      () => _error = switch (problem) {
        AccessProblem.format =>
          'Informe um e-mail completo, como nome@exemplo.com',
        AccessProblem.repeated => 'Este e-mail já está na lista',
        null => null,
      },
    );
    if (problem != null) return focusInvalidField(_focus);
    _sent = _email.text.trim().toLowerCase();
    cubit.include(widget.role, _email.text);
  }

  Future<void> _remove(AccessEntry entry) async {
    final cubit = context.read<AdminAccessCubit>();
    final both = !_admins && widget.ready.administers(entry.email);
    final sure = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: _admins ? 'Retirar da administração?' : 'Retirar o acesso?',
        content: Text(
          _admins
              ? '${entry.email} deixa de administrar, mas continua entrando no app.'
              : both
              ? '${entry.email} deixa de entrar no app e também de administrar.'
              : '${entry.email} deixa de entrar no app.',
        ),
        action: 'Retirar',
        destructive: true,
      ),
    );
    if (sure == true && !cubit.isClosed) {
      await cubit.remove(widget.role, entry.email);
    }
  }

  static String _reason(AccessLock lock) => switch (lock) {
    AccessLock.self => 'É o seu e-mail. Outra pessoa precisa retirar.',
    AccessLock.deploy => 'Definido no deploy. Só muda por lá.',
    AccessLock.deployAdmin => 'Administra pelo deploy e precisa poder entrar.',
  };

  @override
  Widget build(BuildContext context) {
    final entries = _entries, ready = widget.ready;
    return CntSectionCard(
      title: widget.title,
      subtitle: widget.subtitle,
      count: entries.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          if (!ready.readOnly) _form(ready),
          if (entries.isEmpty)
            CntEmptyState(
              size: CntStateSize.inline,
              title: _admins ? 'Nenhum administrador' : 'Ninguém liberado',
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, entry) in entries.indexed)
                  _row(entry, divider: i < entries.length - 1),
              ],
            ),
        ],
      ),
    );
  }

  Widget _form(AdminAccessReady ready) => LayoutBuilder(
    builder: (context, box) {
      final field = CntTextField(
        label: _admins ? 'E-mail do administrador' : 'E-mail a liberar',
        controller: _email,
        focusNode: _focus,
        error: _error,
        hint: 'nome@exemplo.com',
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        enabled: !ready.saving,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _include(),
      );
      final button = CntButton.secondary(
        label: 'Incluir',
        icon: CntIcons.register,
        loading: ready.saving && _sent != null,
        loadingLabel: 'Incluindo…',
        onPressed: ready.saving ? null : _include,
      );
      if (box.maxWidth < 420 * MediaQuery.textScalerOf(context).scale(1)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [field, button],
        );
      }
      // O botão alinha com o campo, abaixo do rótulo e acima da mensagem.
      return Row(
        spacing: CntSpace.x3,
        children: [
          Expanded(child: field),
          button,
        ],
      );
    },
  );

  Widget _row(AccessEntry entry, {required bool divider}) {
    final ready = widget.ready;
    final lock = ready.lockOf(widget.role, entry);
    return CntDataRow(
      key: ValueKey(entry.email),
      divider: divider,
      child: Row(
        spacing: CntSpace.x3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x0_5,
              children: [
                Text(entry.email, style: context.cntText.bodyStrong),
                if (lock != null)
                  Text(
                    _reason(lock),
                    style: context.cntText.caption.copyWith(
                      color: context.cnt.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (lock != null)
            CntBadge(
              lock == AccessLock.self ? 'Você' : 'Deploy',
              tone: lock == AccessLock.self ? CntTone.neutral : CntTone.info,
            )
          else if (!ready.readOnly)
            CntIconButton(
              icon: CntIcons.delete,
              tooltip: 'Retirar ${entry.email}',
              onPressed: ready.saving ? null : () => _remove(entry),
            ),
        ],
      ),
    );
  }
}
