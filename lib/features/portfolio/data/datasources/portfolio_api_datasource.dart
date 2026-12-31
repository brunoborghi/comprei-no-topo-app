import 'package:comprei_no_topo_app/core/network/cancellable_request.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/network/settings_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/wealth_daily_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';

import 'dart:convert';

import 'package:comprei_no_topo_app/core/network/session_access.dart';

import 'portfolio_lock.dart';

import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart'
    show ImportCheckpoint, ImportWindow;

import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/management_cost.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

final class PortfolioImportApiResponse {
  const PortfolioImportApiResponse({
    required this.importedCount,
    required this.skippedDuplicatesCount,
    required this.consolidatedAssetsCount,
    required this.importedAt,
  });

  final int importedCount;
  final int skippedDuplicatesCount;
  final int consolidatedAssetsCount;
  final String importedAt;
}

final class PortfolioResetApiResponse {
  const PortfolioResetApiResponse({
    required this.cleared,
    required this.deletedCounts,
    required this.backupJson,
    required this.resetAt,
  });

  final bool cleared;
  final Map<String, int> deletedCounts;
  final String backupJson;
  final String resetAt;
}

abstract interface class PortfolioApiDataSource {
  Future<PortfolioSnapshot> fetchPortfolio({
    String? ownerId,
    bool forSubscription = false,
  });
  Future<WealthDailySeries> wealthDaily(
    String ownerId,
    DateTime from,
    DateTime to, {
    CancellationSignal? cancellation,
  });
  Future<PortfolioTransactionEntity> addTransaction(
    PortfolioTransactionEntity transaction, {
    int? expectedRevision,
  });
  Future<void> updateTransaction(
    String transactionId,
    TransactionCorrection correction, {
    required String ownerId,
    int? expectedRevision,
  });
  Future<void> deleteTransaction(
    String transactionId, {
    required String ownerId,
    int? expectedRevision,
  });
  Future<void> saveCustomProduct(String ownerId, CustomProductEntity product);
  Future<Map<AssetClass, double>> updateClassTargets(
    Map<AssetClass, double> targets,
    String owner,
    int revision,
  );
  Future<ImportCheckpoint?> importProgress(
    String ownerId,
    String id, {
    CancellationSignal? cancellation,
  });
  Future<PortfolioImportApiResponse> importTransactions(
    List<PortfolioTransactionEntity> transactions,
    String ownerId,
    ImportWindow window,
  );
  Future<String> exportPortfolio({String format = 'json'});
  Future<PortfolioResetApiResponse> resetPortfolio({
    required String confirmPhrase,
    required String ownerId,
    required String preview,
    required int revision,
  });
  Future<void> reconcilePortfolio({required String ownerId});
  Future<void> updateAssetValuation({
    required String ownerId,
    required String ticker,
    double? manualBalanceBrl,
    YieldCurveConfig? yieldCurve,
    String? name,
    bool clearManualBalance = false,
  });
}

typedef _ReadKey = ({
  String owner,
  int? generation,
  (int?, int?, int?, int) stamp,
  bool subscription,
});

@LazySingleton(as: PortfolioApiDataSource)
class PortfolioApiDataSourceImpl implements PortfolioApiDataSource {
  /// As gravações de extrato dividem [operations]: uma pendência por titular.
  PortfolioApiDataSourceImpl(this._dio, [PortfolioOperations? operations])
    : _operations = operations ?? PortfolioOperations(_dio);

  final Dio _dio;
  final PortfolioOperations _operations;

  final _reads = <_ReadKey, Future<PortfolioSnapshot>>{};

  @override
  Future<PortfolioSnapshot> fetchPortfolio({
    String? ownerId,
    bool forSubscription = false,
  }) {
    if (ownerId == null) return _fetch(null);
    final key = (
      owner: ownerId,
      generation: SessionAccess.generationOf(_dio),
      stamp: _operations.readStamp(ownerId),
      subscription: forSubscription,
    );
    // Coalesce before entering the Web Lock. Confirmations already own it.
    return _reads.putIfAbsent(key, () {
      final result = forSubscription
          ? withPortfolioLock(ownerId, () => _fetch(key))
          : _fetch(key);
      return result.whenComplete(() {
        _reads.remove(key);
      });
    });
  }

