/// Nomes e valores dos tokens, para as páginas de Fundamentos do catálogo e
/// para `tool/design/publish_tokens.dart`. Tudo é lido das classes de tema.
library;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

// As listas abaixo repetem os nomes das classes porque o Flutter não tem
// reflexão. O teste de publicação confere que nenhum nome ficou de fora.

Map<String, Color> semanticColors(CntColors c) => {
  'canvas': c.canvas,
  'surface': c.surface,
  'card': c.card,
  'elevated': c.elevated,
  'overlay': c.overlay,
  'fieldWell': c.fieldWell,
  'scrim': c.scrim,
  'chrome': c.chrome,
  'chromeText': c.chromeText,
  'chromeMuted': c.chromeMuted,
  'chromeFaint': c.chromeFaint,
  'chromeElevated': c.chromeElevated,
  'chromeBorder': c.chromeBorder,
  'chromeActiveBg': c.chromeActiveBg,
  'chromeActiveBar': c.chromeActiveBar,
  'textPrimary': c.textPrimary,
  'textSecondary': c.textSecondary,
  'textTertiary': c.textTertiary,
  'textDisabled': c.textDisabled,
  'textOnPrimary': c.textOnPrimary,
  'onPrimary': c.onPrimary,
  'borderFaint': c.borderFaint,
  'borderSubtle': c.borderSubtle,
  'borderStrong': c.borderStrong,
  'borderControl': c.borderControl,
  'hover': c.hover,
  'pressed': c.pressed,
  'primary': c.primary,
  'primaryHover': c.primaryHover,
  'primaryButtonBg': c.primaryButtonBg,
  'primaryButtonHover': c.primaryButtonHover,
  'primaryButtonPressed': c.primaryButtonPressed,
  'primarySoft': c.primarySoft,
  'primarySoftHover': c.primarySoftHover,
  'primaryBorder': c.primaryBorder,
  'pin': c.pin,
  'pinHalo': c.pinHalo,
  'topLevel': c.topLevel,
  'positive': c.positive,
  'positiveSoft': c.positiveSoft,
  'negative': c.negative,
  'negativeSoft': c.negativeSoft,
  'dangerButtonBg': c.dangerButtonBg,
  'dangerButtonHover': c.dangerButtonHover,
  'dangerButtonPressed': c.dangerButtonPressed,
  'warning': c.warning,
  'warningSoft': c.warningSoft,
  'info': c.info,
  'infoSoft': c.infoSoft,
  'focus': c.focus,
  'focusOnChrome': c.focusOnChrome,
  'selection': c.selection,
};

/// As cores do fundo da entrada, iguais nos dois temas. O céu fica em
/// `CntAurora.sky`.
const auroraColors = {
  'sunDisc': CntAurora.sunDisc,
  'sunGlow': CntAurora.sunGlow,
  'sunRim': CntAurora.sunRim,
  'euphoriaGlow': CntAurora.euphoriaGlow,
};

Map<String, TextStyle> textRoles(CntTextStyles t) => {
  'posterXl': t.posterXl,
  'poster': t.poster,
  'posterSm': t.posterSm,
  'lead': t.lead,
  'figure': t.figure,
  'heading': t.heading,
  'hero': t.hero,
  'display': t.display,
  'pageTitle': t.pageTitle,
  'sectionTitle': t.sectionTitle,
  'kpi': t.kpi,
  'kpiSm': t.kpiSm,
  'body': t.body,
  'bodyStrong': t.bodyStrong,
  'label': t.label,
  'labelStrong': t.labelStrong,
  'caption': t.caption,
  'overline': t.overline,
  'command': t.command,
  'axis': t.axis,
  'kbd': t.kbd,
};

const spaceTokens = {
  'x0_5': CntSpace.x0_5,
  'x1': CntSpace.x1,
  'x1_5': CntSpace.x1_5,
  'x2': CntSpace.x2,
  'x3': CntSpace.x3,
  'x4': CntSpace.x4,
  'x5': CntSpace.x5,
  'x6': CntSpace.x6,
  'x8': CntSpace.x8,
  'x10': CntSpace.x10,
  'x12': CntSpace.x12,
  'x16': CntSpace.x16,
};

const radiusTokens = {
  'tag': CntRadius.tag,
  'control': CntRadius.control,
  'panel': CntRadius.panel,
  'card': CntRadius.card,
  'overlay': CntRadius.overlay,
  'pill': CntRadius.pill,
};

const strokeTokens = {
  'hairline': CntStroke.hairline,
  'emphasis': CntStroke.emphasis,
  'focus': CntStroke.focus,
  'icon': CntStroke.icon,
  'iconActive': CntStroke.iconActive,
  'focusOffset': CntStroke.focusOffset,
};

