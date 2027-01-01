import 'dart:async';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/question_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A fonte da aba Perguntas.
const InsightSource<QuestionsView> questionsSource = _source;

InsightTabState<QuestionsView> _source(BuildContext context) {
  final state = context.select((QuestionCubit cubit) => cubit.state);
  bool retrying() => context.select((PortfolioFeed feed) => feed.state.pending);
  void retry() => context.read<PortfolioRefresh>().retry(
    context.read<PortfolioFeed>().state,
  );
  return switch (state) {
    QuestionLoading() => const InsightTabLoading(),
    QuestionPartial() => InsightTabPartial(
      onRetry: retry,
      retrying: retrying(),
    ),
    QuestionFailure() => InsightTabFailure(
      onRetry: retry,
      retrying: retrying(),
    ),
    QuestionReady(nothingToAsk: true) => const InsightTabEmpty(),
    QuestionReady() => InsightTabReady(
      state.view(aiEnabled: context.settings.aiEnabled),
      onRetry: state.stale ? retry : null,
    ),
  };
}

/// O dono do que a aba lê, acima da página.
Widget questionsHost(Widget child) => _QuestionsHost(child: child);

/// A pessoa pediu a explicação de [question].
void explainAnswer(BuildContext context, QuestionId question) {
  final ask = ScreenFactory.explainAnswer();
  if (ask == null) return;
  final portfolio = context.read<PortfolioFeed>();
  final refresh = context.read<PortfolioRefresh>();
  unawaited(
    context.read<QuestionCubit>().explain(
      question,
      ask: ask,
      reload: () => refresh.retry(portfolio.state),
    ),
  );
}

/// Cada sessão tem o seu cubit. Ele só nasce quando a aba Perguntas lê o estado
/// pela primeira vez: as outras abas não pagam pelas contas nem pelas leituras.
class _QuestionsHost extends StatelessWidget {
  const _QuestionsHost({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed?, (String, bool)?>(
      (feed) => feed == null
          ? null
          : (feed.state.ownerId, feed.state.isAuthenticated),
    );
    return BlocProvider<QuestionCubit>(
      key: ValueKey(session),
      create: (context) => ScreenFactory.questionCubit()
        ..start(
          context.read<PortfolioFeed>(),
          loadBenchmarks: ScreenFactory.loadBenchmarkHistory(),
          loadExposure: ScreenFactory.loadPortfolioExposure(),
          loadBudget: context.settingsNow.aiEnabled
              ? ScreenFactory.loadAiBudget()
              : null,
        ),
      child: child,
    );
  }
}