  void _checkRead(_ReadKey? key, {bool settled = false}) {
    if (key == null) return;
    if (SessionAccess.generationOf(_dio) != key.generation ||
        (!settled && _operations.readStamp(key.owner) != key.stamp)) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/v1/portfolio'),
        type: DioExceptionType.cancel,
        message: 'Sessão ou revisão alterada.',
      );
    }
  }

  Future<PortfolioSnapshot> _fetch(_ReadKey? key) async {
    _checkRead(key);
    final ownerId = key?.owner;
    final pending = ownerId == null
        ? null
        : await _operations.resolve(ownerId, generation: key?.generation);
    _checkRead(key);
    final extra = <String, dynamic>{
      'expectedOwnerId': ?ownerId,
      'sessionGeneration': ?key?.generation,
      'skipAutomaticRetry': true,
    };
    final res = ownerId == null
        ? await _dio.get<Map<String, dynamic>>('/api/v1/portfolio')
        : await _dio.get<Map<String, dynamic>>(
            '/api/v1/portfolio',
            queryParameters: {
              'includeIncomeEvidence': true,
              if (key!.subscription) 'useProjection': true,
            },
            options: Options(extra: extra),
          );
    _checkRead(key);
    final data = res.data;
    if (data == null ||
        data['assets'] is! List ||
        data['transactions'] is! List ||
        (ownerId != null && data['ownerId'] != ownerId)) {
      throw const FormatException(
        'Carteira não confirmada para a conta solicitada.',
      );
    }
    var snapshot = _parseSnapshot(data);
    if (ownerId != null &&
        (snapshot.assets.any((a) => a.ownerId != ownerId) ||
            snapshot.transactions.any((t) => t.ownerId != ownerId) ||
            snapshot.customProducts.any((p) => p.ownerId != ownerId) ||
            snapshot.corporateEventOverrides.any(
              (item) => item['ownerId'] != ownerId,
            ))) {
      throw const FormatException('Dados de outra conta na carteira.');
    }
    final report = snapshot.returnReport;
    if (report != null && snapshot.revision != null) {
      Object? body = data['incomeEvidence'];
      // Older hosts ignore the opt-in. Only absence of both keys means legacy.
      if (!data.containsKey('incomeEvidence') &&
          !data.containsKey('incomeEvidenceUnavailable')) {
        try {
          final response = await _dio.get<Map<String, dynamic>>(
            '/api/v1/portfolio/income-evidence',
            options: Options(
              extra: extra,
              receiveTimeout: const Duration(seconds: 5),
            ),
          );
          body = response.data;
        } on DioException catch (error) {
          if (error.type == DioExceptionType.cancel ||
              error.response?.statusCode == 401 ||
              error.response?.statusCode == 403) {
            rethrow;
          }
        }
      }
      _checkRead(key);
      final valid =
          data['incomeEvidenceUnavailable'] != true &&
          body is Map<String, dynamic> &&
          body['managementOnly'] == true &&
          body['revision'] is int &&
          body['revision'] == snapshot.revision &&
          body['evidence'] is List &&
          body['contributions'] is List;
      snapshot = snapshot.copyWith(
        returnReport: report.withIncomeEvidence(
          valid ? decodeIncomeEvidence(body) : null,
        ),
      );
    }
    if (ownerId == null) return snapshot;
    final recovered = await _operations.settle(
      ownerId,
      pending,
      data['coverage']?['revision'] as int?,
      snapshot.transactions.map((t) => t.id).toSet(),
      products: snapshot.customProducts.map((p) => p.id).toSet(),
      tickers: snapshot.assets.map((a) => a.ticker).toSet(),
      targetRevision: snapshot.targetRevision,
    );
    _checkRead(key, settled: true);
    return snapshot.copyWith(recoveredOperation: recovered);
  }

  @override
  Future<WealthDailySeries> wealthDaily(
    String ownerId,
    DateTime from,
    DateTime to, {
    CancellationSignal? cancellation,
  }) async {
    final key = (
      owner: ownerId,
      generation: SessionAccess.generationOf(_dio),
      stamp: _operations.readStamp(ownerId),
      subscription: false,
    );
    final request = CancellableRequest(cancellation);
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio/wealth-daily',
        queryParameters: {'from': wealthDate(from), 'to': wealthDate(to)},
        cancelToken: request.token,
        options: Options(
          extra: {
            'expectedOwnerId': ownerId,
            'sessionGeneration': ?key.generation,
            'skipAutomaticRetry': true,
          },
        ),
      );
      _checkRead(key);
      final data = response.data;
      if (data == null) throw const FormatException('Resposta vazia.');
      return decodeWealthDaily(data);
    } finally {
      request.dispose();
    }
  }

  @override
  Future<PortfolioTransactionEntity> addTransaction(
    PortfolioTransactionEntity tx, {
    int? expectedRevision,
  }) async {
    final payload = transactionPayload(tx);
    final data = await _operations.write(
      tx.ownerId,
      'add',
      (options) => _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/transactions',
        data: payload,
        options: options,
      ),
      expectedRevision: expectedRevision,
    );
    final receipt = data['receipt'];
    final raw =
        data['transaction'] ??
        (receipt == null
            ? null
            : <String, dynamic>{
                ...payload,
                'id': receipt['transactionId'],
                'ownerId': tx.ownerId,
                'createdAt': receipt['recordedAt'],
                'updatedAt': receipt['recordedAt'],
              });
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Resposta sem identidade da transação.');
    }
    final recorded = _parseTransaction(raw, tx.ownerId);
    if (recorded.id.isEmpty ||
        recorded.ownerId != tx.ownerId ||
        receipt['transactionId'] != recorded.id) {
      throw const FormatException('Identidade da transação não confirmada.');
    }
    return recorded;
  }

  @override
  Future<void> updateTransaction(
    String transactionId,
    TransactionCorrection correction, {
    required String ownerId,
    int? expectedRevision,
  }) async {
    final path =
        '/api/v1/portfolio/transactions/${Uri.encodeComponent(transactionId)}';
    await _operations.write(
      ownerId,
      'edit',
      (options) => _dio.put<Map<String, dynamic>>(
        path,
        data: correction.toContract(),
        options: options,
      ),
      subject: transactionId,
      expectedRevision: expectedRevision,
    );
  }

  @override
  Future<void> deleteTransaction(
    String transactionId, {
    required String ownerId,
    int? expectedRevision,
  }) async {
    final path =
        '/api/v1/portfolio/transactions/${Uri.encodeComponent(transactionId)}';
    await _operations.write(
      ownerId,
      'delete',
      (options) => _dio.delete<Map<String, dynamic>>(path, options: options),
      subject: transactionId,
      expectedRevision: expectedRevision,
    );
  }

  @override
  Future<void> saveCustomProduct(
    String ownerId,
    CustomProductEntity product,
  ) async {
    if (product.ownerId != ownerId) {
      throw const FormatException('Produto de outra conta.');
    }
    await _operations.write(
      ownerId,
      'custom-product',
      (options) => _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/custom-products',
        options: options,
        data: {
          'id': product.id,
          'code': product.code,
          'name': product.name,
          'category': product.category,
          'institution': product.institution,
          if (product.taxRegime.isNotEmpty) 'taxRegime': product.taxRegime,
          'curveType': product.curveType.contractValue,
          'rateValue': product.rateValue,
          if (product.notes.isNotEmpty) 'notes': product.notes,
        },
      ),
      subject: product.id,
    );
  }

  @override
  Future<Map<AssetClass, double>> updateClassTargets(
    Map<AssetClass, double> targets,
    String owner,
    int revision,
  ) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/portfolio/targets',
      options: Options(
        headers: {'If-Match': '"$revision"'},
        extra: {'expectedOwnerId': owner, 'skipAutomaticRetry': true},
      ),
      data: {
        // Uma API anterior à classe recusa o pedido que a traz.
        'classTargets': {
          for (final e in targets.entries)
            if (e.key != AssetClass.fundosListados || e.value > 0)
              e.key.label: e.value,
        },
      },
    );
    final data = response.data;
    final raw = data?['classTargets'];
    if (data?['updated'] != true ||
        data?['targetRevision'] != revision + 1 ||
        raw is! Map ||
        raw.length !=
            AssetClass.values.length -
                (raw.containsKey(AssetClass.fundosListados.label) ? 0 : 1)) {
      throw const FormatException();
    }
    final result = {
      for (final c in AssetClass.values)
        c: c == AssetClass.fundosListados && !raw.containsKey(c.label)
            ? 0.0
            : (raw[c.label] as num).toDouble(),
    };
    if (result.values.any((v) => targetUnits(v) == null) ||
        result.values.fold<int>(0, (sum, v) => sum + targetUnits(v)!) !=
            10000) {
      throw const FormatException();
    }
    _operations.targetSaved(owner, revision + 1);
    return result;
  }

  Options _importOptions(String owner) =>
      Options(extra: {'expectedOwnerId': owner, 'skipAutomaticRetry': true});

  @override
  Future<ImportCheckpoint?> importProgress(
    String ownerId,
    String id, {
    CancellationSignal? cancellation,
  }) async =>
      (await _readManifest(ownerId, id, cancellation: cancellation))?.progress;

  Future<({ImportCheckpoint progress, List<dynamic> batches})?> _readManifest(
    String ownerId,
    String id, {
    CancellationSignal? cancellation,
  }) async {
    final request = CancellableRequest(cancellation);
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio/imports/$id',
        cancelToken: request.token,
        options: _importOptions(ownerId),
      );
      final data = response.data!;
      final progress = ImportCheckpoint(
        data['total'] as int,
        data['confirmed'] as int,
        data['ignored'] as int,
        data['revision'] as int,
      );
      if (data['id'] != id ||
          data['version'] != 1 ||
          data['processed'] != progress.processed ||
          progress.confirmed < 0 ||
          progress.ignored < 0 ||
          progress.processed > progress.total ||
          (progress.processed != progress.total &&
              progress.processed % 400 != 0)) {
        throw const FormatException('Progresso inválido.');
      }
      return (progress: progress, batches: data['batches'] as List<dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 404 &&
          data is Map &&
          data['code'] == 'import_not_found') {
        return null;
      }
      rethrow;
    } finally {
      request.dispose();
    }
  }

  @override
  Future<PortfolioImportApiResponse> importTransactions(
    List<PortfolioTransactionEntity> transactions,
    String ownerId,
    ImportWindow window,
  ) async {
    if (transactions.any((tx) => tx.ownerId != ownerId)) {
      throw const FormatException('Esta importação é de outra conta.');
    }
    await _operations.checkPending(ownerId, expectedRevision: window.revision);
    final id = window.id;
    final start = window.index * 400;
    final decisions = window.decisions;
    final ignored = decisions.where((x) => x == 'ignore').length;
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/imports/$id',
        options: _importOptions(ownerId),
        data: {
          'version': 1,
          'total': window.total,
          'index': window.index,
          'revision': window.revision,
          'rows': [
            for (int i = 0; i < transactions.length; i++)
              {
                'position': start + i + 1,
                'decision': decisions[i],
                'transaction': transactionPayload(transactions[i]),
              },
          ],
        },
      );
      final data = response.data!;
      if (data['index'] != window.index ||
          data['revision'] != window.revision + 1 ||
          data['outcomes'] !=
              decisions.map((d) => d == 'ignore' ? 'I' : 'C').join() ||
          data['imported'] != transactions.length - ignored ||
          data['ignored'] != ignored) {
        throw const FormatException('Recibo de importação divergente.');
      }
      _operations.requireRead(ownerId, window.revision + 1);
      return PortfolioImportApiResponse(
        importedCount: transactions.length - ignored,
        skippedDuplicatesCount: ignored,
        consolidatedAssetsCount: data['assets'] as int,
        importedAt: '',
      );
    } on DioException catch (e) {
      if ((e.response?.statusCode ?? 500) < 500) {
        rethrow;
      }
      final manifest = await _readManifest(ownerId, id);
      final progress = manifest?.progress;
      if (progress == null ||
          progress.revision != window.revision + 1 ||
          progress.total != window.total ||
          progress.processed != start + transactions.length) {
        rethrow;
      }
      final batch = manifest!.batches[window.index];
      if (batch['outcomes'] !=
              decisions.map((d) => d == 'ignore' ? 'I' : 'C').join() ||
          batch['revision'] != window.revision + 1) {
        rethrow;
      }
      _operations.requireRead(ownerId, window.revision + 1);
      return PortfolioImportApiResponse(
        importedCount: batch['imported'] as int,
        skippedDuplicatesCount: batch['ignored'] as int,
        consolidatedAssetsCount: batch['assets'] as int,
        importedAt: '',
      );
    }
  }

  @override
  Future<String> exportPortfolio({String format = 'json'}) async {
    final res = await _dio.get<String>(
      '/api/v1/portfolio/export',
      queryParameters: {'format': format},
      options: Options(responseType: ResponseType.plain),
    );
    return res.data ?? '';
  }

  @override
  Future<PortfolioResetApiResponse> resetPortfolio({
    required String confirmPhrase,
    required String ownerId,
    required String preview,
    required int revision,
  }) async {
    await _operations.checkPending(ownerId);
    final restore = confirmPhrase == 'RESTAURAR';
    if (!RegExp(r'^[A-F0-9]{64}$').hasMatch(preview) ||
        ownerId.isEmpty ||
        (!restore && confirmPhrase != 'ZERAR')) {
      throw const FormatException('Prévia inválida.');
    }
    final options = Options(
      extra: {'expectedOwnerId': ownerId, 'skipAutomaticRetry': true},
      headers: {
        'Idempotency-Key': preview,
        'X-Expected-Revision': revision.toString(),
      },
    );
    final expected = restore ? 'restored' : 'cleared';
    Future<Map<String, dynamic>> submit() async {
      final res = await _dio.post<Map<String, dynamic>>(
        restore
            ? '/api/v1/portfolio/reset/$preview/restore'
            : '/api/v1/portfolio/reset',
        data: {'confirmPhrase': confirmPhrase},
        options: options,
      );
      return res.data ?? {};
    }

    Map<String, dynamic> data;
    try {
      data = await submit();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          (error.response?.statusCode ?? 500) < 500) {
        rethrow;
      }
      final status = await _dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio/reset/$preview',
        options: options,
      );
      data = status.data ?? {};
      if (data['id'] != preview ||
          data['revision'] != revision - (restore ? 1 : 0)) {
        rethrow;
      }
      if (data['status'] == (restore ? 'restoring' : 'clearing')) {
        // Only resume an admitted transfer, once, using the same operation.
        data = await submit();
      } else if (data['status'] != expected) {
        rethrow;
      }
    }
    if (data['status'] != null) {
      if (data['status'] != expected ||
          data['id'] != preview ||
          data['revision'] != revision - (restore ? 1 : 0)) {
        throw const FormatException();
      }
      _operations.requireRead(ownerId, revision + 1);
      return PortfolioResetApiResponse(
        cleared: !restore,
        deletedCounts: const {},
        backupJson: '',
        resetAt: '',
      );
    }
    if (restore ||
        data['cleared'] != true ||
        data['backup'] is! Map ||
        data['backup']['ownerId'] != ownerId) {
      throw const FormatException('Resposta de reset inválida.');
    }
    final rawCounts = data['deletedCounts'];
    final counts = <String, int>{};
    if (rawCounts is Map) {
      for (final entry in rawCounts.entries) {
        counts[entry.key.toString()] = _toInt(entry.value);
      }
    }
    final backupRaw = data['backup'];
    final backupJson = backupRaw != null
        ? const JsonEncoder.withIndent('  ').convert(backupRaw)
        : '{}';

    _operations.requireRead(ownerId, revision + 1);
    return PortfolioResetApiResponse(
      cleared: data['cleared'] == true,
      deletedCounts: counts,
      backupJson: backupJson,
      resetAt: (data['resetAt'] ?? '').toString(),
    );
  }

  @override
  Future<void> reconcilePortfolio({required String ownerId}) async {
    await _operations.write(
      ownerId,
      'reconcile',
      (options) => _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/reconcile',
        options: options.copyWith(receiveTimeout: const Duration(seconds: 45)),
      ),
      subject: 'reconcile',
    );
  }

  @override
  Future<void> updateAssetValuation({
    required String ownerId,
    required String ticker,
    double? manualBalanceBrl,
    YieldCurveConfig? yieldCurve,
    String? name,
    bool clearManualBalance = false,
  }) async {
    final symbol = ticker.trim().toUpperCase();
    await _operations.write(
      ownerId,
      'valuation',
      (options) => _dio.put<Map<String, dynamic>>(
        '/api/v1/portfolio/assets/${Uri.encodeComponent(symbol)}/valuation',
        options: options,
        data: {
          'manualBalanceBrl': ?manualBalanceBrl,
          if (clearManualBalance) 'clearManualBalance': true,
          if (yieldCurve != null)
            'yieldCurve': {
              'curveType': yieldCurve.curveType.contractValue,
              'rateValue': yieldCurve.rateValue,
            },
          if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        },
      ),
      subject: symbol,
    );
  }

  static Map<String, dynamic> transactionPayload(
    PortfolioTransactionEntity tx,
  ) => {
    'date': tx.date,
    'group': tx.group.label,
    'type': tx.type.label,
    'ticker': tx.ticker,
    'assetClass': tx.assetClass.label,
    'quantity': tx.quantity,
    'unitPrice': tx.unitPrice,
    'totalBrl': tx.totalBrl,
    'feesBrl': tx.feesBrl,
    'status': tx.status,
    'notes': tx.notes,
    'currency': tx.currency.code,
    if (tx.externalId != null && tx.externalId!.isNotEmpty)
      'externalId': tx.externalId,
    if (tx.eventFactor != null) 'eventFactor': tx.eventFactor,
    if (tx.customProductId != null) 'customProductId': tx.customProductId,
    if (tx.yieldCurve != null)
      'yieldCurve': {
        'curveType': tx.yieldCurve!.curveType.contractValue,
        'rateValue': tx.yieldCurve!.rateValue,
      },
  };

  PortfolioSnapshot _parseSnapshot(Map<String, dynamic> data) {
    final ownerId = (data['ownerId'] ?? '').toString();
    final coverage = data['coverage'];
    if (coverage != null &&
        (coverage is! Map ||
            coverage['complete'] != true ||
            coverage['rejected'] != 0 ||
            coverage['revision'] is! int ||
            !const [
              'current',
              'legacy',
              'empty',
            ].contains(coverage['status']) ||
            (coverage['status'] == 'current' &&
                coverage['projectionRevision'] != coverage['revision']))) {
      throw const FormatException('Carteira incompleta ou em reconciliação.');
    }
    final rawAssets = data['assets'];
    final summaryData = data['consolidatedSummary'];
    final report = decodeReturnReport(
      summaryData is Map ? summaryData['returns'] : null,
      risk: data['risk'],
    );
    final costs = managementCosts(
      coverage is Map && coverage['status'] == 'current' ? report : null,
    );
    final perSymbol = <String, double?>{};
    // The per-instrument summary is the only source once the API publishes it.
    // The observed series may still carry a cumulative rate the summary blocks.
    final summaries = <String, InstrumentReturn>{
      for (final item
          in report?.instrumentReturns ?? const <InstrumentReturn>[])
        item.key: item,
    };
    if (report != null && summaries.isEmpty) {
      for (final instrument in report.instruments) {
        final key = instrument.key;
        final point = instrument.latestAt(report.through);
        if (key != null && point != null) perSymbol[key] = point.linkedPct;
      }
    }
    Map<String, dynamic> withReturn(Map<String, dynamic> item) {
      if (report == null) return item;
      if (summaries.isEmpty) {
        return {
          ...item,
          'profitabilityMethod': 'modified_dietz_monthly',
          'profitabilityPct': perSymbol[item['ticker']],
        };
      }
      final summary =
          summaries[(item['ticker'] ?? '').toString().trim().toUpperCase()];
      return {
        ...item,
        'profitabilityMethod': 'management_instrument',
        'profitabilityPct': summary?.linkedPct,
        'profitabilityQuality': summary?.linkedQuality,
        'profitabilityBlocker': summary?.blocker,
      };
    }

    final assets = <PortfolioAssetEntity>[];
    if (rawAssets is List) {
      for (final item in rawAssets) {
        if (item is Map<String, dynamic>) {
          assets.add(
            _parseAsset(withReturn(item), ownerId, costs[item['ticker']]),
          );
        }
      }
    }

    final rawTxs = data['transactions'];
    final transactions = <PortfolioTransactionEntity>[];
    if (rawTxs is List) {
      for (final item in rawTxs) {
        if (item is Map<String, dynamic>) {
          transactions.add(_parseTransaction(item, ownerId));
        }
      }
    }

    final rawProducts = data['customProducts'];
    final customProducts = <CustomProductEntity>[];
    if (rawProducts is List) {
      for (final item in rawProducts) {
        if (item is Map<String, dynamic>) {
          customProducts.add(_parseCustomProduct(item, ownerId));
        }
      }
    }

    final rawOverrides = data['corporateEventOverrides'] ?? const <Object?>[];
    if (rawOverrides is! List ||
        rawOverrides.any((o) => o is! Map<String, dynamic>) ||
        rawProducts != null &&
            (rawProducts is! List ||
                rawProducts.length != customProducts.length)) {
      throw const FormatException('Produtos ou ajustes inválidos.');
    }
    if (coverage is Map &&
        (coverage['assetCount'] != assets.length ||
            coverage['transactionCount'] != transactions.length)) {
      throw const FormatException('Contagem divergente na carteira recebida.');
    }

    final rawTargets = data['classTargets'];
    final classTargets = <AssetClass, double>{
      ...PortfolioSnapshot.defaultClassTargets,
    };
    if (rawTargets is Map) {
      for (final entry in rawTargets.entries) {
        if (!AssetClass.values.any((c) => c.label == entry.key)) continue;
        final ac = AssetClass.fromContract(entry.key.toString());
        classTargets[ac] = _toDouble(entry.value);
      }
    }

    final consolidatedHistory = <MonthlyWealthPointEntity>[];
    final classSummaries = <AssetClassPerformanceSummaryEntity>[];
    final monthlyProfitability = <MonthlyProfitabilityPointEntity>[];
    double? totalVariationPct;
    double? totalProfitabilityPct;
    final rawSummary = data['consolidatedSummary'];
    if (rawSummary is Map) {
      totalVariationPct = _toNullableDouble(rawSummary['totalVariationPct']);
      totalProfitabilityPct = _toNullableDouble(
        rawSummary['totalProfitabilityPct'],
      );
      if (rawSummary['monthlyHistory'] is List) {
        for (final item in rawSummary['monthlyHistory'] as List) {
          if (item is Map) {
            final month = (item['month'] ?? '').toString();
            if (month.isEmpty) continue;
            final label = (item['label'] ?? month).toString();
            final first = _toDouble(item['wealthBrl'], fallback: double.nan);
            final second = _toDouble(item['investedBrl'], fallback: double.nan);
            if (!first.isFinite || !second.isFinite) continue;
            consolidatedHistory.add(
              MonthlyWealthPointEntity(
                month: month,
                label: label,
                wealthBrl: first,
                investedBrl: second,
              ),
            );
          }
        }
      }
      if (rawSummary['classSummaries'] is List) {
        for (final item in rawSummary['classSummaries'] as List) {
          if (item is Map) {
            classSummaries.add(
              AssetClassPerformanceSummaryEntity(
                assetClass: AssetClass.fromContract(
                  (item['assetClass'] ?? '').toString(),
                ),
                assetCount: _toInt(item['assetCount']),
                balanceBrl: _toDouble(item['balanceBrl']),
                investedBrl: _toDouble(item['investedBrl']),
                weightPct: _toDouble(item['weightPct']),
                variationPct: _toNullableDouble(item['variationPct']),
                profitabilityPct: _toNullableDouble(item['profitabilityPct']),
              ),
            );
          }
        }
      }
      if (rawSummary['monthlyProfitability'] is List) {
        for (final item in rawSummary['monthlyProfitability'] as List) {
          if (item is Map) {
            final month = (item['month'] ?? '').toString();
            if (month.isEmpty) continue;
            final label = (item['label'] ?? month).toString();
            final first = _toDouble(
              item['portfolioTwrPct'],
              fallback: double.nan,
            );
            final second = _toDouble(item['cdiTwrPct'], fallback: double.nan);
            if (!first.isFinite || !second.isFinite) continue;
            monthlyProfitability.add(
              MonthlyProfitabilityPointEntity(
                month: month,
                label: label,
                portfolioTwrPct: first,
                cdiTwrPct: second,
              ),
            );
          }
        }
      }
    }

    DividendsConsolidatedSummaryEntity? dividendsSummary;
    if (rawSummary is Map && rawSummary['dividendsSummary'] is Map) {
      final rawDiv = rawSummary['dividendsSummary'] as Map;
      final monthlySeries = <ConsolidatedMonthlyDividendEntity>[];
      if (rawDiv['monthlySeries'] is List) {
        for (final item in rawDiv['monthlySeries'] as List) {
          if (item is Map) {
            final month = (item['month'] ?? '').toString();
            if (month.isEmpty) continue;
            final byClass = <AssetClass, double>{};
            if (item['byClass'] is Map) {
              for (final e in (item['byClass'] as Map).entries) {
                byClass[AssetClass.fromContract(e.key.toString())] = _toDouble(
                  e.value,
                );
              }
            }
            monthlySeries.add(
              ConsolidatedMonthlyDividendEntity(
                month: month,
                totalBrl: _toDouble(item['totalBrl']),
                byClass: Map.unmodifiable(byClass),
              ),
            );
          }
        }
      }

      final byTicker = <ConsolidatedDividendsByTickerEntity>[];
      if (rawDiv['byTicker'] is List) {
        for (final item in rawDiv['byTicker'] as List) {
          if (item is Map) {
            final ticker = (item['ticker'] ?? '').toString().toUpperCase();
            if (ticker.isEmpty) continue;
            byTicker.add(
              ConsolidatedDividendsByTickerEntity(
                ticker: ticker,
                assetClass: AssetClass.fromContract(
                  (item['assetClass'] ?? '').toString(),
                ),
                totalAllTimeBrl: _toDouble(item['totalAllTimeBrl']),
                total12mBrl: _toDouble(item['total12mBrl']),
                sharePct: _toDouble(item['sharePct']),
                eventsCount: _toInt(item['eventsCount']),
              ),
            );
          }
        }
      }

      final entries = <ConsolidatedDividendEntryEntity>[];
      if (rawDiv['entries'] is List) {
        for (final item in rawDiv['entries'] as List) {
          if (item is Map) {
            final ticker = (item['ticker'] ?? '').toString().toUpperCase();
            if (ticker.isEmpty) continue;
            entries.add(
              ConsolidatedDividendEntryEntity(
                id: (item['id'] ?? '').toString(),
                date: (item['date'] ?? '').toString(),
                exDate: (item['exDate'] ?? '').toString(),
                ticker: ticker,
                assetClass: AssetClass.fromContract(
                  (item['assetClass'] ?? '').toString(),
                ),
                type: (item['type'] ?? 'Dividendo').toString(),
                quantity: _toDouble(item['quantity']),
                unitAmountNative: _toDouble(item['unitAmountNative']),
                currency: (item['currency'] ?? 'BRL').toString(),
                fxRate: _toDouble(item['fxRate'], fallback: 1.0),
                netTotalBrl: _toDouble(item['netTotalBrl']),
                source: (item['source'] ?? 'market').toString(),
                label: (item['label'] ?? '').toString(),
                status: (item['status'] ?? 'Pago').toString(),
              ),
            );
          }
        }
      }

      dividendsSummary = DividendsConsolidatedSummaryEntity(
        totalAllTimeBrl: _toDouble(rawDiv['totalAllTimeBrl']),
        total12mBrl: _toDouble(rawDiv['total12mBrl']),
        monthlyAverage12mBrl: _toDouble(rawDiv['monthlyAverage12mBrl']),
        yoyGrowthPct: _toDouble(rawDiv['yoyGrowthPct']),
        projectedAnnualBrl: _toDouble(rawDiv['projectedAnnualBrl']),
        monthlySeries: List.unmodifiable(monthlySeries),
        byTicker: List.unmodifiable(byTicker),
        entries: List.unmodifiable(entries),
        upcomingTotalBrl: _toDouble(rawDiv['upcomingTotalBrl']),
        incomeBook: decodeIncomeBook(rawDiv['incomeBook']),
      );
    }

    final wealth = decodeWealthSummary(rawSummary);
    return PortfolioSnapshot(
      wealthPeak: wealth.peak,
      maxDrawdown: wealth.drawdown,
      fromPeakPct: wealth.fromPeakPct,
      wealthDailyUnavailable: wealth.unavailable,
      revision: coverage?['revision'] as int?,
      fire: decodeFireReference(data['fire']),
      targetRevision: coverage?['targetRevision'] as int? ?? 0,
      projectionRevision: coverage?['projectionRevision'] as int?,
      lastProjectionAt: coverage?['lastProjectionAt'] as String?,
      resetPreview: coverage?['resetEnabled'] == true
          ? coverage['resetPreview'] as String?
          : null,
      importEpoch: coverage?['importEpoch'] as int? ?? 0,
      restoreId: coverage?['restoreId'] as String?,
      assets: assets,
      transactions: transactions,
      customProducts: customProducts,
      corporateEventOverrides: List.unmodifiable(
        rawOverrides.map((e) => Map<String, Object?>.unmodifiable(e as Map)),
      ),
      classTargets: classTargets,
      returnReport: report,
      consolidatedHistory: List.unmodifiable(consolidatedHistory),
      totalVariationPct: totalVariationPct,
      totalProfitabilityPct: totalProfitabilityPct,
      classSummaries: List.unmodifiable(classSummaries),
      monthlyProfitability: List.unmodifiable(monthlyProfitability),
      dividendsSummary: dividendsSummary,
      sourceNotices: decodeSourceNotices(data['sourceNotices']),
    );
  }

  PortfolioAssetEntity _parseAsset(
    Map<String, dynamic> m,
    String fallbackUid,
    double? managementCost,
  ) {
    final ticker = (m['ticker'] ?? '').toString().toUpperCase();
    final balance = _toDouble(m['balanceBrl']);
    final original = m['pricing'];
    final estimated =
        managementCost != null &&
        m['currency'] == 'USD' &&
        AssetClass.fromContract(m['assetClass']?.toString()) ==
            AssetClass.stocksEua &&
        original is Map &&
        original['reason'] == 'missing_cost_fx' &&
        original['costBrl'] == null &&
        original['valueBrl'] is num &&
        balance.isFinite &&
        balance == original['valueBrl'] &&
        _toDouble(m['quantity']) > 0;
    if (estimated) {
      // Only this read model is enriched. Preserve the original book and its tax basis.
      m = {
        ...m,
        'investedBrl': managementCost,
        'pricing': {
          ...original,
          'reason': null,
          'costBrl': managementCost,
          'costSource': 'ptax',
        },
        'variationPct': (balance - managementCost) / managementCost * 100,
        'grossProfitBrl': balance - managementCost,
        'grossProfitPct': (balance - managementCost) / managementCost * 100,
      };
    }
    final invested = _toDouble(m['investedBrl']);
    final curve = _parseCurve(m['yieldCurve']);

    final personalReturnPct =
        (m["pricing"] is Map && (m["pricing"] as Map)["reason"] != null)
        ? null
        : invested > 0
        ? ((balance - invested) / invested) * 100.0
        : 0.0;

    final assetClass = AssetClass.fromContract(
      (m['assetClass'] ?? 'Ações BR').toString(),
    );
    final rawProfile = m['displayProfile'];
    final displayProfile = rawProfile is Map<String, dynamic>
        ? AssetDisplayProfileEntity.fromJson(
            rawProfile,
            fallbackClass: assetClass,
          )
        : AssetDisplayProfileEntity.fallbackForAssetClass(assetClass);
    final dailyChange = _toNullableDouble(m['dailyChangePct']);

    return PortfolioAssetEntity(
      id: (m['id'] ?? ticker).toString(),
      ownerId: (m['ownerId'] ?? fallbackUid).toString(),
      ticker: ticker,
      name: (m['name'] ?? ticker).toString(),
      assetClass: assetClass,
      sector: (m['sector'] ?? 'Outros').toString(),
      currency: CurrencyCode.fromContract((m['currency'] ?? 'BRL').toString()),
      quantity: _toDouble(m['quantity']),
      avgPrice: _toDouble(m['avgPrice']),
      currentPrice: _toDouble(m['currentPrice']),
      fxRate: _toDouble(m['fxRate'], fallback: 1.0),
      fxCoverage: estimated ? FxCoverage.parcial : FxCoverage.confirmado,
      balanceBrl: balance,
      investedBrl: invested,
      priceChangePct: dailyChange ?? _toDouble(m['priceChangePct']),
      personalReturnPct: personalReturnPct,
      targetPct: _toDouble(m['targetPct']),
      customProductId: m['customProductId']?.toString(),
      yieldCurve: curve,
      manualBalanceBrl: _toNullableDouble(m['manualBalanceBrl']),
      displayProfile: displayProfile,
      dailyChangePct: dailyChange,
      investedNative: _toNullableDouble(m['investedNative']),
      balanceNative: _toNullableDouble(m['balanceNative']),
      grossProfitBrl: _toNullableDouble(m['grossProfitBrl']),
      grossProfitPct: _toNullableDouble(m['grossProfitPct']),
      estimatedIrRatePct: _toNullableDouble(m['estimatedIrRatePct']),
      estimatedIrBrl: _toNullableDouble(m['estimatedIrBrl']),
      netBalanceBrl: _toNullableDouble(m['netBalanceBrl']),
      netProfitBrl: _toNullableDouble(m['netProfitBrl']),
      netProfitPct: _toNullableDouble(m['netProfitPct']),
      variationPct: _toNullableDouble(m['variationPct']),
      profitabilityPct: _toNullableDouble(m['profitabilityPct']),
      totalDividendsBrl: _toNullableDouble(m['totalDividendsBrl']),
      pricing: (m['pricing'] as Map?)?.cast<String, dynamic>(),
      profitabilityMethod: m['profitabilityMethod']?.toString(),
      profitabilityQuality: m['profitabilityQuality']?.toString(),
      profitabilityBlocker: m['profitabilityBlocker']?.toString(),
      createdAt: _parseDate(m['createdAt']),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  double? _toNullableDouble(Object? raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().replaceAll(',', '.'));
  }

  /// Sem referência gravada, vale a da configuração da plataforma.
  YieldCurveConfig? _parseCurve(Object? raw) {
    final settings = SettingsApi.settingsOf(_dio);
    return PortfolioAssetModel.readYieldCurve(
      raw is Map
          ? {
              ...raw,
              'curveType': (raw['curveType'] ?? 'pct_cdi').toString(),
              'rateValue': _toDouble(raw['rateValue']),
            }
          : null,
      cdiFallbackPct: settings.cdiFallbackPct,
      ipcaFallbackPct: settings.ipcaFallbackPct,
    );
  }

  PortfolioTransactionEntity _parseTransaction(
    Map<String, dynamic> m,
    String fallbackUid,
  ) {
    return PortfolioTransactionEntity(
      id: (m['id'] ?? '').toString(),
      ownerId: (m['ownerId'] ?? fallbackUid).toString(),
      date: (m['date'] ?? '').toString(),
      group: TransactionGroup.fromContract(
        (m['group'] ?? 'Negociação').toString(),
      ),
      type: TransactionType.fromContract((m['type'] ?? 'Compra').toString()),
      ticker: m['ticker']?.toString(),
      assetClass: AssetClass.fromContract(
        (m['assetClass'] ?? 'Ações BR').toString(),
      ),
      quantity: m['quantity'] != null ? _toDouble(m['quantity']) : null,
      unitPrice: m['unitPrice'] != null ? _toDouble(m['unitPrice']) : null,
      totalBrl: _toDouble(m['totalBrl']),
      feesBrl: _toDouble(m['feesBrl']),
      status: (m['status'] ?? 'Confirmado').toString(),
      notes: (m['notes'] ?? '').toString(),
      customProductId: m['customProductId']?.toString(),
      yieldCurve: _parseCurve(m['yieldCurve']),
      currency: CurrencyCode.fromContract((m['currency'] ?? 'BRL').toString()),
      externalId: m['externalId']?.toString(),
      eventFactor: m['eventFactor'] != null
          ? _toDouble(m['eventFactor'])
          : null,
      createdAt: _parseDate(m['createdAt']),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  CustomProductEntity _parseCustomProduct(
    Map<String, dynamic> m,
    String fallbackUid,
  ) {
    return CustomProductEntity(
      id: (m['id'] ?? '').toString(),
      ownerId: (m['ownerId'] ?? fallbackUid).toString(),
      code: (m['code'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      category: (m['category'] ?? 'Renda Fixa').toString(),
      institution: (m['institution'] ?? '').toString(),
      taxRegime: (m['taxRegime'] ?? '').toString(),
      curveType: YieldCurveType.fromContract(
        (m['curveType'] ?? 'pct_cdi').toString(),
      ),
      rateValue: _toDouble(m['rateValue']),
      notes: (m['notes'] ?? '').toString(),
      createdAt: _parseDate(m['createdAt']),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  static DateTime _parseDate(Object? v) {
    if (v is DateTime) return v;
    if (v is String && v.isNotEmpty) {
      return DateTime.tryParse(v) ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }

  static double _toDouble(Object? v, {double fallback = 0.0}) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }

  static int _toInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
