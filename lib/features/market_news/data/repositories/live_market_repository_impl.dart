import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_reads.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/follow_up_readings_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/market_intelligence_models.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:get_it/get_it.dart' show Disposable;
import 'package:shared_preferences/shared_preferences.dart';

import 'market_transport.dart';

@LazySingleton(as: LiveMarketRepository)
class LiveMarketRepositoryImpl implements LiveMarketRepository, Disposable {
  LiveMarketRepositoryImpl(this._dio, this._firestore, this._prefs);

  static const String _alertsLocalKey = 'comprei_no_topo_price_alerts_v1';
  static const int _alertsLimit = 100;

  final Dio _dio;
  late final _reads = MarketReads(_dio);
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  final StreamController<List<PriceAlertEntity>> _localAlertsController =
      StreamController<List<PriceAlertEntity>>.broadcast();

  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) async {
    try {
      final response = await withMarketRead(
        read,
        (token) => _reads.get('/api/market/candles', {
          'symbol': symbol.trim(),
          'range': range,
          'interval': interval,
        }, cancelToken: token),
      );
      if (response.data != null) {
        return Success(CandleSeriesModel.fromJson(response.data!).entity);
      }
      return const Err(
        ServerFailure(message: 'Resposta vazia ao buscar velas.'),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível carregar o gráfico de velas.'),
      );
    }
  }

  @override
  Future<Result<List<NewsItemEntity>>> fetchNews({
    MarketRead? read,
    List<String> portfolioTickers = const [],
  }) => _news(read, portfolioTickers, {
    if (const bool.fromEnvironment('FEED_V2', defaultValue: true))
      'feedVersion': 2,
  });

  @override
  Future<Result<FeedItems<NewsItemEntity>>> fetchNewsFeed(
    NewsFeedQuery query, {
    MarketRead? read,
  }) => _news(read, query.tickers, {
    'feedVersion': 3,
    'minImportance': ?query.minImportance,
    if (query.eventTypes.isNotEmpty)
      'eventTypes': query.eventTypes.map((type) => type.wire).join(','),
    if (query.from case final from?) 'from': isoDay(from),
    if (query.to case final to?) 'to': isoDay(to),
  }, max: query.maxItems);

  /// As páginas de um pedido. Com [max], para quando ele basta, e o que ficou de
  /// fora não conta como feed parcial.
  Future<Result<FeedItems<NewsItemEntity>>> _news(
    MarketRead? read,
    List<String> tickers,
    Map<String, Object> parameters, {
    int? max,
  }) async {
    try {
      final tickersParam = tickers
          .map((t) => t.trim().toUpperCase())
          .where((t) => t.isNotEmpty)
          .toSet()
          .join(',');

      final unavailable = <String>{};
      final items = <String, NewsItemEntity>{};
      var partial = false;
      var received = 0;
      var page = 1;
      var total = 0;
      final generation = _reads.generation;
      do {
        _reads.checkSession(generation, '/api/market/news');
        if (read?.cancelled == true) {
          return const Err(
            ServerFailure(code: 'cancelled', message: 'Consulta cancelada.'),
          );
        }
        final response = await withMarketRead(
          read,
          (token) => _dio.get<Map<String, dynamic>>(
            '/api/market/news',
            cancelToken: token,
            queryParameters: {
              if (tickersParam.isNotEmpty) 'tickers': tickersParam,
              'page': page,
              ...parameters,
              'limit': max != null && max < 50 ? max : 50,
            },
            options: Options(
              receiveTimeout: const Duration(seconds: 25),
              extra: {
                'sessionGeneration': ?generation,
                'skipAutomaticRetry': true,
              },
            ),
          ),
        );
        _reads.checkSession(generation, '/api/market/news');
        final batch = (response.data?['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((m) => NewsItemModel.fromJson(m).entity)
            .toList(growable: false);
        final coverage = response.data?['coverage'] as Map?;
        if (coverage?['status'] == 'unavailable') {
          return const Err(
            ServerFailure(message: 'Fontes indisponíveis. Tente novamente.'),
          );
        }
        partial = partial || coverage?['status'] == 'partial';
        unavailable.addAll(jsonTexts(coverage?['unavailable']));
        received += batch.length;
        for (final item in batch) {
          items[item.id] = item;
        }
        total = (response.data?['total'] as num?)?.toInt() ?? received;
        if (batch.isEmpty) break;
        page += 1;
      } while (received < total &&
          page <= 100 &&
          (max == null || items.length < max));
      final enough = max != null && items.length >= max;
      return Success(
        FeedItems(
          enough ? items.values.take(max) : items.values,
          partial:
              partial ||
              (!enough && (received < total || items.length < total)),
          unavailable: unavailable.toList(),
        ),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(
          message: 'Não foi possível carregar as notícias do mercado.',
        ),
      );
    }
  }

  @override
  Future<Result<FocusBulletinEntity>> fetchFocusIndicators({
    MarketRead? read,
  }) async {
    try {
      final response = await withMarketRead(read, _reads.macro);
      final rows = (response.data?['focus'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((row) {
            final indicator = (row['indicator'] ?? row['name'] ?? '')
                .toString();
            final unit = (row['unit'] ?? '').toString();
            final y2026 =
                (row['y2026'] as num?)?.toDouble() ??
                (row['value2026'] as num?)?.toDouble();
            final y2027 =
                (row['y2027'] as num?)?.toDouble() ??
                (row['value2027'] as num?)?.toDouble();
            return FocusIndicatorEntity(
              name: indicator,
              unit: unit,
              value2026: y2026,
              value2027: y2027,
              value2028:
                  (row['y2028'] as num?)?.toDouble() ??
                  (row['value2028'] as num?)?.toDouble(),
              value2029:
                  (row['y2029'] as num?)?.toDouble() ??
                  (row['value2029'] as num?)?.toDouble(),
              weekly: {
                for (final entry in (row['weekly'] as Map? ?? const {}).entries)
                  entry.key.toString(): [
                    for (final p in (entry.value as List).whereType<Map>())
                      if (p['date'] is String && p['median'] is num)
                        (
                          date: p['date'] as String,
                          median: (p['median'] as num).toDouble(),
                        ),
                  ],
              },
              trend4Weeks: const [],
            );
          })
          .where((row) => row.name.isNotEmpty && row.visibleHorizons.isNotEmpty)
          .toList(growable: false);
      return Success(
        FocusBulletinEntity(
          indicators: rows,
          source: (response.data?['source'] ?? '').toString(),
          updatedAt: (response.data?['updatedAt'] ?? '').toString(),
        ),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível carregar o Boletim Focus.'),
      );
    }
  }

  @override
  Future<Result<List<MarketEventEntity>>> fetchMarketCalendar({
    MarketRead? read,
    List<String> tickers = const [],
    String? from,
    String? to,
    String? category,
  }) async {
    try {
      final tickerParam = tickers
          .map((t) => t.trim().toUpperCase())
          .where((t) => t.isNotEmpty)
          .toSet()
          .join(',');
      final unavailable = <String>{};
      final items = <String, MarketEventEntity>{};
      var partial = false;
      var received = 0;
      var page = 1;
      var total = 0;
      final generation = _reads.generation;
      do {
        _reads.checkSession(generation, '/api/market/calendar');
        if (read?.cancelled == true) {
          return const Err(
            ServerFailure(code: 'cancelled', message: 'Consulta cancelada.'),
          );
        }
        final response = await withMarketRead(
          read,
          (token) => _dio.get<Map<String, dynamic>>(
            '/api/market/calendar',
            cancelToken: token,
            queryParameters: {
              if (tickerParam.isNotEmpty) 'tickers': tickerParam,
              'from': ?from,
              'to': ?to,
              if (category != null && category.isNotEmpty) 'category': category,
              'page': page,
              if (const bool.fromEnvironment('FEED_V2', defaultValue: true))
                'feedVersion': 2,
              'limit': 100,
            },
            options: Options(
              receiveTimeout: const Duration(seconds: 25),
              extra: {
                'sessionGeneration': ?generation,
                'skipAutomaticRetry': true,
              },
            ),
          ),
        );
        _reads.checkSession(generation, '/api/market/calendar');
        final batch = (response.data?['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (m) => MarketEventEntity(
                id: (m['id'] ?? '').toString(),
                date: (m['eventDate'] ?? m['date'] ?? '').toString(),
                source: m['source']?.toString(),
                confirmation: m['confirmation']?.toString(),
                recordDate: m['recordDate']?.toString(),
                exDate: m['exDate']?.toString(),
                paymentDate: m['paymentDate']?.toString(),
                title: (m['title'] ?? '').toString(),
                category: (m['category'] ?? '').toString(),
                ticker: m['ticker']?.toString(),
                status: EarningsStatus.values.asNameMap()[m['status']],
                fiscalPeriod: jsonText(m['fiscalPeriod']),
                callDate: jsonText(m['callDate']),
                tradingStart: jsonText(m['tradingStart']),
                tradingEnd: jsonText(m['tradingEnd']),
                priceUnit: jsonNumber(m['priceUnit']),
              ),
            )
            .toList(growable: false);
        final coverage = response.data?['coverage'] as Map?;
        if (coverage?['status'] == 'unavailable') {
          return const Err(
            ServerFailure(message: 'Fontes indisponíveis. Tente novamente.'),
          );
        }
        partial = partial || coverage?['status'] == 'partial';
        unavailable.addAll(jsonTexts(coverage?['unavailable']));
        received += batch.length;
        for (final item in batch) {
          items['${item.ticker}|${item.id}'] = item;
        }
        total = (response.data?['total'] as num?)?.toInt() ?? received;
        if (batch.isEmpty) break;
        page += 1;
      } while (received < total && page <= 100);
      return Success(
        FeedItems(
          items.values,
          partial: partial || received < total || items.length < total,
          unavailable: unavailable.toList(),
        ),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível carregar o calendário.'),
      );
    }
  }

  @override
  Stream<List<PriceAlertEntity>> watchPriceAlerts({
    required String ownerId,
    required bool isAuthenticated,
  }) {
    if (!isAuthenticated || ownerId == 'guest') {
      return _watchLocalAlerts();
    }
    return _firestore
        .collection('users')
        .doc(ownerId)
        .collection('priceAlerts')
        .where('ownerId', isEqualTo: ownerId)
        .limit(_alertsLimit)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => PriceAlertModel.fromFirestore(
                  d.data(),
                  documentId: d.id,
                ).entity,
              )
              .toList(growable: false),
        );
  }

  @override
  Future<Result<PriceAlertEntity>> upsertPriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required PriceAlertEntity alert,
  }) async {
    try {
      final docId = AppFormatters.sanitizeDocId(alert.id);
      final normalized = alert.copyWith(
        id: docId,
        ownerId: ownerId,
        ticker: alert.ticker.trim().toUpperCase(),
      );

      if (isAuthenticated && ownerId != 'guest') {
        final ref = _firestore
            .collection('users')
            .doc(ownerId)
            .collection('priceAlerts')
            .doc(docId);
        await _firestore.runTransaction((tx) async {
          final current = await tx.get(ref);
          tx.set(
            ref,
            PriceAlertModel(entity: normalized)
                .toFirestore(isCreate: !current.exists),
            SetOptions(merge: true),
          );
        });
        return Success(normalized);
      }

      final current = _readLocalAlerts();
      final next = [...current.where((a) => a.id != docId), normalized];
      await _saveLocalAlerts(next);
      return Success(normalized);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: 'Não foi possível salvar o alerta. Tente de novo.',
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível salvar o alerta.'),
      );
    }
  }

  @override
  Future<Result<void>> deletePriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required String alertId,
  }) async {
    try {
      final docId = AppFormatters.sanitizeDocId(alertId);
      if (isAuthenticated && ownerId != 'guest') {
        await _firestore
            .collection('users')
            .doc(ownerId)
            .collection('priceAlerts')
            .doc(docId)
            .delete();
        return const Success(null);
      }
      final current = _readLocalAlerts();
      await _saveLocalAlerts(
        current.where((a) => a.id != docId).toList(growable: false),
      );
      return const Success(null);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: 'Não foi possível remover o alerta. Tente de novo.',
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível remover o alerta.'),
      );
    }
  }

  Stream<List<PriceAlertEntity>> _watchLocalAlerts() async* {
    yield _readLocalAlerts();
    yield* _localAlertsController.stream;
  }

  List<PriceAlertEntity> _readLocalAlerts() {
    final raw = _prefs.getString(_alertsLocalKey);
    if (raw == null || raw.isEmpty) {
      final now = DateTime.now().toUtc();
      return [
        PriceAlertEntity(
          id: 'alert_ITUB4_below',
          ownerId: 'guest',
          ticker: 'ITUB4',
          ruleType: AlertRuleType.belowPrice,
          targetValue: 36.50,
          note: 'Oportunidade de aporte abaixo do teto',
          active: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map((m) => PriceAlertModel.fromJson(m).entity)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocalAlerts(List<PriceAlertEntity> alerts) async {
    final encoded = jsonEncode(
      alerts.map((a) => PriceAlertModel(entity: a).toJson()).toList(),
    );
    await _prefs.setString(_alertsLocalKey, encoded);
    if (!_localAlertsController.isClosed) {
      _localAlertsController.add(alerts);
    }
  }

  @override
  Future<void> onDispose() async {
    await _localAlertsController.close();
  }
}
