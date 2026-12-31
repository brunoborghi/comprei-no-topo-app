// Na raiz de test pelo mesmo motivo de tradingview_web_lifecycle_test.dart.
@TestOn('chrome')
library;

import 'dart:js_interop';

import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

@JS('eval')
external void _eval(String source);

@JS('slowApi.log')
external JSArray<JSString> get _log;

/// Só a rede é trocada. O adaptador do Dio para o navegador é o de produção.
/// Como no servidor, o recálculo termina mesmo que o app desista de esperar.
const _server = '''
window.realXhr = window.realXhr || window.XMLHttpRequest;
window.slowApi = {log: [], revision: 7, delay: 400, receipt: null};
window.XMLHttpRequest = class extends EventTarget {
  constructor() {
    super();
    this.upload = new EventTarget();
    this.headers = {};
    this.readyState = 0;
    this.status = 0;
    this.statusText = '';
    this.timeout = 0;
  }
  open(method, url) {
    this.method = method;
    this.responseURL = url;
    this.path = new URL(url).pathname;
    this.readyState = 1;
  }
  setRequestHeader(name, value) { this.headers[name.toLowerCase()] = value; }
  getAllResponseHeaders() { return 'content-type: application/json\\r\\n'; }
  abort() { this.aborted = true; this.readyState = 0; }
  send() {
    const api = window.slowApi;
    api.log.push(this.method + ' ' + this.path);
    const post = this.method === 'POST';
    setTimeout(() => {
      let body;
      if (post) {
        api.revision++;
        body = {receipt: {
          operationId: this.headers['idempotency-key'], action: 'reconcile',
          transactionId: 'reconcile', status: 'confirmed',
          revision: api.revision}};
      } else {
        body = {ownerId: 'a', assets: [], transactions: [],
          customProducts: [], corporateEventOverrides: [],
          coverage: {status: 'current', revision: api.revision,
            projectionRevision: api.revision, targetRevision: 0,
            complete: true, rejected: 0, assetCount: 0,
            transactionCount: 0}};
      }
      if (this.aborted) return;
      this.status = 200;
      this.response = new TextEncoder().encode(JSON.stringify(body)).buffer;
      for (const state of [2, 3]) {
        this.readyState = state;
        this.dispatchEvent(new Event('readystatechange'));
      }
      this.dispatchEvent(new ProgressEvent('progress'));
      this.readyState = 4;
      this.dispatchEvent(new Event('readystatechange'));
      this.dispatchEvent(new ProgressEvent('load'));
    }, post ? api.delay : 0);
  }
};
''';

void main() {
  late Dio dio;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _eval(_server);
    dio = DioClientFactory.create(
      baseUrl: 'https://api.test',
      tokenProvider: ({bool forceRefresh = false}) async => 'token',
    );
    // Encurta só o limite de conexão, para a resposta de 400 ms passar dele.
    dio.options.connectTimeout = const Duration(milliseconds: 100);
  });
  tearDown(() {
    dio.close();
    _eval('window.XMLHttpRequest = window.realXhr;');
  });

  List<String> log() => _log.toDart.map((entry) => entry.toDart).toList();

  test(
    'recálculo mais lento que o limite de conexão mostra a carteira nova',
    () async {
      final api = PortfolioApiDataSourceImpl(dio);
      final repo = PortfolioRepositoryImpl(
        PortfolioLocalDataSourceImpl(await SharedPreferences.getInstance()),
        api,
      );
      expect((await api.fetchPortfolio(ownerId: 'a')).revision, 7);

      final result = await repo.reconcilePortfolio(
        ownerId: 'a',
        isAuthenticated: true,
      );

      expect(result.dataOrNull?.revision, 8);
      expect(log(), [
        'GET /api/v1/portfolio',
        'POST /api/v1/portfolio/reconcile',
        'GET /api/v1/portfolio',
      ]);
    },
  );

  test('resposta além do limite de espera continua falhando', () async {
    await expectLater(
      dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/reconcile',
        options: Options(receiveTimeout: const Duration(milliseconds: 200)),
      ),
      throwsA(
        isA<DioException>().having(
          (e) => DioClientFactory.mapDioException(e).code,
          'código',
          'timeout',
        ),
      ),
    );
    expect(log(), hasLength(1));
  });
}
