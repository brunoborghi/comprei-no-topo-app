import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';

/// Only touched symbols travel to the transaction. Never replace a change
/// made on another device, even when Firestore replays the callback.
Result<Map<String, int>> mergeCerradoNotes({
  required Map<String, int> baseline,
  required Map<String, int> current,
  required Map<String, int> changes,
}) {
  for (final entry in changes.entries) {
    final key = entry.key;
    if (key.isEmpty ||
        key != key.trim().toUpperCase() ||
        entry.value < 1 ||
        entry.value > 10) {
      return const Err(
        ValidationFailure(message: 'Confira os ativos e as notas de 1 a 10.'),
      );
    }
    if (current[key] != baseline[key]) {
      return const Err(
        ConflictFailure(
          message: 'Outra edição alterou as notas. Recarregue e revise o rascunho antes de salvar.',
        ),
      );
    }
  }
  final merged = {...current, ...changes};
  if (merged.length > 500) {
    return const Err(
      ValidationFailure(message: 'O limite é de 500 notas por conta.'),
    );
  }
  return Success(Map.unmodifiable(merged));
}

bool ambiguousCerradoSymbols(List<PortfolioAssetEntity> assets) {
  final ids = <String, String>{};
  for (final asset in assets) {
    final key = asset.ticker.toUpperCase();
    final id = asset.customProductId ?? asset.assetClass.label;
    if (ids.putIfAbsent(key, () => id) != id) return true;
  }
  return false;
}

/// All maps are immutable. While saving, edits are relative to the values
/// already submitted. Moving a score back to its old value is also an edit.
final class CerradoDraft extends Equatable {
  const CerradoDraft.empty()
    : base = const {},
      pending = const {},
      edits = const {};
  const CerradoDraft._(this.base, this.pending, this.edits);
  final Map<String, int> base;
  final Map<String, int> pending;
  final Map<String, int> edits;
  Map<String, int> get visible =>
      Map.unmodifiable({...base, ...pending, ...edits});

  CerradoDraft edit(Map<String, int> changes) {
    final next = {...edits};
    for (final entry in changes.entries) {
      final key = entry.key.toUpperCase();
      final score = entry.value.clamp(1, 10);
      if (score == (pending[key] ?? base[key] ?? 5)) {
        next.remove(key);
      } else {
        next[key] = score;
      }
    }
    return CerradoDraft._(base, pending, Map.unmodifiable(next));
  }

  CerradoDraft cancel() => CerradoDraft._(base, pending, const {});
  CerradoDraft submit({required bool importing}) => importing
      ? CerradoDraft._(base, base, edits)
      : CerradoDraft._(base, edits, const {});
  CerradoDraft accept(Map<String, int> notes) =>
      CerradoDraft._(Map.unmodifiable(notes), const {}, const {}).edit(edits);
  CerradoDraft reject() =>
      CerradoDraft._(base, const {}, const {}).edit({...pending, ...edits});
  CerradoDraft retain(Set<String> symbols) => CerradoDraft._(
    base,
    pending,
    Map.unmodifiable({
      for (final e in edits.entries)
        if (symbols.contains(e.key)) e.key: e.value,
    }),
  );
  @override
  List<Object?> get props => [base, pending, edits];
}
