import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:material_ui/material_ui.dart';

enum CntEmptyKind {
  /// Ainda não há dados: convida a começar.
  first(CntIcons.register, CntPinScene.inicio),

  /// O filtro escondeu tudo.
  filtered(CntIcons.filter, CntPinScene.paciencia, 'Limpar filtros'),

  /// Nada pendente. Um tique no lugar da arte, sem ação.
  done(CntIcons.success, null),

  /// A fonte não tem esse dado.
  unavailable(CntIcons.info, CntPinScene.paciencia),

  /// Valores ocultos.
  masked(CntIcons.hideValues, CntPinScene.paciencia, 'Mostrar valores');

  const CntEmptyKind(this.icon, this.scene, [this.actionLabel]);
  final IconData icon;
  final CntPinScene? scene;
  final String? actionLabel;
}

/// Tamanho de vazio e de falha.
enum CntStateSize {
  page(CntPinArtSize.section),
  section(CntPinArtSize.inline),

  /// Sem arte, com ícone e uma linha, para dentro de tabela e de card pequeno.
  inline(null);

  const CntStateSize(this.art);
  final CntPinArtSize? art;
}

/// Um lugar sem conteúdo. O título diz o estado ("Nenhum provento neste
/// período") e a frase diz o próximo passo.
class CntEmptyState extends StatelessWidget {
  const CntEmptyState({
    super.key,
    required this.title,
    this.message,
    this.kind = CntEmptyKind.first,
    this.size = CntStateSize.section,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  }) : assert(kind != CntEmptyKind.done || onAction == null),
       assert((secondaryLabel == null) == (onSecondary == null));

  final String title;
  final String? message;
  final CntEmptyKind kind;
  final CntStateSize size;

  /// Sem rótulo, vale o do tipo: "Limpar filtros" ou "Mostrar valores".
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel ?? kind.actionLabel;
    assert(onAction == null || label != null, 'A ação precisa de rótulo.');
    return CntStateLayout(
      size: size,
      title: title,
      message: message,
      icon: kind.icon,
      tone: kind == CntEmptyKind.done ? CntTone.positive : CntTone.neutral,
      scene: kind.scene,
      actions: [
        if (onAction != null)
          size == CntStateSize.inline
              ? CntButton.ghost(
                  label: label!,
                  size: CntControlSize.sm,
                  onPressed: onAction,
                )
              : CntButton(
                  label: label!,
                  kind: kind == CntEmptyKind.first
                      ? CntButtonKind.primary
                      : CntButtonKind.secondary,
                  onPressed: onAction,
                ),
        if (onSecondary != null)
          CntButton.ghost(
            label: secondaryLabel!,
            size: size == CntStateSize.inline
                ? CntControlSize.sm
                : CntControlSize.md,
            onPressed: onSecondary,
          ),
      ],
    );
  }
}

/// Montagem comum de `CntEmptyState` e `CntLoadFailure`.
class CntStateLayout extends StatelessWidget {
  const CntStateLayout({
    super.key,
    required this.size,
    required this.title,
    required this.icon,
    this.message,
    this.detail,
    this.tone = CntTone.neutral,
    this.scene,
    this.art,
    this.actions = const [],
  });

  static const maxWidth = 440.0;

  final CntStateSize size;
  final String title;
  final String? message;

  /// Entre a frase e as ações, como um selo. Sem efeito na forma de uma linha.
  final Widget? detail;
  final IconData icon;
  final CntTone tone;
  final CntPinScene? scene;

  /// No lugar de [scene], quando a arte se move.
  final Widget? art;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final quiet = t.body.copyWith(color: c.textSecondary);
    if (size == CntStateSize.inline) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          vertical: CntSpace.x4,
          horizontal: CntSpace.x3,
        ),
        child: Center(
          heightFactor: 1,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CntSpace.x2,
                children: [
                  CntIcon(icon, tone: tone),
                  Flexible(
                    child: Text(
                      message == null ? title : '$title. $message',
                      style: quiet,
                    ),
                  ),
                ],
              ),
              ...actions,
            ],
          ),
        ),
      );
    }
    final page = size == CntStateSize.page;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: page ? CntSpace.x8 : CntSpace.x6,
        horizontal: CntSpace.x3,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (art != null)
                art!
              else if (scene != null)
                CntPinArt(scene!, size: size.art!)
              else
                CntIcon(icon, size: CntIconSize.xl, tone: tone),
              SizedBox(height: page ? CntSpace.x6 : CntSpace.x4),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  textScaler: page
                      ? CntTextStyles.displayScaler(context)
                      : null,
                  style: page ? t.display : t.sectionTitle,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: CntSpace.x2),
                Text(message!, textAlign: TextAlign.center, style: quiet),
              ],
              if (detail != null) ...[
                const SizedBox(height: CntSpace.x3),
                detail!,
              ],
              if (actions.isNotEmpty) ...[
                SizedBox(height: page ? CntSpace.x6 : CntSpace.x4),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CntSpace.x2,
                  runSpacing: CntSpace.x2,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
