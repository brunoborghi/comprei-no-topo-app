import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_setting_labels.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/setting_rules.dart';
import 'package:material_ui/material_ui.dart';

/// O que saiu do painel. [value] nulo volta ao padrão.
typedef SettingEdit = ({Object? value});

/// Abre a edição de [setting] a partir de [current], o valor pendente ou o em
/// uso. Nulo quando a pessoa fecha sem mudar.
Future<SettingEdit?> showSettingEditor(
  BuildContext context, {
  required AdminSetting setting,
  required Object current,
}) async {
  final draft = _Draft(setting, current);
  final edit = await showCntRightDrawer<SettingEdit>(
    context: context,
    title: settingName(setting.key),
    subtitle: settingLabels[setting.key]?.help,
    unsaved: draft.changed,
    body: _Editor(draft),
    footer: _Actions(draft),
  );
  return edit;
}

/// O texto digitado e o valor que ele forma.
class _Draft extends ChangeNotifier {
  _Draft(this.setting, Object current)
    : _start = current,
      value = current,
      text = TextEditingController(text: _written(setting, current));

  final AdminSetting setting;
  final Object _start;
  final TextEditingController text;
  final focus = FocusNode(debugLabel: 'Valor da configuração');
  final changed = ValueNotifier(false);

  /// Nulo quando o que está no campo não forma um valor.
  Object? value;
  String? error;

  static String _written(AdminSetting setting, Object value) => switch (value) {
    final List<String> items => [
      for (final item in items)
        isDateList(setting.key) ? CntFormat.dateBr(item) : item,
    ].join('\n'),
    final String text => text,
    _ => '',
  };

  void set(Object? next) {
    value = next;
    changed.value = !sameSetting(next, _start);
    // O erro sai na correção e só volta ao sair do campo.
    if (error != null) check();
    notifyListeners();
  }

  void typed(String text) => set(
    setting.type == SettingType.list
        ? [
            for (final line in text.split('\n'))
              if (line.trim().isNotEmpty) _item(line.trim()),
          ]
        : text.trim(),
  );

  /// "31/12/2027" vira "2027-12-31". O resto segue como está, para a
  /// conferência recusar.
  String _item(String line) {
    if (!isDateList(setting.key)) return line;
    final date = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(line);
    return date == null ? line : '${date[3]}-${date[2]}-${date[1]}';
  }

  bool check() {
    final problem = settingProblem(setting, value);
    error = problem == null ? null : settingProblemText(setting, problem);
    notifyListeners();
    return problem == null;
  }

  @override
  void dispose() {
    text.dispose();
    focus.dispose();
    changed.dispose();
    super.dispose();
  }
}

class _Editor extends StatefulWidget {
  const _Editor(this.draft);
  final _Draft draft;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  _Draft get draft => widget.draft;

