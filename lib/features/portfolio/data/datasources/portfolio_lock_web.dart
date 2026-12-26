import 'dart:convert';
import 'dart:js_interop';

import 'package:crypto/crypto.dart';
import 'package:web/web.dart' as web;

@JS('navigator.locks')
external web.LockManager? get _locks;

/// Serialize the entire operation, including confirmation and the official
/// read. Keep a typed Dart result across the JS promise boundary.
Future<T> withPortfolioLock<T>(
  String owner,
  Future<T> Function() intent,
) async {
  final locks = _locks;
  if (locks == null) return intent();
  final name = 'portfolio.${sha256.convert(utf8.encode(owner))}';
  late T result;
  Object? failure;
  StackTrace? trace;
  Future<JSAny?> execute() async {
    try {
      result = await intent();
    } catch (error, stack) {
      failure = error;
      trace = stack;
    }
    return null;
  }

  await locks.request(name, ((web.Lock lock) => execute().toJS).toJS).toDart;
  if (failure != null) Error.throwWithStackTrace(failure!, trace!);
  return result;
}
