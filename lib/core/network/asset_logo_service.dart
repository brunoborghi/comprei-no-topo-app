import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AssetLogos)
final class AssetLogoService implements AssetLogos {
  AssetLogoService(this._auth, {@ignoreParam HttpClientAdapter? adapter}) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final CntApiAuthClient _auth;
  final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 6),
      responseType: ResponseType.bytes,
      followRedirects: false,
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  final _cache = <String, AssetLogoImage>{};
  final _failed = <String>{};
  final _inFlight = <String, Future<AssetLogoImage?>>{};
  int? _generation;
  int _epoch = 0;

  @override
  void clear() {
    _epoch++;
    _cache.clear();
    _failed.clear();
    _inFlight.clear();
    _generation = _auth.session.generation;
  }

  bool _ready() {
    if (_generation != _auth.session.generation) clear();
    return _auth.hasApprovedSession;
  }

  @override
  AssetLogoImage? cached(String ticker) => _ready() ? _cache[ticker] : null;

  @override
  void reject(String ticker, AssetLogoImage image) {
    if (!identical(cached(ticker), image)) return;
    _cache.remove(ticker);
    _failed.add(ticker);
  }

  @override
  Future<AssetLogoImage?> load(String ticker) {
    if (!_ready() ||
        _failed.contains(ticker) ||
        ticker == '..' ||
        ticker.trim().isEmpty) {
      return Future.value();
    }
    final hit = _cache[ticker];
    if (hit != null) return Future.value(hit);
    final epoch = _epoch;
    return _inFlight.putIfAbsent(
      ticker,
      () => _fetch(ticker, epoch).whenComplete(() {
        // A prior session finishing late must not evict a new request.
        if (_epoch == epoch) _inFlight.remove(ticker);
      }),
    );
  }

  Future<AssetLogoImage?> _fetch(String key, int epoch) async {
    bool current() =>
        _epoch == epoch &&
        _generation == _auth.session.generation &&
        _auth.hasApprovedSession;
    final cleanBase = EnvConfig.apiBaseUrl;
    final url = '$cleanBase/api/market/logo/${Uri.encodeComponent(key)}';
    Future<Response<List<int>>> request(String token) => _dio.get<List<int>>(
      url,
      cancelToken: _auth.session.cancel,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    try {
      final token = await _auth.getBearerToken();
      if (!current() || token == null || token.isEmpty) return null;
      var response = await request(token);
      if (!current()) return null;
      if (response.statusCode == 401) {
        final refreshed = await _auth.getBearerToken(forceRefresh: true);
        if (!current() ||
            refreshed == null ||
            refreshed.isEmpty ||
            refreshed == token) {
          return null;
        }
        response = await request(refreshed);
        if (!current()) return null;
      }

      final status = response.statusCode;
      if (status == 401 || status == 403) return null;
      final data = response.data;
      if (status != 200 || data == null || data.isEmpty) {
        _failed.add(key);
        return null;
      }
      final bytes = Uint8List.fromList(data).asUnmodifiableView();
      final contentType =
          response.headers.value(Headers.contentTypeHeader) ?? '';
      return _cache[key] = AssetLogoImage(
        bytes: bytes,
        isSvg: _looksLikeSvg(bytes, contentType),
      );
    } on DioException catch (error) {
      if (current() && !CancelToken.isCancel(error)) _failed.add(key);
      return null;
    } on Exception {
      if (current()) _failed.add(key);
      return null;
    }
  }

  static bool _looksLikeSvg(Uint8List bytes, String contentType) {
    if (contentType.toLowerCase().contains('svg')) return true;
    final sampleLen = bytes.length < 160 ? bytes.length : 160;
    if (sampleLen == 0) return false;
    final head = utf8
        .decode(bytes.sublist(0, sampleLen), allowMalformed: true)
        .trimLeft()
        .toLowerCase();
    return head.startsWith('<svg') ||
        head.startsWith('<?xml') && head.contains('<svg');
  }
}