  @override
  void dispose() {
    // O painel já saiu da tela, com a animação de fechar.
    WidgetsBinding.instance.addPostFrameCallback((_) => draft.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final setting = draft.setting;
    final AdminSetting(:min, :max) = setting;
    final list = setting.type == SettingType.list;
    String limit(double value) => list
        ? CntFormat.plural(value.toInt(), 'item', 'itens')
        : settingText(setting.key, value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x5,
      children: [
        ListenableBuilder(
          listenable: draft,
          builder: (context, _) => _field(context),
        ),
        CntKeyValueList(
          children: [
            CntKeyValue(
              label: 'Em uso',
              value: Text(settingText(setting.key, setting.value)),
            ),
            CntKeyValue(
              label: 'Origem',
              value: Text(originName(setting.origin)),
            ),
            CntKeyValue(
              label: 'Padrão',
              value: Text(settingText(setting.key, setting.defaultValue)),
            ),
            if (min != null)
              CntKeyValue(label: 'Mínimo', value: Text(limit(min))),
            if (max != null)
              CntKeyValue(label: 'Máximo', value: Text(limit(max))),
            CntKeyValue(label: 'Chave', value: Text(setting.key)),
          ],
        ),
        Text(
          'Voltar ao padrão retira o valor da plataforma. Se o deploy definir esta chave, vale o valor dele.',
          style: context.cntText.caption.copyWith(
            color: context.cnt.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _field(BuildContext context) {
    final setting = draft.setting, value = draft.value, key = setting.key;
    switch (setting.type) {
      case SettingType.bool:
        return CntPreferenceSwitch(
          title: settingName(key),
          subtitle: value == true ? 'Ligado' : 'Desligado',
          value: value == true,
          onChanged: draft.set,
        );
      case SettingType.int || SettingType.decimal:
        final unit = settingUnit(key);
        return CntNumberField(
          label: 'Novo valor',
          kind: switch (unit) {
            SettingUnit.money => CntNumberKind.money,
            SettingUnit.percent => CntNumberKind.percent,
            _ when setting.type == SettingType.int => CntNumberKind.integer,
            _ => CntNumberKind.quantity,
          },
          decimals: setting.type == SettingType.int ? 0 : 4,
          suffix: switch (unit) {
            SettingUnit.seconds => 's',
            SettingUnit.minutes => 'min',
            SettingUnit.perMinute => 'por minuto',
            SettingUnit.perDay => 'por dia',
            _ => null,
          },
          value: (value as num?)?.toDouble(),
          min: zeroTurnsOff(key) ? 0 : setting.min,
          max: setting.max,
          error: draft.error,
          focusNode: draft.focus,
          onBlur: draft.check,
          onSubmitted: () => _submit(context, draft),
          onChanged: (number) => draft.set(
            // O servidor recusa 60.0 em uma chave de número inteiro.
            number != null &&
                    setting.type == SettingType.int &&
                    number == number.roundToDouble()
                ? number.toInt()
                : number,
          ),
        );
      case SettingType.choice:
        return CntRadioGroup<String>(
          label: 'Novo valor',
          options: {for (final id in setting.choices) id: choiceName(id)},
          value: value as String?,
          onChanged: draft.set,
        );
      case SettingType.list when setting.choices.isNotEmpty:
        final chosen = value as List<String>? ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final id in setting.choices)
              CntCheckbox(
                label: choiceName(id),
                value: chosen.contains(id),
                onChanged: (on) => draft.set([
                  for (final other in setting.choices)
                    if (other == id ? on : chosen.contains(other)) other,
                ]),
              ),
            if (draft.error case final error?)
              Text(
                error,
                style: context.cntText.caption.copyWith(
                  color: context.cnt.negative,
                ),
              ),
          ],
        );
      case SettingType.list:
        return CntTextField(
          label: 'Novo valor, um item por linha',
          controller: draft.text,
          error: draft.error,
          focusNode: draft.focus,
          minLines: 4,
          maxLines: 12,
          autocorrect: false,
          keyboardType: TextInputType.multiline,
          onChanged: draft.typed,
          onBlur: draft.check,
        );
      case SettingType.text || SettingType.time:
        return CntTextField(
          label: 'Novo valor',
          controller: draft.text,
          error: draft.error,
          focusNode: draft.focus,
          hint: setting.type == SettingType.time ? '10:00' : null,
          autocorrect: false,
          keyboardType: setting.type == SettingType.time
              ? TextInputType.datetime
              : null,
          onChanged: draft.typed,
          onBlur: draft.check,
          onSubmitted: (_) => _submit(context, draft),
        );
      case SettingType.unknown:
        // A lista não oferece edição para este tipo.
        return const SizedBox.shrink();
    }
  }
}

void _submit(BuildContext context, _Draft draft) {
  if (!draft.check()) return focusInvalidField(draft.focus);
  draft.changed.value = false;
  Navigator.of(context).pop<SettingEdit>((value: draft.value));
}

class _Actions extends StatelessWidget {
  const _Actions(this.draft);
  final _Draft draft;

  @override
  Widget build(BuildContext context) => CntActionBar(
    leading: draft.setting.origin == SettingOrigin.platform
        ? CntButton.ghost(
            label: 'Voltar ao padrão',
            onPressed: () {
              draft.changed.value = false;
              Navigator.of(context).pop<SettingEdit>((value: null));
            },
          )
        : null,
    primary: CntButton(
      label: 'Incluir alteração',
      onPressed: () => _submit(context, draft),
    ),
    secondary: CntButton.quiet(
      label: 'Cancelar',
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );
}
