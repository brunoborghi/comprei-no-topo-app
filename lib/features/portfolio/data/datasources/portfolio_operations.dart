import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A later read must never rebase a previously reviewed transaction.
final class StaleOrderRevision implements Exception {
  const StaleOrderRevision();
}

/// Extrato do plano: quem envia escolhe a chave, para repetir com a mesma.
final class PlanOperation {
  const PlanOperation(this.id, {this.migratedTicker});
  final String id;

  /// Código do plano, quando a gravação é uma migração que pode ser desfeita.
  final String? migratedTicker;
}

/// One outstanding financial write per account. Never store the request body.
@lazySingleton
final class PortfolioOperations {
  PortfolioOperations(this._dio);

  final Dio _dio;
  final _active = <String>{};
  final _revisions = <String, int>{};
  final _awaitingRead = <String, int>{};
  final _targetRevisions = <String, int>{};
  final _writeEpochs = <String, int>{};

  /// Como terminou cada tentativa de extrato que uma leitura resolveu. Nulo:
  /// cancelada ou expirada. Vale enquanto a tela puder repetir a tentativa.
  final _planOutcomes = <String, Map<String, dynamic>?>{};

  (int?, int?, int?, int) readStamp(String owner) => (
    _revisions[owner],
    _targetRevisions[owner],
    _awaitingRead[owner],
    _writeEpochs[owner] ?? 0,
  );

  void _advance(String owner) =>
      _writeEpochs[owner] = (_writeEpochs[owner] ?? 0) + 1;

  /// Transfers and batches have their own receipts and revisions. They must
  /// still fence new commands until a fresh full book is available.
  void requireRead(String owner, int minimumRevision) {
    _awaitingRead[owner] = max(minimumRevision, _awaitingRead[owner] ?? 0);
  }

  void targetSaved(String owner, int revision) {
    _targetRevisions[owner] = max(revision, _targetRevisions[owner] ?? 0);
  }

  Future<void> checkPending(String owner, {int? expectedRevision}) async {
    final prefs = await SharedPreferences.getInstance();
    final minimum = _awaitingRead[owner];
    if (_active.contains(owner) ||
        prefs.containsKey(_slot(owner)) ||
        (minimum != null && expectedRevision != minimum)) {
      throw StateError('Atualize a carteira e confira a operação anterior.');
    }
  }

  final _random = Random.secure();

  String _slot(String owner) => 'portfolio.operation.v1.$owner';

  static const _planActions = {'plan_statement', 'plan_revert'};

  String newId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  String _migrationSlot(String owner) => 'portfolio.plan_migrations.v1.$owner';

