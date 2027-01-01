import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class ArrangeState extends Equatable {
  const ArrangeState({
    this.active = false,
    this.form = CntLayoutForm.large,
    this.drafts = const {},
    this.past = const [],
    this.revealed = const {},
  });

  final bool active;

  /// A forma em que o modo abriu. É nela que se grava.
  final CntLayoutForm form;

  /// Por chave gravada, só as superfícies mexidas.
  final Map<String, ScreenLayout> drafts;
  final List<Map<String, ScreenLayout>> past;

  /// Blocos ocultos que um caminho ou a busca mostra só nesta visita.
  final Set<String> revealed;

  ScreenLayout? draft(String key) => active ? drafts[key] : null;
  bool get canUndo => past.isNotEmpty;

  @override
  List<Object?> get props => [active, form, drafts, past, revealed];
}

/// O modo Organizar de uma tela. Nada é gravado aqui: [conclude] devolve o que
/// mudou.
class ArrangeCubit extends Cubit<ArrangeState> {
  ArrangeCubit() : super(const ArrangeState());

  static const maxPast = 20;

  /// De cada superfície mexida: como estava ao entrar e o padrão dela.
  final _origin = <String, ArrangeOrigin>{};

  /// Há um item erguido. Esc devolve o item, e não sai do modo.
  bool holding = false;

  bool get changed => state.drafts.entries.any(
    (draft) => draft.value != _origin[draft.key]!.base,
  );

  void start(CntLayoutForm form) {
    if (state.active) return;
    _origin.clear();
    emit(ArrangeState(active: true, form: form));
  }

  void change(String key, ScreenLayout next, ArrangeOrigin origin) =>
      _push({key: next}, {key: origin});

  /// Volta todas ao padrão, no rascunho.
  void restore(Map<String, ArrangeOrigin> surfaces) => _push({
    for (final MapEntry(:key, :value) in surfaces.entries) key: value.standard,
  }, surfaces);

  void _push(
    Map<String, ScreenLayout> next,
    Map<String, ArrangeOrigin> origins,
  ) {
    if (!state.active) return;
    for (final MapEntry(:key, :value) in origins.entries) {
      _origin.putIfAbsent(key, () => value);
    }
    bool same(MapEntry<String, ScreenLayout> entry) =>
        entry.value == (state.drafts[entry.key] ?? _origin[entry.key]!.base);
    if (next.entries.every(same)) return;
    final past = [...state.past, state.drafts];
    _emit(
      drafts: {...state.drafts, ...next},
      past: past.length > maxPast ? past.sublist(1) : past,
    );
  }

  void undo() {
    if (!state.canUndo) return;
    _emit(
      drafts: state.past.last,
      past: state.past.sublist(0, state.past.length - 1),
    );
  }

  void _emit({
    required Map<String, ScreenLayout> drafts,
    required List<Map<String, ScreenLayout>> past,
  }) => emit(
    ArrangeState(active: true, form: state.form, drafts: drafts, past: past),
  );

  void cancel() {
    if (state.active) _close();
  }

  /// Sai do modo e devolve o que gravar. Nulo volta a superfície ao padrão.
  Map<String, ScreenLayout?> conclude() {
    final changes = {
      for (final MapEntry(:key, :value) in state.drafts.entries)
        if (value != _origin[key]!.base)
          key: storedLayout(value, _origin[key]!.standard),
    };
    _close();
    return changes;
  }

  void _close() {
    _origin.clear();
    holding = false;
    emit(const ArrangeState());
  }

  void reveal(String id) {
    if (state.active || state.revealed.contains(id)) return;
    emit(ArrangeState(revealed: {...state.revealed, id}));
  }

  /// A visita acabou, ou o bloco passou a aparecer sempre.
  void forget() {
    if (!state.active && state.revealed.isNotEmpty) emit(const ArrangeState());
  }
}

typedef ArrangeOrigin = ({ScreenLayout base, ScreenLayout standard});
