import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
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

/// Logotipo do ativo. Sem imagem, até quatro letras na cor da classe.
class CntAssetLogo extends StatefulWidget {
  const CntAssetLogo({
    super.key,
    required this.ticker,
    this.brandCode = '',
    this.accentColor,
    this.size = CntSize.logoMd,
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

  /// Chegou da rede com a tela já montada, e por isso entra esmaecendo.
  bool _arrived = false;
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
    _arrived = false;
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
      setState(() {
        _payload = result;
        _arrived = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    const radius = CntRadius.controls;
    final key = _lookupKey;
    Widget buildMonogram() {
      final brand = widget.brandCode.trim().toUpperCase();
      final code = brand.isEmpty
          ? key.replaceAll(RegExp(r'[^A-Z0-9]'), '')
          : brand;
      final label = code.characters.take(4).toString();
      final tint = widget.accentColor ?? c.primary;
      final surface = Color.alphaBlend(
        fadedInk(tint, CntOpacity.monogramFill),
        c.elevated,
      );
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
          padding: const EdgeInsets.all(CntSpace.x0_5),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: radius,
            border: Border.all(
              color: c.highContrast ? c.borderStrong : c.borderFaint,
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
                    style: context.cntText.caption.copyWith(
                      fontWeight: FontWeight.w600,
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

    final logo = ClipRRect(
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
        // Branco nos dois temas: muitos logotipos são escuros e transparentes.
        decoration: BoxDecoration(color: Colors.white, borderRadius: radius),
        child: imageWidget,
      ),
    );
    if (!_arrived) return logo;
    return TweenAnimationBuilder<double>(
      key: ObjectKey(payload),
      tween: Tween(begin: 0, end: 1),
      duration: CntMotion.of(context).fast,
      curve: CntMotion.enter,
      builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
      child: logo,
    );
  }
}

enum CntAssetCellSize {
  /// Logotipo de 24 e uma linha.
  sm(CntSize.logoSm),

  /// Logotipo de 32 e duas linhas.
  md(CntSize.logoMd),

  /// Logotipo de 44, no cabeçalho do ativo.
  lg(CntSize.logoLg);

  const CntAssetCellSize(this.logo);
  final double logo;
}

/// Logotipo, código e nome do ativo. Nome cortado aparece inteiro no tooltip.
///
/// Usa `LayoutBuilder`: não cabe dentro de `IntrinsicWidth`.
class CntAssetCell extends StatelessWidget {
  const CntAssetCell({
    super.key,
    required this.ticker,
    this.name,
    this.brandCode = '',
    this.accentColor,
    this.size = CntAssetCellSize.md,
  });

  final String ticker;
  final String? name;
  final String brandCode;

  /// Cor da classe do ativo.
  final Color? accentColor;
  final CntAssetCellSize size;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final code = Text(
      ticker,
      style: t.bodyStrong,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final about = name == null || name!.isEmpty
        ? null
        : _CutText(
            name!,
            style: t.caption.copyWith(color: context.cnt.textSecondary),
          );
    return MergeSemantics(
      child: Row(
        spacing: size == CntAssetCellSize.sm ? CntSpace.x2 : CntSpace.x3,
        children: [
          CntAssetLogo(
            ticker: ticker,
            brandCode: brandCode,
            accentColor: accentColor,
            size: size.logo,
          ),
          Expanded(
            child: size == CntAssetCellSize.sm
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: CntSpace.x2,
                    children: [
                      Flexible(child: code),
                      if (about != null) Expanded(child: about),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [code, ?about],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Uma linha com corte, e tooltip só quando cortou.
class _CutText extends StatelessWidget {
  const _CutText(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final line = Text(
      text,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: box.maxWidth);
        final cut = painter.didExceedMaxLines;
        painter.dispose();
        // O texto já é lido inteiro.
        return cut
            ? CntTooltip(message: text, excludeFromSemantics: true, child: line)
            : line;
      },
    );
  }
}
