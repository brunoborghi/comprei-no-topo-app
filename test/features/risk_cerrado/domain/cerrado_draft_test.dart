import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/cerrado_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('edição preserva só as notas alteradas ao receber a base', () {
    final a = const CerradoDraft.empty().edit({'a': 15, 'B': 0}).accept({
      'A': 7,
      'C': 6,
    });
    expect(a.base, {'A': 7, 'C': 6});
    expect(a.visible, {'A': 10, 'B': 1, 'C': 6});
    expect(a.cancel().visible, a.base);
    expect(() => a.edits['B'] = 5, throwsUnsupportedError);
  });
  test('voltar ao valor anterior durante o envio também é editar', () {
    final a = const CerradoDraft.empty()
        .accept({'A': 4})
        .edit({'A': 8})
        .submit(importing: false);
    final b = a.edit({'A': 4, 'B': 3});
    expect(b.pending, {'A': 8});
    expect(b.accept({'A': 8}).edits, {'A': 4, 'B': 3});
    expect(b.reject().edits, {'B': 3});
    expect(b.cancel().visible, {'A': 8});
  });
  test('importação envia apenas o legado explicitamente escolhido', () {
    final a = const CerradoDraft.empty()
        .accept({'A': 4})
        .edit({'A': 8})
        .submit(importing: true);
    expect(a.pending, {'A': 4});
    expect(a.accept({'A': 4, 'C': 7}).visible, {'A': 8, 'C': 7});
    expect(a.reject().edits, {'A': 8});
  });
  test('transação preserva outros ativos e recusa conflito no mesmo ativo', () {
    const base = {'A': 4, 'B': 6};
    expect(
      mergeCerradoNotes(
        baseline: base,
        current: {'A': 4, 'B': 9},
        changes: {'A': 7},
      ).dataOrNull,
      {'A': 7, 'B': 9},
    );
    for (final remote in [
      <String, int>{},
      {'A': 5},
    ]) {
      expect(
        mergeCerradoNotes(
          baseline: base,
          current: remote,
          changes: {'A': 7},
        ).failureOrNull,
        isA<ConflictFailure>(),
      );
    }
  });
  test('transação recusa entradas inválidas e o documento além do limite', () {
    for (final change in [
      {'': 3},
      {'A': 0},
      {'A': 11},
      {'a': 3},
    ]) {
      expect(
        mergeCerradoNotes(
          baseline: {},
          current: {},
          changes: change,
        ).failureOrNull,
        isA<ValidationFailure>(),
      );
    }
    final full = {for (var i = 0; i < 500; i++) 'A$i': 2};
    expect(
      mergeCerradoNotes(
        baseline: full,
        current: full,
        changes: {'A': 5},
      ).failureOrNull,
      isA<ValidationFailure>(),
    );
  });
}
