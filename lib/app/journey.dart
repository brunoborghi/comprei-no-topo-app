import 'dart:async';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/app/journey_asset.dart';
import 'package:comprei_no_topo_app/app/journey_narration.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_closing_flow.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_scope.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_scope.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_live_sources.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_source.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_host.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Liga a Travessia ao contrato de arquivos, que entrega a imagem, ao endereço
/// das abas, ao Raio-X e às fontes de cada aba.
class AppJourneyPage extends StatelessWidget {
  const AppJourneyPage({
    super.key,
    this.tab,
    this.files = _files,
    this.now = DateTime.now,
  });

  /// Nula sem aba no endereço.
  final JourneyTab? tab;

  final TransferFiles Function() files;
  final DateTime Function() now;

  static TransferFiles _files() => getIt<TransferFiles>();

  /// Um dono para os preços, um para os degraus e um para os fechamentos, acima de todas as abas: o alto
  /// da página e as abas leem a mesma avaliação.
  @override
  Widget build(BuildContext context) => JourneyIncomeScope(
    now: now,
    child: JourneyHabitsScope(
      now: now,
      child: Builder(
        builder: (context) {
          final ownSteps = context.select(
            (JourneyIncomeCubit cubit) => cubit.state.ownSteps,
          );
          final closings = context.select(
            (JourneyHabitsCubit cubit) => cubit.state.closings,
          );
          return JourneyTopsHost(
            now: now,
            ownSteps: ownSteps,
            closings: closings,
            child: JourneyNarrationLink(
              child: JourneyPage(
                share: share,
                tab: tab,
                onTabChanged: (tab) => context.go(tab.path),
                onOpenAsset: (ticker) => openJourneyAsset(context, ticker),
                sources: _sources,
                ownSteps: ownSteps,
                closings: closings,
                now: now,
              ),
            ),
          );
        },
      ),
    ),
  );

  /// Ponto único de ligação das abas e do alto da página. Sem nota nesta
  /// sessão, os próximos passos ocupam a esquerda e nada diz "Gerado por IA".
  static const _sources = JourneySources(
    line: journeyLineSource,
    tops: journeyTopsSource,
    income: journeyIncomeSource,
    habits: journeyHabitsSource,
    history: journeyHistory,
    note: _note,
    steps: _steps,
    onReevaluate: journeyReevaluate,
    notices: {
      JourneyTab.line: journeyPricesNotice,
      JourneyTab.tops: journeyPricesNotice,
      JourneyTab.income: journeyIncomeNotice,
      JourneyTab.habits: journeyHabitsNotice,
    },
    onEditSteps: editJourneySteps,
    onCloseMonth: _closeMonth,
    onStreakEndShown: _endShown,
  );

  /// A do último boletim. A página não pede um.
  static JourneyNote? _note(BuildContext context) =>
      context.watch<JourneyNarration?>()?.state;

  static List<JourneyStepLink> _steps(BuildContext context) => journeySteps(
    context,
    onClose: (closing) => _closeMonth(context, closing),
    onIncome: () => context.go(JourneyTab.income.path),
    onContribute: () => _contribute(context),
    onOpenAsset: (ticker) => openJourneyAsset(context, ticker),
  );

  static Future<void> _contribute(BuildContext context) =>
      QuickComposerSheet.show(context, initialTxType: TransactionType.aporte);

  static void _endShown(BuildContext context) =>
      context.read<JourneyHabitsCubit>().endShown();

  /// O roteiro devolve o atalho seguido. O mês continua aberto.
  static Future<void> _closeMonth(
    BuildContext context,
    JourneyClosingView closing,
  ) async {
    final exit = await closeJourneyMonth(
      context,
      closing,
      taxReport: ScreenFactory.queryTaxReport,
    );
    if (!context.mounted) return;
    switch (exit) {
      case JourneyClosingExit.income:
        context.go(AppDestination.proventos.path);
      case JourneyClosingExit.contribution:
        await _contribute(context);
      case JourneyClosingExit.tax:
        context.go(AppDestination.ir.path);
      case JourneyClosingExit.closed || JourneyClosingExit.conflict || null:
        break;
    }
  }

  /// Fechar a folha do sistema não é erro.
  Future<bool> share(String name, Uint8List png) async {
    final sent = await files().share(TransferDocument(name, 'image/png', png));
    return sent.dataOrNull != null;
  }
}
