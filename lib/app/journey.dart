import 'dart:async';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/app/journey_asset.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_scope.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_live_sources.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_host.dart';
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

  /// Um dono para os preços e um para os degraus, acima de todas as abas: o alto
  /// da página e as abas leem a mesma avaliação.
  @override
  Widget build(BuildContext context) => JourneyIncomeScope(
    now: now,
    child: Builder(
      builder: (context) {
        final ownSteps = context.select(
          (JourneyIncomeCubit cubit) => cubit.state.ownSteps,
        );
        return JourneyTopsHost(
          now: now,
          ownSteps: ownSteps,
          child: JourneyPage(
            share: share,
            tab: tab,
            onTabChanged: (tab) => context.go(tab.path),
            onOpenAsset: (ticker) => openJourneyAsset(context, ticker),
            sources: _sources,
            ownSteps: ownSteps,
            now: now,
          ),
        );
      },
    ),
  );

  /// Ponto único de ligação das abas. Hábitos e a nota com os próximos passos
  /// ainda não têm fonte, e por isso não aparecem.
  static const _sources = JourneySources(
    line: journeyLineSource,
    tops: journeyTopsSource,
    income: journeyIncomeSource,
    history: journeyHistory,
    onReevaluate: journeyReevaluate,
    notices: {
      JourneyTab.line: journeyPricesNotice,
      JourneyTab.tops: journeyPricesNotice,
      JourneyTab.income: journeyIncomeNotice,
    },
    onEditSteps: editJourneySteps,
  );

  /// Fechar a folha do sistema não é erro.
  Future<bool> share(String name, Uint8List png) async {
    final sent = await files().share(TransferDocument(name, 'image/png', png));
    return sent.dataOrNull != null;
  }
}
