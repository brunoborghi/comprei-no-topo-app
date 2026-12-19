import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/market_intelligence_models.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: LiveMarketRepository)
class LiveMarketRepositoryImpl implements LiveMarketRepository {
  LiveMarketRepositoryImpl(
    this._dio,
    this._firestore,
    this._prefs,
  );

  static const String _alertsLocalKey = 'comprei_no_topo_price_alerts_v1';
  static const int _alertsLimit = 100;

  final Dio _dio;
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  final StreamController<List<PriceAlertEntity>> _localAlertsController =
      StreamController<List<PriceAlertEntity>>.broadcast();

  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/market/candles',
        queryParameters: {
          'symbol': symbol.trim(),
          'range': range,
          'interval': interval,
        },
      );
      if (response.data != null) {
        return Success(CandleSeriesModel.fromJson(response.data!).entity);
      }
      return const Err(
        ServerFailure(message: 'Resposta vazia ao buscar velas OHLCV.'),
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
    List<String> portfolioTickers = const [],
  }) async {
    try {
      final tickersParam = portfolioTickers
          .map((t) => t.trim().toUpperCase())
          .where((t) => t.isNotEmpty)
          .take(8)
          .join(',');

      final response = await _dio.get<Map<String, dynamic>>(
        '/api/market/news',
        queryParameters: {
          if (tickersParam.isNotEmpty) 'tickers': tickersParam,
        },
      );
      final items = (response.data?['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((m) => NewsItemModel.fromJson(m).entity)
          .toList(growable: false);
      return Success(items);
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível carregar as notícias do mercado.'),
      );
    }
  }

  @override
  List<FocusIndicatorEntity> getFocusIndicators() {
    return const [
      FocusIndicatorEntity(
        name: 'Selic',
        unit: '% a.a.',
        value2026: 12.25,
        value2027: 10.50,
        trend4Weeks: [11.75, 12.00, 12.25, 12.25],
      ),
      FocusIndicatorEntity(
        name: 'IPCA',
        unit: '%',
        value2026: 4.55,
        value2027: 4.00,
        trend4Weeks: [4.42, 4.48, 4.52, 4.55],
      ),
      FocusIndicatorEntity(
        name: 'PIB',
        unit: '%',
        value2026: 2.10,
        value2027: 2.00,
        trend4Weeks: [2.00, 2.05, 2.08, 2.10],
      ),
      FocusIndicatorEntity(
        name: 'Câmbio (USD)',
        unit: 'R\$',
        value2026: 5.70,
        value2027: 5.65,
        trend4Weeks: [5.60, 5.65, 5.68, 5.70],
      ),
    ];
  }

  @override
  List<MarketEventEntity> getMarketCalendar() {
    return const [
      MarketEventEntity(
        id: 'ev_copom',
        date: '2026-12-22',
        title: 'Ata do Copom — Banco Central do Brasil',
        category: 'Copom',
      ),
      MarketEventEntity(
        id: 'ev_fed',
        date: '2026-12-28',
        title: 'Decisão de Juros FOMC / Federal Reserve',
        category: 'Fed',
      ),
      MarketEventEntity(
        id: 'ev_itub',
        date: '2026-12-30',
        title: 'Data-Com JCP Mensal Itaú Unibanco',
        category: 'Datas-Com',
        ticker: 'ITUB4',
      ),
      MarketEventEntity(
        id: 'ev_wege',
        date: '2027-01-18',
        title: 'Divulgação de Resultados 4T26 WEG',
        category: 'Balanços',
        ticker: 'WEGE3',
      ),
    ];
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
        await _firestore
            .collection('users')
            .doc(ownerId)
            .collection('priceAlerts')
            .doc(docId)
            .set(
              PriceAlertModel(entity: normalized).toFirestore(isCreate: true),
              SetOptions(merge: true),
            );
      }

      final current = _readLocalAlerts();
      final next = [
        ...current.where((a) => a.id != docId),
        normalized,
      ];
      await _saveLocalAlerts(next);
      return Success(normalized);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.message ?? 'Erro ao salvar alerta de preço.',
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
      }
      final current = _readLocalAlerts();
      await _saveLocalAlerts(
        current.where((a) => a.id != docId).toList(growable: false),
      );
      return const Success(null);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.message ?? 'Erro ao remover alerta de preço.',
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
}
