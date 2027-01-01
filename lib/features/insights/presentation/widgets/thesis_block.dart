import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_ai_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/thesis_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_ai_text.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Por que a pessoa tem o ativo, e como a frase ficou diante do último dado
/// público. Só para ativo da carteira.
class ThesisBlock extends StatefulWidget {
  const ThesisBlock(
    this.view, {
    super.key,
    required this.onSave,
    required this.onDelete,
    required this.onCheck,
    required this.onRetry,
    this.onCancel,
    this.draft,
  });

  final ThesisView view;
  final ValueChanged<String> onSave;
  final VoidCallback onDelete;

  /// Confere de novo, mesmo sem balanço novo.
  final VoidCallback onCheck;

  /// Lê as teses de novo.
  final VoidCallback onRetry;

  /// Fechou o campo sem gravar: o aviso da última tentativa não vale mais.
  final VoidCallback? onCancel;

  /// O texto com que o campo abre, no lugar da tese gravada.
  final String? draft;

  @override
  State<ThesisBlock> createState() => _ThesisBlockState();
}

class _ThesisBlockState extends State<ThesisBlock> {
  late final _text = TextEditingController(text: widget.draft);
  late bool _editing = widget.draft != null;
  String? _error;

  @override
  void didUpdateWidget(ThesisBlock old) {
    super.didUpdateWidget(old);
    // Só a gravação confirmada fecha o campo. Recusada, o texto continua.
    if (old.view case ThesisViewReady(save: ThesisSave.saving)) {
      if (widget.view case ThesisViewReady(save: ThesisSave.idle, thesis: _?)) {
        _editing = false;
      }
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _edit(Thesis thesis) => setState(() {
    _text.text = thesis.text;
    _error = null;
    _editing = true;
  });

  void _save() {
    final text = _text.text.trim();
    // O campo conta letras, e a API conta unidades: um emoji vale duas ou mais.
    final error = text.isEmpty
        ? ThesisCopy.empty
        : text.length > Thesis.maxLength
        ? ThesisCopy.tooLong
        : null;
    setState(() => _error = error);
    if (error == null) widget.onSave(text);
  }

  Future<void> _delete() async {
    final sure = await showCntDialog<bool>(
      context: context,
      builder: (_) => const CntActionDialog(
        title: ThesisCopy.deleteQuestion,
        content: Text(ThesisCopy.deleteMessage),
        action: ThesisCopy.delete,
        destructive: true,
      ),
    );
    if (sure == true && mounted) widget.onDelete();
  }

  @override
  Widget build(BuildContext context) => switch (widget.view) {
    ThesisViewLoading() => const CntSectionCard(
      embedded: true,
      title: ThesisCopy.title,
      loadingPlaceholder: CntReadingWidth(
        child: CntShapedSkeleton.lines(count: 3),
      ),
      child: SizedBox.shrink(),
    ),
    ThesisViewFailure(:final retrying) => CntSectionCard(
      embedded: true,
      title: ThesisCopy.title,
      child: CntLoadFailure(
        subject: ThesisCopy.subject,
        size: CntStateSize.inline,
        retrying: retrying,
        onRetry: widget.onRetry,
      ),
    ),
    final ThesisViewReady view => switch (view.thesis) {
      final thesis? when !_editing => _saved(view, thesis),
      _ => _form(view),
    },
  };

  Widget _form(ThesisViewReady view) {
    final saving = view.save == ThesisSave.saving, thesis = view.thesis;
    final conflict = view.save == ThesisSave.conflict && thesis != null;
    return CntSectionCard(
      embedded: true,
      title: ThesisCopy.title,
      child: CntReadingWidth(
        child: insightStack([
          if (conflict) ...[
            const CntNotice(
              type: CntNoticeType.warning,
              message: ThesisCopy.conflict,
            ),
            Text(ThesisCopy.currentVersion, style: context.cntText.label),
            Text(thesis.text, style: context.cntText.body),
          ],
          CntTextField(
            label: ThesisCopy.question,
            controller: _text,
            hint: ThesisCopy.hint,
            helper: ThesisCopy.privacy,
            error: _error,
            minLines: 2,
            maxLines: 5,
            enabled: !saving,
            inputFormatters: [
              LengthLimitingTextInputFormatter(Thesis.maxLength),
            ],
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          if (view.save == ThesisSave.failed)
            const CntNotice(
              type: CntNoticeType.error,
              message: ThesisCopy.saveFailed,
            ),
          if (view.save == ThesisSave.tooMany)
            const CntNotice(
              type: CntNoticeType.warning,
              message: ThesisCopy.tooMany,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: CntSpace.x2,
              runSpacing: CntSpace.x2,
              children: [
                CntButton.secondary(
                  label: view.save == ThesisSave.failed
                      ? 'Tentar de novo'
                      : ThesisCopy.save,
                  loading: saving,
                  onPressed: _save,
                ),
                if (thesis != null)
                  CntButton.quiet(
                    label: ThesisCopy.cancel,
                    onPressed: saving
                        ? null
                        : () {
                            setState(() => _editing = false);
                            widget.onCancel?.call();
                          },
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _saved(ThesisViewReady view, Thesis thesis) {
    final t = context.cntText, check = thesis.check, ai = view.ai;
    final checking = ai.status == InsightAiStatus.loading;
    return CntSectionCard(
      embedded: true,
      title: ThesisCopy.title,
      child: insightStack([
        CntReadingWidth(child: Text(thesis.text, style: t.bodyStrong)),
        if (check != null) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ThesisStatusBadge(check.status),
          ),
          if (check.reason case final reason?)
            InsightAiText(signature: InsightAiCopy.label, child: Text(reason)),
          Text(
            ThesisCopy.checked(check),
            style: t.caption.copyWith(color: context.cnt.textSecondary),
          ),
        ],
        ?InsightAiNotice.optional(
          ai,
          subject: ThesisCopy.checkSubject,
          onRetry: widget.onCheck,
        ),
        Wrap(
          spacing: CntSpace.x2,
          runSpacing: CntSpace.x1,
          children: [
            if (checking || ai.status == InsightAiStatus.ready)
              CntButton.ghost(
                label: ThesisCopy.checkAgain,
                size: CntControlSize.sm,
                icon: CntIcons.refresh,
                loading: checking,
                loadingLabel: ThesisCopy.checking,
                onPressed: widget.onCheck,
              ),
            CntButton.quiet(
              label: ThesisCopy.edit,
              size: CntControlSize.sm,
              icon: CntIcons.edit,
              onPressed: () => _edit(thesis),
            ),
            CntButton.quiet(
              label: ThesisCopy.delete,
              size: CntControlSize.sm,
              icon: CntIcons.delete,
              onPressed: _delete,
            ),
          ],
        ),
      ]),
    );
  }
}

/// A situação da tese, em texto e glifo.
class ThesisStatusBadge extends StatelessWidget {
  const ThesisStatusBadge(this.status, {super.key});

  final ThesisStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      ThesisStatus.standing => (CntTone.positive, CntIcons.success),
      ThesisStatus.doubtful => (CntTone.warning, CntIcons.warning),
      ThesisStatus.broken => (CntTone.negative, CntIcons.error),
      ThesisStatus.noData => (CntTone.neutral, CntIcons.info),
    };
    return CntBadge(ThesisCopy.status(status), tone: tone, icon: icon);
  }
}
