import 'dart:io';

class _Local extends HttpOverrides {}

Future<T> localRead<T>(Future<T> Function() action) =>
    HttpOverrides.runWithHttpOverrides(action, _Local());
