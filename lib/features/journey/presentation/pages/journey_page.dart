import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_image.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Entrega a imagem. Falso só quando a entrega falha: desistir não é erro.
typedef JourneyShare = Future<bool> Function(String name, Uint8List png);

/// A Travessia da carteira aberta. Observa a leitura que já está em memória e
/// não faz nenhuma requisição. Cada titular tem o seu BLoC. O que as outras abas
/// mostram vem de [sources].
class JourneyPage extends StatelessWidget {
  const JourneyPage({
    super.key,
    required this.share,
    required this.onTabChanged,
    required this.onOpenAsset,
    this.tab,
    this.sources = const JourneySources(),
    this.ownSteps = const [],
    this.closings = const [],
    this.create = ScreenFactory.journeyBloc,
    this.now = DateTime.now,
  });

  final JourneyShare share;

  /// A aba do endereço. Nula, vale a inicial.
  final JourneyTab? tab;
  final ValueChanged<JourneyTab> onTabChanged;

  /// Abre o Raio-X do ativo.
  final ValueChanged<String> onOpenAsset;
  final JourneySources sources;

  /// Os degraus da renda gravados na conta, que também viram marcos.
  final List<IncomeStep> ownSteps;

  /// Os meses fechados na conta, de onde saem os marcos de hábito.
  final List<MonthClosing> closings;
  final JourneyBloc Function() create;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    return BlocProvider<JourneyBloc>(
      key: ValueKey(session),
      create: (context) =>
          create()..add(_reading(context.read<PortfolioFeed>().state)),
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            journeyFields(before) != journeyFields(after),
        listener: (context, view) {
          if ((view.ownerId, view.isAuthenticated) == session) {
            context.read<JourneyBloc>().add(_reading(view));
          }
        },
        child: _JourneyBody(this),
      ),
    );
  }

  JourneyPortfolioChanged _reading(PortfolioView view) =>
      journeyReading(view, now: now(), ownSteps: ownSteps, closings: closings);
}

class _JourneyBody extends StatefulWidget {
  const _JourneyBody(this.page);
  final JourneyPage page;

  @override
  State<_JourneyBody> createState() => _JourneyBodyState();
}

class _JourneyBodyState extends State<_JourneyBody> {
  var _sharing = false;

  @override
  void didUpdateWidget(_JourneyBody old) {
    super.didUpdateWidget(old);
    final page = widget.page;
    if (page.ownSteps != old.page.ownSteps ||
        page.closings != old.page.closings) {
      context.read<JourneyBloc>().add(
        page._reading(context.read<PortfolioFeed>().state),
      );
    }
  }

  Future<void> _share(JourneyYearView year) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    var sent = false;
    try {
      final png = await journeyShareImage(context, year);
      // Quem saiu da página, ou trocou de conta, desistiu.
      if (!mounted) return;
      sent = await widget.page.share('travessia-${year.year}.png', png);
    } on Exception {
      sent = false;
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
    if (sent || !mounted) return;
    messenger.showSnackBar(
      cntSnackBar(
        'Não foi possível compartilhar a retrospectiva. Tente de novo.',
        type: CntNoticeType.error,
      ),
    );
  }

  void _retry() => context.read<PortfolioRefresh>().retry(
    context.read<PortfolioFeed>().state,
  );

  /// As abas já valem, e o esqueleto tem a forma da aba pedida.
  Widget _loading() {
    final page = widget.page;
    final tab = page.sources.resolve(page.tab, first: firstJourneyTab(context));
    return _Waiting(
      JourneySkeleton(tab: tab),
      tabs: JourneyTabBar(
        sources: page.sources,
        selected: tab,
        onChanged: page.onTabChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<JourneyBloc, JourneyState>(
    builder: (context, state) => switch (state) {
      JourneyReady(:final view, :final year, :final stale) => JourneyContent(
        view: view,
        year: year,
        notice: PortfolioReadNotice(failed: stale),
        onYearChanged: (year) =>
            context.read<JourneyBloc>().add(JourneyYearChanged(year)),
        onShare: _share,
        sharing: _sharing,
        tab: widget.page.tab,
        onTabChanged: widget.page.onTabChanged,
        onOpenAsset: widget.page.onOpenAsset,
        sources: widget.page.sources,
      ),
      JourneyLoading() => _loading(),
      JourneyFailure() => const _Waiting(
        PortfolioReadFailure(),
        // A falha já diz que está sem conexão.
        notice: null,
      ),
      JourneyEmpty() => _Waiting(
        CntEmptyPortfolioState.start(
          title: CntVoice.of(context).emptyPortfolio,
        ),
      ),
      JourneyPartial(:final retrying) => _Waiting(
        CntNotice(
          type: CntNoticeType.warning,
          title: 'Histórico parcial',
          message:
              'A carteira não trouxe a história inteira. Os marcos aparecem '
              'quando ela estiver completa.',
          action: CntButton.ghost(
            label: 'Tentar de novo',
            icon: CntIcons.refresh,
            size: CntControlSize.sm,
            loading: retrying,
            onPressed: _retry,
          ),
        ),
      ),
    },
  );
}

/// O nome da página, que o cabeçalho do app não traz, e o estado abaixo.
class _Waiting extends StatelessWidget {
  const _Waiting(
    this.child, {
    this.tabs,
    this.notice = const CntOfflineNotice(),
  });
  final Widget child;
  final Widget? tabs, notice;

  @override
  Widget build(BuildContext context) => CntJourneyScope(
    ground: true,
    child: CntPageScaffold(
      tabs: tabs,
      notice: notice,
      body: [const JourneyHeader(), child],
    ),
  );
}
