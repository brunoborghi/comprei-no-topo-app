import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class LayoutState extends Equatable {
  const LayoutState({
    this.document = const LayoutDocument(),
    this.failures = 0,
    this.failure,
  });

  final LayoutDocument document;

  /// Sobe a cada gravação que a conta recusou. A tela fica como a pessoa deixou.
  final int failures;
  final String? failure;

  ScreenLayout? read(String key, CntLayoutForm form) =>
      document.read(key, form);

  @override
  List<Object?> get props => [document, failures, failure];
}

/// A organização das telas do titular. Leia com `BlocSelector` ou
/// `context.select` só na chave da tela.
@lazySingleton
class LayoutCubit extends Cubit<LayoutState> {
  LayoutCubit(this._store) : super(LayoutState(document: _store.document)) {
    _changes = _store.watch().listen(
      (document) => emit(
        LayoutState(
          document: document,
          failures: state.failures,
          failure: state.failure,
        ),
      ),
    );
  }

  final LayoutStore _store;
  late final StreamSubscription<LayoutDocument> _changes;

  Future<void> adopt(String ownerId, LayoutDocument cloud) =>
      _store.adopt(ownerId, cloud);

  void signedOut() => _store.close();

  Future<void> save(CntLayoutForm form, Map<String, ScreenLayout?> changes) =>
      _report(_store.write(form, changes));

  Future<void> saveNav(NavLayout nav) => _report(_store.writeNav(nav));

  Future<void> resetAll() => _report(_store.resetAll());

  Future<void> _report(Future<Result<void>> write) async {
    final failure = (await write).failureOrNull;
    if (failure == null || isClosed) return;
    emit(
      LayoutState(
        document: state.document,
        failures: state.failures + 1,
        failure: failure.message,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
