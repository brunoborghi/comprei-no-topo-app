import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LayoutStore)
final class DeviceLayoutStore implements LayoutStore {
  DeviceLayoutStore(this._device, this._remote);

  final DevicePreferences _device;
  final LayoutRemote _remote;
  final _changes = StreamController<LayoutDocument>.broadcast(sync: true);
  LayoutDocument _document = const LayoutDocument();
  String? _owner;

  @override
  LayoutDocument get document => _document;

  @override
  Stream<LayoutDocument> watch() => _changes.stream;

  void _set(LayoutDocument document) {
    if (_document == document) return;
    _document = document;
    _changes.add(document);
  }

  @override
  void open(String ownerId) {
    if (_owner == ownerId) return;
    _owner = ownerId;
    _set(_decode(_device.layout(ownerId)));
  }

  static LayoutDocument _decode(String? stored) {
    if (stored == null) return const LayoutDocument();
    try {
      return LayoutDocument.fromJson(jsonDecode(stored));
    } on FormatException {
      return const LayoutDocument();
    }
  }

  @override
  Future<void> adopt(String ownerId, LayoutDocument cloud) {
    open(ownerId);
    _set(cloud);
    return _keep(ownerId);
  }

  /// Uma versão que o app não conhece não vira cópia: ela é de outro app.
  Future<void> _keep(String ownerId) => _device.setLayout(
    ownerId,
    _document.isEmpty || _document.foreign
        ? null
        : jsonEncode(_document.toJson()),
  );

  @override
  void close() {
    _owner = null;
    _set(const LayoutDocument());
  }

  @override
  ScreenLayout? read(String key, CntLayoutForm form) =>
      _document.read(key, form);

  @override
  Future<Result<void>> write(
    CntLayoutForm form,
    Map<String, ScreenLayout?> changes,
  ) async {
    assert(changes.keys.every(validLayoutKey), 'Chave que as regras recusam');
    if (changes.isEmpty) return const Success(null);
    final next = _document.apply(form, changes);
    if ((next.forms[form]?.length ?? 0) > LayoutDocument.maxSurfaces) {
      return const Err(_failure);
    }
    return _save(next, (owner) => _remote.write(owner, form, changes));
  }

  @override
  Future<Result<void>> writeNav(NavLayout nav) =>
      _save(_document.withNav(nav), (owner) => _remote.writeNav(owner, nav));

  @override
  Future<Result<void>> resetAll() =>
      _save(LayoutDocument(foreign: _document.foreign), _remote.reset);

  static const _failure = FirestoreFailure(
    message: 'Não foi possível salvar sua organização na conta.',
  );

  Future<Result<void>> _save(
    LayoutDocument next,
    Future<void> Function(String owner) send,
  ) async {
    final owner = _owner, foreign = _document.foreign;
    _set(next);
    if (owner == null) return const Success(null);
    try {
      await _keep(owner);
      // O arranjo de outra versão fica como está na conta.
      if (!foreign) await send(owner);
      return const Success(null);
    } catch (_) {
      return const Err(_failure);
    }
  }
}
