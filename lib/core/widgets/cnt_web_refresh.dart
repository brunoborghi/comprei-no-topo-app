import 'dart:ui' show PointerDeviceKind;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/reload_page.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Pull the page at its leading edge. Inner lists, tab strips and chart gestures
/// keep ownership of their own scroll notifications.
class CntWebRefresh extends StatelessWidget {
  const CntWebRefresh({
    super.key,
    this.onRefresh,
    required this.child,
    this.web = kIsWeb,
  });

  final RefreshCallback? onRefresh;
  final Widget child;
  final bool web;

  static bool enabled(BuildContext context, {bool web = kIsWeb}) =>
      web && MediaQuery.sizeOf(context).width < AppLayoutTokens.desktopMinWidth;

  @override
  Widget build(BuildContext context) {
    if (!web) return child;
    final responsive = enabled(context, web: web);
    final behavior = ScrollConfiguration.of(context);
    final colors = context.cnt;

    // Keep the same tree when the browser crosses a breakpoint. Replacing
    // the page here would discard text fields, filters and scroll positions.
    return ScrollConfiguration(
      behavior: responsive
          ? behavior.copyWith(
              dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              overscroll: false,
            )
          : behavior,
      child: RefreshIndicator(
        color: colors.primary,
        backgroundColor: colors.card,
        elevation: 0,
        strokeWidth: 2.5,
        semanticsLabel: 'Recarregar página',
        notificationPredicate: (notice) =>
            responsive &&
            notice.depth == 0 &&
            notice.metrics.axisDirection == AxisDirection.down,
        onRefresh: () async {
          if (context.mounted &&
              TickerMode.valuesOf(context).enabled &&
              ModalRoute.isCurrentOf(context) != false) {
            final refresh = onRefresh;
            if (refresh != null) {
              await refresh();
            } else {
              reloadPage(masked: context.read<PrivacyCubit?>()?.state ?? false);
            }
          }
        },
        child: SizedBox.expand(child: child),
      ),
    );
  }
}
