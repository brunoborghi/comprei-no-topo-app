import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One outstanding financial write per account. Never store the request body.
final class PortfolioOperations {
  PortfolioOperations(this._dio);

  final Dio _dio;
  final _active = <String>{};
  final _revisions = <String, int>{};
  final _random = Random.secure();

  String _slot(String owner) => 'portfolio.operation.v1.$owner';

  Options _options(String owner, [String? id]) => Options(
    extra: {'expectedOwnerId': owner, 'skipAutomaticRetry': true},
    headers: id == null
        ? null
        : {
            'Idempotency-Key': id,
            if (_revisions[owner] != null)
              'X-Expected-Revision': _revisions[owner].toString(),
          },
  );

  Future<Map<String, dynamic>> write(
    String owner,
    String action,
    Future<Response<Map<String, dynamic>>> Function(Options) send,
  ) async {
    if (!_active.add(owner)) throw StateError('Operação em andamento.');
    try {
      final prefs = await SharedPreferences.getInstance();
      final slot = _slot(owner);
      if (prefs.containsKey(slot)) {
        throw StateError('Confira a operação anterior antes de registrar.');
      }
      final id = List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      final pending = jsonEncode({'operationId': id, 'action': action});
      if (!await prefs.setString(slot, pending)) {
        throw StateError('Falha ao preparar a operação.');
      }
      try {
        final data = (await send(_options(owner, id))).data!;
        final receipt = data['receipt'];
        if (receipt == null) {
          // A legacy server has no operation lookup. Only a positive response is conclusive.
          if (action == 'add' && data['transaction']?['id'] == null ||
              action == 'delete' && data['deletedTransactionId'] == null) {
            throw const FormatException('Recibo ausente.');
          }
          await prefs.remove(slot);
        } else {
          _validate(receipt, id, action);
          await _remember(prefs, slot, receipt as Map);
        }
        return data;
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        if (const [400, 401, 403, 404, 422].contains(status) ||
            (status == 409 &&
                error.response?.data is Map &&
                error.response?.data['code'] == 'portfolio_conflict')) {
          await prefs.remove(slot);
        }
        rethrow;
      }
    } finally {
      _active.remove(owner);
    }
  }

  void _validate(dynamic r, String id, String action) {
    if (r is! Map ||
        r['operationId'] != id ||
        r['action'] != action ||
        r['status'] != 'confirmed' ||
        r['transactionId'] is! String ||
        (r['transactionId'] as String).isEmpty ||
        r['revision'] is! int) {
      throw const FormatException('Recibo incompatível.');
    }
  }

  Future<void> _remember(
    SharedPreferences prefs,
    String slot,
    Map receipt,
  ) async {
    final minimal = {
      for (final field in [
        'operationId',
        'action',
        'transactionId',
        'revision',
      ])
        field: receipt[field],
    };
    if (!await prefs.setString(slot, jsonEncode(minimal))) {
      throw StateError('Aguardando atualização do recibo.');
    }
  }

  /// Resolve a lost response before reading the portfolio. A plain 404 from
  /// an old deployment is not proof that a financial write failed.
  Future<Map<String, dynamic>?> resolve(String owner) async {
    if (_active.contains(owner)) throw StateError('Operação em andamento.');
    final prefs = await SharedPreferences.getInstance();
    final slot = _slot(owner);
    final value = prefs.getString(slot);
    if (value == null) return null;
    final pending = jsonDecode(value) as Map<String, dynamic>;
    final id = pending['operationId'] as String;
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(id)) {
      throw const FormatException('Operação inválida.');
    }
    if (pending['transactionId'] != null) return pending;
    final path = '/api/v1/portfolio/operations/$id';
    final options = _options(owner);
    Response<Map<String, dynamic>> result;
    try {
      result = await _dio.get<Map<String, dynamic>>(path, options: options);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (error.response?.statusCode == 410 &&
          data is Map &&
          data['code'] == 'operation_expired') {
        return {...pending, 'expired': true};
      }
      if (error.response?.statusCode != 404 ||
          data is! Map ||
          data['code'] != 'operation_not_found') {
        rethrow;
      }
      // Fence a late commit before allowing a new attempt. Never resend a financial write.
      result = await _dio.delete<Map<String, dynamic>>(path, options: options);
    }
    final receipt = result.data?['receipt'];
    if (receipt is Map &&
        receipt['operationId'] == id &&
        receipt['status'] == 'cancelled') {
      return {...pending, 'cancelled': true};
    }
    _validate(receipt, id, pending['action'] as String);
    if (prefs.getString(slot) != value) throw StateError('Tentativa alterada.');
    await _remember(prefs, slot, receipt as Map);
    return Map<String, dynamic>.from(receipt);
  }

  Future<String?> settle(
    String owner,
    Map<String, dynamic>? pending,
    int? revision,
    Set<String> ids,
  ) async {
    if (revision != null && revision < (_revisions[owner] ?? 0)) {
      throw StateError('Leitura anterior à última revisão.');
    }
    if (revision != null) _revisions[owner] = revision;
    if (pending == null) return null;
    final expected = pending['revision'] as int?;
    final matches =
        ids.contains(pending['transactionId']) == (pending['action'] == 'add');
    if (expected != null &&
        (revision == null ||
            revision < expected ||
            revision == expected && !matches)) {
      throw StateError(
        'Operação confirmada. Aguardando atualização da carteira.',
      );
    }
    final prefs = await SharedPreferences.getInstance();
    final slot = _slot(owner);
    final current = prefs.getString(slot);
    if (current != null &&
        jsonDecode(current)['operationId'] == pending['operationId']) {
      await prefs.remove(slot);
    }
    if (pending['expired'] == true) return 'expired';
    if (pending['cancelled'] == true) return 'cancelled';
    return matches ? pending['action'] as String : 'superseded';
  }
}
