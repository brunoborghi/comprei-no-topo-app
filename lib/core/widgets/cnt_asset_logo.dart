import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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

  static int _generation = 0;

  static void clearCache() {
    _generation++;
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
    final generation = _generation;
    if (tokenProviderOverride == null &&
        Uri.tryParse(baseUrl)?.origin !=
            Uri.parse(EnvConfig.apiBaseUrl).origin) {
      return null;
    }
    final session = tokenProviderOverride == null
        ? CntApiAuthClient.activeSession
        : null;
    final sessionGeneration = session?.generation;
    bool current() =>
        generation == _generation && session?.generation == sessionGeneration;
    final existing = _cache[key];
    if (existing != null) return existing;
    if (_failedTickers.contains(key)) return null;

    final pending = _inFlight[key];
    if (pending != null) return pending;

    final future = () async {
      try {
        final token = await _resolveBearerToken(forceRefresh: false);
        if (!current() || token == null || token.isEmpty) {
          // Wait for authenticated session without permanently poisoning cache.
          return null;
        }

        final cleanBase = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl;
        final url = '$cleanBase/api/market/logo/${Uri.encodeComponent(key)}';
        var res = await _dio.get<List<int>>(
          url,
          cancelToken: session?.cancel,
          options: Options(
            followRedirects: false,
            headers: {'Authorization': 'Bearer $token'},
          ),
        );

        if (!current()) return null;
        if (res.statusCode == 401) {
          final refreshed = await _resolveBearerToken(forceRefresh: true);
          if (current() &&
              refreshed != null &&
              refreshed.isNotEmpty &&
              refreshed != token) {
            res = await _dio.get<List<int>>(
              url,
              cancelToken: session?.cancel,
              options: Options(
                followRedirects: false,
                headers: {'Authorization': 'Bearer $refreshed'},
              ),
            );
          }
        }

        if (!current()) return null;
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
        if (current()) _failedTickers.add(key);
        return null;
      } finally {
        if (_generation == generation) _inFlight.remove(key);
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
      _loadIfEligible();
    }
  }

  void _loadIfEligible() {
    // A brand abbreviation can coincide with an unrelated exchange symbol.
    if (CntAssetLogo.offlineMonogramOnly || widget.ticker.trim().isEmpty) {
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

    final generation = CntAssetLogo._generation;
    CntAssetLogo._fetchLogo(key, _baseUrl).then((result) {
      if (generation != CntAssetLogo._generation) return;
      if (!mounted || result == null || _lookupKey != key) return;
      setState(() => _payload = result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    const radius = CntRadius.panels;
    final key = _lookupKey;
    Widget buildMonogram() {
      final brand = widget.brandCode.trim().toUpperCase();
      final code = brand.isEmpty
          ? key.replaceAll(RegExp(r'[^A-Z0-9]'), '')
          : brand;
      final label = code.characters.take(4).toString();
      final tint = (widget.accentColor ?? c.primary).withValues(alpha: 1);
      final surface = Color.alphaBlend(tint.withValues(alpha: .11), c.card);
      final fg = tint.computeLuminance() + .05;
      final bg = surface.computeLuminance() + .05;
      final contrast = fg > bg ? fg / bg : bg / fg;
      // The ticker is already written beside the mark. Don't announce a
      // truncated (and potentially ambiguous) version of it as a second name.
      return ExcludeSemantics(
        child: Container(
          key: const ValueKey('monogram'),
          width: widget.size,
          height: widget.size,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: radius,
            border: Border.all(
              color: c.highContrast
                  ? c.borderStrong
                  : tint.withValues(alpha: .26),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: label.isEmpty
                ? Icon(
                    LucideIcons.layers,
                    size: widget.size * .5,
                    color: c.textSecondary,
                  )
                : Text(
                    label,
                    maxLines: 1,
                    style: context.cntText.labelSemiBold.copyWith(
                      fontSize: widget.size * .36,
                      fontWeight: FontWeight.w700,
                      color: c.highContrast || contrast < 4.5
                          ? c.textPrimary
                          : tint,
                    ),
                  ),
          ),
        ),
      );
    }

    final payload = _payload;
    if (payload == null) return buildMonogram();

    Widget onDecodeError(
      BuildContext context,
      Object error,
      StackTrace? stack,
    ) {
      if (identical(CntAssetLogo._cache[key], payload)) {
        CntAssetLogo._cache.remove(key);
        CntAssetLogo._failedTickers.add(key);
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(_payload, payload)) {
          setState(() => _payload = null);
        }
      });
      return buildMonogram();
    }

    final Widget imageWidget = payload.isSvg
        ? SvgPicture.memory(
            payload.bytes,
            fit: BoxFit.contain,
            placeholderBuilder: (_) => buildMonogram(),
            errorBuilder: onDecodeError,
            excludeFromSemantics: true,
          )
        : Image.memory(
            payload.bytes,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            frameBuilder: (_, image, frame, _) =>
                frame == null ? buildMonogram() : image,
            errorBuilder: onDecodeError,
            excludeFromSemantics: true,
          );

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        key: ValueKey('logo_$key'),
        width: widget.size,
        height: widget.size,
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: c.highContrast ? c.borderStrong : c.borderSubtle,
          ),
        ),
        decoration: BoxDecoration(color: Colors.white, borderRadius: radius),
        child: imageWidget,
      ),
    );
  }
}
