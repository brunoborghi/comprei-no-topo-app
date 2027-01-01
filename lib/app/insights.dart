import 'package:comprei_no_topo_app/app/insights/findings.dart';
import 'package:comprei_no_topo_app/app/insights/letter.dart';
import 'package:comprei_no_topo_app/app/insights/mirror.dart';
import 'package:comprei_no_topo_app/app/insights/questions.dart';
import 'package:comprei_no_topo_app/app/insights/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Liga a Bússola ao endereço das abas e à fonte de cada uma. Cada aba se liga no
/// arquivo dela, em `lib/app/insights/`: este não muda.
class AppCompassPage extends StatelessWidget {
  const AppCompassPage({super.key, this.tab});

  /// Nula sem aba no endereço.
  final InsightTab? tab;

  @override
  Widget build(BuildContext context) {
    Widget page = CompassPage(
      tab: tab ?? InsightTab.achados,
      onTabChanged: (tab) => context.go(tab.path),
      sources: _sources,
    );
    for (final host in const [
      findingsHost,
      letterHost,
      questionsHost,
      mirrorHost,
      whatIfHost,
    ]) {
      page = host(page);
    }
    return page;
  }

  static const _sources = InsightSources(
    findings: findingsSource,
    letter: letterSource,
    questions: questionsSource,
    mirror: mirrorSource,
    whatIf: whatIfSource,
    onFindingsShown: findingsShown,
    onRetryFunds: retryFunds,
    onWriteLetter: writeLetter,
    onExplain: explainAnswer,
  );
}
