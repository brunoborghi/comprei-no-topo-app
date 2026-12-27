import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Without an authorized scope (e.g. Widgetbook), only monograms are shown.
class AssetLogoScope extends InheritedWidget {
  const AssetLogoScope({
    super.key,
    required this.logos,
    required this.sessionKey,
    required super.child,
  });

  final AssetLogos? logos;
  final String? sessionKey;

  @override
  bool updateShouldNotify(AssetLogoScope oldWidget) =>
      logos != oldWidget.logos || sessionKey != oldWidget.sessionKey;
}

class CntAssetLogo extends StatefulWidget {
  const CntAssetLogo({
    super.key,
    required this.ticker,
    this.brandCode = '',
    this.accentColor,
    this.size = 34,
  });

  final String ticker;
  final String brandCode;
  final Color? accentColor;
  final double size;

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

  static String normalizeTicker(String ticker, String brandCode) {
    final raw = (ticker.isNotEmpty ? ticker : brandCode).trim().toUpperCase();
    return raw.replaceAll('.SA', '');
  }

  static bool isEligibleTicker(String key) {
    if (key.length < 2 || key.length > 14) return false;
    if (key.contains(' ')) return false;
    return !_nonLogoPrefixes.any(key.startsWith);
  }

  @override
  State<CntAssetLogo> createState() => _CntAssetLogoState();
}

class _CntAssetLogoState extends State<CntAssetLogo> {
  AssetLogos? _logos;
  AssetLogoImage? _payload;
  int _request = 0;
  String? _sessionKey;

  String get _lookupKey =>
      CntAssetLogo.normalizeTicker(widget.ticker, widget.brandCode);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.dependOnInheritedWidgetOfExactType<AssetLogoScope>();
    if (_logos != scope?.logos || _sessionKey != scope?.sessionKey) {
      _logos = scope?.logos;
      _sessionKey = scope?.sessionKey;
      _loadIfEligible();
    }
  }

  @override
  void didUpdateWidget(covariant CntAssetLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticker != widget.ticker ||
        oldWidget.brandCode != widget.brandCode) {
      _loadIfEligible();
    }
  }

  void _loadIfEligible() {
    final request = ++_request;
    _payload = null;
    final logos = _logos;
    final key = _lookupKey;
    // Brand initials may coincide with an unrelated exchange symbol.
    if (logos == null ||
        widget.ticker.trim().isEmpty ||
        !CntAssetLogo.isEligibleTicker(key)) {
      return;
    }
    _payload = logos.cached(key);
    if (_payload != null) return;
    logos.load(key).then((result) {
      if (!mounted ||
          request != _request ||
          result == null ||
          !identical(logos.cached(key), result)) {
        return;
      }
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
      _logos?.reject(key, payload);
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
