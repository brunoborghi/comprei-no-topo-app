import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart'
    show JourneyIncomeView;
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// As abas da página, na ordem. [id] vai na URL e não muda.
enum JourneyTab {
  line('linha', 'Linha'),
  tops('topos', 'Topos'),
  income('renda', 'Renda'),
  habits('habitos', 'Hábitos'),
  retrospective('retrospectiva', 'Retrospectiva');

  const JourneyTab(this.id, this.label);
  final String id, label;

  /// Endereço para links cruzados: "/travessia?tab=renda".
  String get path => '${AppDestination.travessia.path}?tab=$id';

  /// Nulo sem aba no endereço, ou com uma desconhecida.
  static JourneyTab? parse(String? id) =>
      values.where((tab) => tab.id == id).firstOrNull;
}

/// O que uma aba tem para mostrar.
sealed class JourneyTabState<T> extends Equatable {
  const JourneyTabState();

  @override
  List<Object?> get props => const [];
}

final class JourneyTabLoading<T> extends JourneyTabState<T> {
  const JourneyTabLoading();
}

/// A história não tem o que esta aba conta.
final class JourneyTabEmpty<T> extends JourneyTabState<T> {
  const JourneyTabEmpty();
}

/// Ainda não dá para dizer se há algo, e o aviso da aba conta por quê. Dizer que
/// não há seria falso.
final class JourneyTabUnknown<T> extends JourneyTabState<T> {
  const JourneyTabUnknown();
}

/// Nada pôde ser lido. Uma falha parcial é [JourneyTabReady] com um aviso em
/// [JourneySources.notices].
final class JourneyTabFailure<T> extends JourneyTabState<T> {
  const JourneyTabFailure({required this.onRetry, this.retrying = false});
  final VoidCallback onRetry;
  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

final class JourneyTabReady<T> extends JourneyTabState<T> {
  const JourneyTabReady(this.view);

  /// Passe a mesma instância enquanto o dado não mudar.
  final T view;

  @override
  List<Object?> get props => [view];
}

/// Lê o estado de uma aba no `build` dela, com `context.select` ou
/// `context.watch`. Só a aba e o resumo do alto são refeitos.
typedef JourneySource<T> = JourneyTabState<T> Function(BuildContext context);

/// A nota escrita pela IA e o dia em que foi gerada.
typedef JourneyNote = ({String text, DateTime generatedAt});

/// Um próximo passo, com o texto já na voz escolhida.
typedef JourneyStepLink = ({String text, VoidCallback onTap});

/// De onde a página tira o que a retrospectiva não traz. A composição do app
/// liga os Cubits; o catálogo e os testes, as fixtures. Uma aba sem fonte não
/// aparece: o vazio dela afirmaria uma ausência que ninguém apurou.
class JourneySources {
  const JourneySources({
    this.line,
    this.tops,
    this.income,
    this.habits,
    this.history,
    this.notices = const {},
    this.note,
    this.steps,
    this.onReevaluate,
    this.onEditSteps,
    this.onCloseMonth,
    this.onStreakEndShown,
  }) : assert(income == null || onEditSteps != null),
       assert(habits == null || onCloseMonth != null);

  final JourneySource<JourneyLineView>? line;

  /// Também informa os topos superados do alto da página, depois de apurados.
  final JourneySource<JourneyTopsView>? tops;
  final JourneySource<JourneyIncomeView>? income;

  /// Também informa a constância do alto da página.
  final JourneySource<JourneyHabitsView>? habits;

  /// A história com os marcos que as outras fontes apuraram. Nula, vale a que
  /// saiu da carteira.
  final JourneyView? Function(BuildContext context)? history;

  /// Aviso acima do conteúdo da aba, como o progresso ou uma falha parcial.
  /// Cada um é refeito sozinho. Nulo não ocupa espaço.
  final Map<JourneyTab, Widget? Function(BuildContext context)> notices;

  final JourneyNote? Function(BuildContext context)? note;

  /// No máximo dois, do mais ao menos importante.
  final List<JourneyStepLink> Function(BuildContext context)? steps;

  /// A ação do rodapé de Topos que pede os preços de novo. Nula, não aparece.
  final VoidCallback? Function(BuildContext context)? onReevaluate;

  /// Abre o editor de degraus.
  final void Function(BuildContext context)? onEditSteps;

  /// Abre o roteiro do fechamento.
  final void Function(BuildContext context, JourneyClosingView closing)?
  onCloseMonth;

  /// O fim de uma sequência de aportes foi mostrado.
  final void Function(BuildContext context)? onStreakEndShown;

  bool has(JourneyTab tab) => switch (tab) {
    JourneyTab.line => line != null,
    JourneyTab.tops => tops != null,
    JourneyTab.income => income != null,
    JourneyTab.habits => habits != null,
    JourneyTab.retrospective => true,
  };

  /// A aba de um endereço sem aba, ou com uma que não aparece: a Linha, quando
  /// há o que mostrar nela.
  JourneyTab get initial =>
      line == null ? JourneyTab.retrospective : JourneyTab.line;

  /// A aba que vale para o endereço: [tab], se aparece. Senão [first], a
  /// primeira na ordem da pessoa, ou [initial].
  JourneyTab resolve(JourneyTab? tab, {JourneyTab? first}) =>
      [tab, first].nonNulls.where(has).firstOrNull ?? initial;
}