  /// Identificador e código do plano das migrações que podem ser desfeitas. Nenhum
  /// valor da carteira entra aqui.
  Future<Map<String, String>> planMigrations(String owner) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_migrationSlot(owner));
    if (value == null) return {};
    try {
      return Map<String, String>.from(jsonDecode(value) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> forgetMigration(String owner, String id) async {
    final known = await planMigrations(owner);
    if (known.remove(id) != null) await _saveMigrations(owner, known);
  }

  Future<void> _saveMigrations(String owner, Map<String, String> known) async {
    final prefs = await SharedPreferences.getInstance();
    if (known.isEmpty) {
      await prefs.remove(_migrationSlot(owner));
    } else if (!await prefs.setString(
      _migrationSlot(owner),
      jsonEncode(known),
    )) {
      throw StateError('Aguardando o registro da migração.');
    }
  }

  String _subjectDigest(String subject) =>
      sha256.convert(utf8.encode(subject)).toString();

  Options _options(String owner, [String? id, int? base]) => Options(
    extra: {'expectedOwnerId': owner, 'skipAutomaticRetry': true},
    headers: id == null
        ? null
        : {'Idempotency-Key': id, 'X-Expected-Revision': base!.toString()},
  );

  Future<Map<String, dynamic>> write(
    String owner,
    String action,
    Future<Response<Map<String, dynamic>>> Function(Options) send, {
    String? subject,
    int? expectedRevision,
    PlanOperation? plan,
  }) async {
    if (plan != null) {
      final prior = await _priorPlan(owner, plan.id);
      if (prior != null) return prior;
    }
    final base = _revisions[owner];
    if (expectedRevision != null && base != expectedRevision) {
      throw const StaleOrderRevision();
    }
    if (base == null || _awaitingRead.containsKey(owner)) {
      throw StateError('Atualize a carteira antes de gravar.');
    }
    if (!_active.add(owner)) throw StateError('Operação em andamento.');
    _advance(owner);
    try {
      final prefs = await SharedPreferences.getInstance();
      final slot = _slot(owner);
      final waiting = prefs.getString(slot);
      if (waiting != null &&
          (plan == null || jsonDecode(waiting)['operationId'] != plan.id)) {
        throw StateError('Confira a operação anterior antes de registrar.');
      }
      final id = plan?.id ?? newId();
      final pending = jsonEncode({
        'operationId': id,
        'action': action,
        'baseRevision': base,
        if (subject != null) 'subjectDigest': _subjectDigest(subject),
        'migratedTicker': ?plan?.migratedTicker,
      });
      if (!await prefs.setString(slot, pending)) {
        throw StateError('Falha ao preparar a operação.');
      }
      try {
        final data = (await send(_options(owner, id, base))).data!;
        final receipt = data['receipt'];
        // O extrato sem nada novo não sobe a revisão e não tem recibo.
        if (plan != null &&
            receipt == null &&
            data['ok'] == true &&
            data['imported'] == 0 &&
            data['quotes'] == 0) {
          await prefs.remove(slot);
          return data;
        }
        _validate(receipt, id, action, base: base, subject: subject);
        await _remember(
          prefs,
          owner,
          Map<String, Object?>.from(receipt as Map),
          migratedTicker: plan?.migratedTicker,
        );
        return data;
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        if (const [400, 401, 403, 404, 422, 428].contains(status) ||
            (status == 409 &&
                error.response?.data is Map &&
                (error.response?.data['code'] == 'portfolio_conflict' ||
                    // O extrato recusado por avisos: nada foi gravado.
                    plan != null && error.response?.data['ok'] == false))) {
          await prefs.remove(slot);
        }
        rethrow;
      }
    } finally {
      _active.remove(owner);
      _advance(owner);
    }
  }

  /// A resposta de uma tentativa que já foi resolvida. Nulo: ainda é preciso
  /// enviar.
  Future<Map<String, dynamic>?> _priorPlan(String owner, String id) async {
    if (_planOutcomes.containsKey(id)) {
      final receipt = _planOutcomes[id];
      if (receipt == null) throw const StaleOrderRevision();
      return {'receipt': receipt};
    }
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_slot(owner));
    if (value == null) return null;
    final pending = jsonDecode(value) as Map<String, dynamic>;
    return pending['operationId'] == id && pending['transactionId'] != null
        ? {'receipt': pending}
        : null;
  }

  void _validate(
    Object? r,
    String id,
    String action, {
    int? base,
    String? subject,
  }) {
    if (r is! Map ||
        r['operationId'] != id ||
        r['action'] != action ||
        r['status'] != 'confirmed' ||
        r['transactionId'] is! String ||
        (r['transactionId'] as String).isEmpty ||
        (subject != null && r['transactionId'] != subject) ||
        r['revision'] is! int ||
        (base != null && r['revision'] != base + 1)) {
      throw const FormatException('Recibo incompatível.');
    }
  }

  Future<void> _remember(
    SharedPreferences prefs,
    String owner,
    Map receipt, {
    String? migratedTicker,
  }) async {
    final slot = _slot(owner);
    // Antes do recibo: se o app fechar aqui, a próxima leitura repete este passo.
    if (migratedTicker != null) {
      final known = await planMigrations(owner)
        ..removeWhere((_, ticker) => ticker == migratedTicker);
      known[receipt['operationId'] as String] = migratedTicker;
      await _saveMigrations(owner, known);
    } else if (receipt['action'] == 'plan_revert') {
      await forgetMigration(owner, receipt['transactionId'] as String);
    }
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
  Future<Map<String, dynamic>?> resolve(String owner, {int? generation}) async {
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
    if (generation != null) options.extra!['sessionGeneration'] = generation;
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
    _validate(
      receipt,
      id,
      pending['action'] as String,
      base: pending['baseRevision'] as int?,
    );
    final digest = pending['subjectDigest'];
    if (digest != null &&
        digest != _subjectDigest(receipt['transactionId'] as String)) {
      throw const FormatException('O recibo pertence a outro ajuste.');
    }
    if (prefs.getString(slot) != value) throw StateError('Tentativa alterada.');
    await _remember(
      prefs,
      owner,
      Map<String, Object?>.from(receipt as Map),
      migratedTicker: pending['migratedTicker'] as String?,
    );
    return Map<String, dynamic>.from(receipt);
  }

  Future<String?> settle(
    String owner,
    Map<String, dynamic>? pending,
    int? revision,
    Set<String> ids, {
    required Set<String> products,
    required Set<String> tickers,
    required int targetRevision,
  }) async {
    final minimum = max(_revisions[owner] ?? 0, _awaitingRead[owner] ?? 0);
    if (revision == null ||
        revision < minimum ||
        targetRevision < (_targetRevisions[owner] ?? 0)) {
      throw StateError('Leitura anterior à última revisão.');
    }
    _revisions[owner] = revision;
    _targetRevisions[owner] = targetRevision;
    _awaitingRead.remove(owner);
    if (pending == null) return null;
    final expected = pending['revision'] as int?;
    final subject = pending['transactionId'];
    final matches = switch (pending['action']) {
      'add' || 'edit' => ids.contains(subject),
      'delete' => !ids.contains(subject),
      'custom-product' => products.contains(subject),
      'valuation' => tickers.contains(subject),
      'reconcile' => subject == 'reconcile',
      // A revisão do recibo já prova que o livro lido contém a gravação.
      'plan_statement' || 'plan_revert' => subject is String,
      _ => false,
    };
    if (expected != null &&
        (revision < expected || revision == expected && !matches)) {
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
    if (_planActions.contains(pending['action'])) {
      _planOutcomes[pending['operationId'] as String] = subject is String
          ? pending
          : null;
    }
    if (pending['expired'] == true) return 'expired';
    if (pending['cancelled'] == true) return 'cancelled';
    return matches ? pending['action'] as String : 'superseded';
  }
}