const sizeTokens = {
  'touch': CntSize.touch,
  'controlSm': CntSize.controlSm,
  'controlMd': CntSize.controlMd,
  'controlLg': CntSize.controlLg,
  'iconXs': CntSize.iconXs,
  'iconSm': CntSize.iconSm,
  'iconMd': CntSize.iconMd,
  'iconLg': CntSize.iconLg,
  'iconXl': CntSize.iconXl,
  'logoXs': CntSize.logoXs,
  'logoSm': CntSize.logoSm,
  'logoMd': CntSize.logoMd,
  'logoLg': CntSize.logoLg,
  'avatarSm': CntSize.avatarSm,
  'avatarMd': CntSize.avatarMd,
  'dot': CntSize.dot,
  'pin': CntSize.pin,
  'pinHalo': CntSize.pinHalo,
  'endDot': CntSize.endDot,
  'progress': CntSize.progress,
  'sidebar': CntSize.sidebar,
  'sidebarRail': CntSize.sidebarRail,
  'header': CntSize.header,
  'headerMobile': CntSize.headerMobile,
  'bottomBar': CntSize.bottomBar,
  'drawerMin': CntSize.drawerMin,
  'drawerMax': CntSize.drawerMax,
  'dialog': CntSize.dialog,
  'dialogWide': CntSize.dialogWide,
  'benchRow': CntSize.benchRow,
  'benchPanel': CntSize.benchPanel,
  'readingMax': CntSize.readingMax,
};

const arrangeTokens = {
  'preview': CntArrange.preview,
  'previewPhone': CntArrange.previewPhone,
  'fade': CntArrange.fade,
  'edge': CntArrange.edge,
  'edgeSpeed': CntArrange.edgeSpeed,
  'gripWidth': CntArrange.gripWidth,
  'gripLength': CntArrange.gripLength,
};

const layerTokens = {
  'content': CntLayer.content,
  'stickyHeader': CntLayer.stickyHeader,
  'chrome': CntLayer.chrome,
  'menu': CntLayer.menu,
  'drawer': CntLayer.drawer,
  'dialog': CntLayer.dialog,
  'toast': CntLayer.toast,
  'topProgress': CntLayer.topProgress,
};

const opacityTokens = {
  'disabled': CntOpacity.disabled,
  'dimmed': CntOpacity.dimmed,
  'hatch': CntOpacity.hatch,
  'areaTop': CntOpacity.areaTop,
  'areaTopLight': CntOpacity.areaTopLight,
  'glow': CntOpacity.glow,
  'iconFill': CntOpacity.iconFill,
  'monogramFill': CntOpacity.monogramFill,
  'boneContrast': CntOpacity.boneContrast,
};

/// Cores do gráfico num tema.
Map<String, Color> chartColors(CntChartTheme t) => {
  'ink': t.ink,
  'oppositeInk': t.oppositeInk,
  'surface': t.surface,
  'grid': t.grid,
  'zeroLine': t.zeroLine,
  'cursor': t.cursor,
  'readBand': t.readBand,
};

/// Medidas do gráfico, iguais em todos os temas.
const chartTokens = {
  'axisGap': CntChartTheme.axisGap,
  'linePrimary': CntChartTheme.linePrimary,
  'lineSecondary': CntChartTheme.lineSecondary,
  'glowBlur': CntChartTheme.glowBlur,
  'barRadius': CntChartTheme.barRadius,
  'barMaxWidth': CntChartTheme.barMaxWidth,
  'barMaxWidthPaired': CntChartTheme.barMaxWidthPaired,
  'comparedFill': CntChartTheme.comparedFill,
  'barGapRatio': CntChartTheme.barGapRatio,
  'stackGap': CntChartTheme.stackGap,
  'hatchStep': CntChartTheme.hatchStep,
  'hatchStroke': CntChartTheme.hatchStroke,
  'hatchFill': CntChartTheme.hatchFill,
  'cursorDot': CntChartTheme.cursorDot,
  'cursorHalo': CntChartTheme.cursorHalo,
  'haloFill': CntChartTheme.haloFill,
  'bandFill': CntChartTheme.bandFill,
  'zoneFill': CntChartTheme.zoneFill,
  'axisBacking': CntChartTheme.axisBacking,
  'endLabelGap': CntChartTheme.endLabelGap,
  'tooltipPadding': CntChartTheme.tooltipPadding,
  'tooltipMin': CntChartTheme.tooltipMin,
  'tooltipMax': CntChartTheme.tooltipMax,
  'donutStroke': CntChartTheme.donutStroke,
  'donutGap': CntChartTheme.donutGap,
  'sparkStroke': CntChartTheme.sparkStroke,
  'scaleMargin': CntChartTheme.scaleMargin,
  'mediumWidth': CntChartTheme.mediumWidth,
  'wideWidth': CntChartTheme.wideWidth,
  'heightCompact': CntChartTheme.heightCompact,
  'heightMedium': CntChartTheme.heightMedium,
  'heightWide': CntChartTheme.heightWide,
  'maxPoints': CntChartTheme.maxPoints,
};

final durationTokens = {
  'instant': CntMotion.regular.instant,
  'fast': CntMotion.regular.fast,
  'base': CntMotion.regular.base,
  'slow': CntMotion.regular.slow,
  'deliberate': CntMotion.regular.deliberate,
  'ripple': CntMotion.regular.ripple,
  'story': CntMotion.regular.story,
  'skeleton': CntMotion.regular.skeleton,
  'debounce': CntMotion.debounce,
  'tooltipWait': CntMotion.tooltipWait,
  'hold': CntMotion.hold,
  'skeletonDelay': CntMotion.skeletonDelay,
  'skeletonHold': CntMotion.skeletonHold,
  'topProgress': CntMotion.topProgress,
  'brandMark': CntMotion.brandMark,
  'spinner': CntMotion.spinner,
  'digitStep': CntMotion.digitStep,
};

final curveTokens = {
  'standard': CntMotion.standard as Cubic,
  'enter': CntMotion.enter as Cubic,
  'exit': CntMotion.exit as Cubic,
  'expressive': CntMotion.expressive as Cubic,
};
