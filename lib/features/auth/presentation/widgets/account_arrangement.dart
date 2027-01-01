part of 'auth_account_button.dart';

/// As telas que a pessoa organizou, e a volta ao padrão de cada uma. Quem nunca
/// organizou não vê a seção.
class _Arrangement extends StatelessWidget {
  const _Arrangement();

  /// Toda superfície de uma tela começa pelo identificador dela: as abas, os
  /// indicadores, as colunas e cada visão voltam juntos.
  static String _screenOf(String key) => key.split(RegExp(r'\.|--')).first;

  /// O Raio-X abre sobre outras telas e não é um destino do menu.
  static final _names = {
    for (final destination in AppDestination.values)
      destination.id: destination.label,
    'raio-x': 'Raio-X',
  };

  static Future<void> _restore(
    BuildContext context, {
    required String title,
    required String message,
    required Future<void> Function(LayoutCubit layout) write,
  }) async {
    final layout = context.read<LayoutCubit>();
    final agreed = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: title,
        icon: CntIcons.warning,
        destructive: true,
        content: Text(message),
        action: 'Restaurar',
      ),
    );
    if (agreed == true) await write(layout);
  }

  @override
  Widget build(BuildContext context) {
    final document = context.select<LayoutCubit?, LayoutDocument>(
      (cubit) => cubit?.state.document ?? const LayoutDocument(),
    );
    if (document.isEmpty) return const SizedBox.shrink();
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        const SizedBox(height: CntSpace.x1),
        const CntDivider(),
        Semantics(
          header: true,
          child: Text('Organização das telas', style: t.bodyStrong),
        ),
        for (final form in CntLayoutForm.values)
          if (_rows(context, document, form) case final rows
              when rows.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(form.label, style: t.caption),
                ...rows,
              ],
            ),
        if (!document.nav.isEmpty)
          _ArrangementRow(
            name: 'Menu',
            onRestore: () => _restore(
              context,
              title: 'Restaurar o menu?',
              message:
                  'A ordem do menu e as telas da barra do celular voltam ao '
                  'padrão.',
              write: (layout) => layout.saveNav(const NavLayout()),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: CntButton.secondary(
            label: 'Restaurar tudo',
            icon: LucideIcons.rotateCcw,
            onPressed: () => _restore(
              context,
              title: 'Restaurar todas as telas?',
              message:
                  'Todas as telas e o menu voltam ao padrão, no celular e na '
                  'tela larga.',
              write: (layout) => layout.resetAll(),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _rows(
    BuildContext context,
    LayoutDocument document,
    CntLayoutForm form,
  ) {
    final keys = [...?document.forms[form]?.keys];
    final changed = keys.map(_screenOf).toSet();
    return [
      for (final MapEntry(key: id, value: name) in _names.entries)
        if (changed.contains(id))
          _ArrangementRow(
            name: name,
            onRestore: () => _restore(
              context,
              title: 'Restaurar $name?',
              message: form == CntLayoutForm.phone
                  ? 'Esta tela volta ao padrão no celular, em todas as abas e '
                        'visões.'
                  : 'Esta tela volta ao padrão na tela larga, em todas as abas '
                        'e visões.',
              write: (layout) => layout.save(form, {
                for (final key in keys)
                  if (_screenOf(key) == id) key: null,
              }),
            ),
          ),
    ];
  }
}

class _ArrangementRow extends StatelessWidget {
  const _ArrangementRow({required this.name, required this.onRestore});

  final String name;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: CntSpace.x2,
      children: [
        Expanded(child: Text(name, style: context.cntText.body)),
        CntButton.ghost(label: 'Restaurar', onPressed: onRestore),
      ],
    ),
  );
}
