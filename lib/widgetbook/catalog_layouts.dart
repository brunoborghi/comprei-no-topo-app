import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';

/// A organização das telas só na memória, para as histórias.
class CatalogLayouts implements LayoutStore {
  CatalogLayouts([this._document = const LayoutDocument()]);

  LayoutDocument _document;
  final _changes = StreamController<LayoutDocument>.broadcast();

  void _set(LayoutDocument next) => _changes.add(_document = next);

  @override
  LayoutDocument get document => _document;

  @override
  Stream<LayoutDocument> watch() => _changes.stream;

  @override
  void open(String ownerId) {}

  @override
  Future<void> adopt(String ownerId, LayoutDocument cloud) async => _set(cloud);

  @override
  void close() => _set(const LayoutDocument());

  @override
  ScreenLayout? read(String key, CntLayoutForm form) =>
      _document.read(key, form);

  @override
  Future<Result<void>> write(
    CntLayoutForm form,
    Map<String, ScreenLayout?> changes,
  ) async {
    _set(_document.apply(form, changes));
    return const Success(null);
  }

  @override
  Future<Result<void>> writeNav(NavLayout nav) async {
    _set(_document.withNav(nav));
    return const Success(null);
  }

  @override
  Future<Result<void>> resetAll() async {
    _set(const LayoutDocument());
    return const Success(null);
  }
}
