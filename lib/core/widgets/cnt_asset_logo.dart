import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class _CachedLogoPayload {
  const _CachedLogoPayload({required this.bytes, required this.isSvg});

  final Uint8List bytes;
  final bool isSvg;
}

/// Real Company / Asset Logo fetched via the cached Cloud Run proxy
/// (`/api/market/logo/:ticker`), supporting both SVG (B3 via brapi) and
/// PNG/WebP (US/Crypto) with:
/// - In-memory positive & negative session caches (zero duplicate calls)
/// - Automatic skip for non-exchange prefixes (`TD-`, `LFT`, `CDB`, `VGBL`, etc.)
/// - Clean white high-contrast medallion once loaded
/// - Immediate styled monogram fallback with zero broken-image flash
class CntAssetLogo extends StatefulWidget {
  const CntAssetLogo({
    super.key,
    required this.ticker,
    this.brandCode = '',
    this.accentColor,
    this.size = 34,
    this.apiBaseUrl,
  });

  final String ticker;
  final String brandCode;
  final Color? accentColor;
  final double size;
  final String? apiBaseUrl;

  static final Map<String, _CachedLogoPayload> _cache = {};
  static final Set<String> _failedTickers = <String>{};
  static final Map<String, Future<_CachedLogoPayload?>> _inFlight = {};

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 6),
      responseType: ResponseType.bytes,
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  static const List<String> _nonLogoPrefixes = [
    'TD-',
    'TD ',
    'LFT',
    'NTN',
    'LTN',
    'CDB',
    'LCI',
    'LCA',
    'RDB',
    'VGBL',
    'PGBL',
    'PREV',
    'CRI-',
    'CRA-',
    'DEB-',
    'LF-',
    'LC-',
  ];

  /// Optional bearer token provider override (for testing).
  @visibleForTesting
  static Future<String?> Function({bool forceRefresh})? tokenProviderOverride;

  /// When true, skips the logo proxy and renders the monogram immediately.
  static bool offlineMonogramOnly = false;

  /// Clears caches (for unit tests).
  @visibleForTesting
  static void clearCache() {
    _cache.clear();
    _failedTickers.clear();
    _inFlight.clear();
  }

  static String normalizeTicker(String ticker, String brandCode) {
    final raw = (ticker.isNotEmpty ? ticker : brandCode).trim().toUpperCase();
    return raw.replaceAll('.SA', '');
  }

  static bool isEligibleTicker(String key) {
    if (key.length < 2 || key.length > 14) return false;
    if (key.contains(' ')) return false;
    return !_nonLogoPrefixes.any(key.startsWith);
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

  static Future<String?> _resolveBearerToken({
    bool forceRefresh = false,
  }) async {
    final override = tokenProviderOverride;
    if (override != null) {
      return override(forceRefresh: forceRefresh);
    }
    return CntApiAuthClient.tryGetCurrentBearerToken(
      forceRefresh: forceRefresh,
    );
  }

  static Future<_CachedLogoPayload?> _fetchLogo(
    String key,
    String baseUrl,
  ) async {
    final existing = _cache[key];
    if (existing != null) return existing;
    if (_failedTickers.contains(key)) return null;

    final pending = _inFlight[key];
    if (pending != null) return pending;

    final future = () async {
      try {
        final token = await _resolveBearerToken(forceRefresh: false);
        if (token == null || token.isEmpty) {
          // Wait for authenticated session without permanently poisoning cache.
          return null;
        }

        final cleanBase = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl;
        final url = '$cleanBase/api/market/logo/${Uri.encodeComponent(key)}';
        var res = await _dio.get<List<int>>(
          url,
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );

        if (res.statusCode == 401) {
          final refreshed = await _resolveBearerToken(forceRefresh: true);
          if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
            res = await _dio.get<List<int>>(
              url,
              options: Options(headers: {'Authorization': 'Bearer $refreshed'}),
            );
          }
        }

        final status = res.statusCode ?? 0;
        final data = res.data;
        if (status == 401 || status == 403) {
          return null;
        }
        if (status != 200 || data == null || data.isEmpty) {
          _failedTickers.add(key);
          return null;
        }
        final bytes = Uint8List.fromList(data);
        final contentType = res.headers.value(Headers.contentTypeHeader) ?? '';
        final isSvg = _looksLikeSvg(bytes, contentType);
        final payload = _CachedLogoPayload(bytes: bytes, isSvg: isSvg);
        _cache[key] = payload;
        return payload;
      } catch (_) {
        _failedTickers.add(key);
        return null;
      } finally {
        _inFlight.remove(key);
      }
    }();

    _inFlight[key] = future;
    return future;
  }

  @override
  State<CntAssetLogo> createState() => _CntAssetLogoState();
}

class _CntAssetLogoState extends State<CntAssetLogo> {
  _CachedLogoPayload? _payload;
  bool _renderFailed = false;

  String get _lookupKey =>
      CntAssetLogo.normalizeTicker(widget.ticker, widget.brandCode);

  String get _baseUrl => widget.apiBaseUrl ?? EnvConfig.apiBaseUrl;

  @override
  void initState() {
    super.initState();
    _loadIfEligible();
  }

  @override
  void didUpdateWidget(covariant CntAssetLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticker != widget.ticker ||
        oldWidget.brandCode != widget.brandCode ||
        oldWidget.apiBaseUrl != widget.apiBaseUrl) {
      _renderFailed = false;
      _loadIfEligible();
    }
  }

  void _loadIfEligible() {
    if (CntAssetLogo.offlineMonogramOnly) {
      _payload = null;
      return;
    }
    final key = _lookupKey;
    final cached = CntAssetLogo._cache[key];
    if (cached != null) {
      _payload = cached;
      return;
    }
    _payload = null;
    if (_baseUrl.isEmpty ||
        !CntAssetLogo.isEligibleTicker(key) ||
        CntAssetLogo._failedTickers.contains(key)) {
      return;
    }

    CntAssetLogo._fetchLogo(key, _baseUrl).then((result) {
      if (!mounted || result == null || _lookupKey != key) return;
      setState(() => _payload = result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final radius = BorderRadius.circular(10);
    final code =
        (widget.brandCode.isNotEmpty
                ? widget.brandCode
                : widget.ticker.replaceAll(RegExp(r'[^A-Za-z0-9]'), ''))
            .toUpperCase();
    final label = code.length > 4 ? code.substring(0, 4) : code;
    final tint = widget.accentColor ?? c.primary;

    Widget buildMonogram() => Container(
      key: const ValueKey('monogram'),
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: radius,
        border: Border.all(color: tint.withValues(alpha: 0.28), width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: CntTheme.monoNum(
          fontSize: widget.size <= 32 ? 10 : 11,
          fontWeight: FontWeight.w700,
          color: tint,
        ),
      ),
    );

    final payload = _payload;
    if (payload == null || _renderFailed) {
      return buildMonogram();
    }

    final Widget imageWidget = payload.isSvg
        ? SvgPicture.memory(
            payload.bytes,
            fit: BoxFit.contain,
            placeholderBuilder: (_) => const SizedBox.shrink(),
          )
        : Image.memory(
            payload.bytes,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) {
              CntAssetLogo._failedTickers.add(_lookupKey);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_renderFailed) {
                  setState(() => _renderFailed = true);
                }
              });
              return const SizedBox.shrink();
            },
          );

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        key: ValueKey('logo_$_lookupKey'),
        width: widget.size,
        height: widget.size,
        padding: EdgeInsets.all(widget.size * 0.16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(color: c.borderSubtle, width: 1),
        ),
        child: imageWidget,
      ),
    );
  }
}
