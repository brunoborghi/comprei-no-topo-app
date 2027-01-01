import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/letter_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// As abas da Bússola, na ordem. [id] vai na URL e não muda.
enum InsightTab {
  achados('achados', 'Achados'),
  carta('carta', 'Carta'),
  perguntas('perguntas', 'Perguntas'),
  espelho('espelho', 'Espelho'),
  eSe('e-se', 'E se');

  const InsightTab(this.id, this.label);
  final String id, label;

  /// Endereço para links cruzados: "/bussola?tab=carta".
  String get path => '${AppDestination.bussola.path}?tab=$id';

  /// Nulo sem aba no endereço, ou com uma desconhecida.
  static InsightTab? parse(String? id) =>
      values.where((tab) => tab.id == id).firstOrNull;
}

/// O que uma aba tem para mostrar.
sealed class InsightTabState<T> extends Equatable {
  const InsightTabState();

  @override
  List<Object?> get props => const [];
}

final class InsightTabLoading<T> extends InsightTabState<T> {
  const InsightTabLoading();
}

/// A carteira foi lida e não tem o que esta aba conta.
final class InsightTabEmpty<T> extends InsightTabState<T> {
  const InsightTabEmpty();
}

/// Falta parte da história: afirmar qualquer coisa seria falso.
final class InsightTabPartial<T> extends InsightTabState<T> {
  const InsightTabPartial({required this.onRetry, this.retrying = false});

  final VoidCallback onRetry;
  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

/// O que não veio e o que isso muda na tela, cada um em uma frase. [title] vai sem
/// o ponto final.
typedef InsightMissing = ({String title, String note});

/// Nada pôde ser lido. Quando há o que manter na tela, é [InsightTabReady] com
/// [InsightTabReady.onRetry].
final class InsightTabFailure<T> extends InsightTabState<T> {
  const InsightTabFailure({required this.onRetry, this.retrying = false});

  final VoidCallback onRetry;
  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

final class InsightTabReady<T> extends InsightTabState<T> {
  const InsightTabReady(
    this.view, {
    this.onRetry,
    this.retrying = false,
    this.missing,
  });

  /// Passe a mesma instância enquanto o dado não mudar.
  final T view;

  /// A releitura falhou, e a aba mantém o que já mostrava. Nulo, está em dia.
  final VoidCallback? onRetry;
  final bool retrying;

  /// O que não veio, quando a carteira está em dia e falta só uma parte. Nulo, o
  /// aviso fala da aba inteira.
  final InsightMissing? missing;

  @override
  List<Object?> get props => [view, onRetry != null, retrying, missing];
}

/// Lê o estado de uma aba no `build` dela, com `context.select` ou
/// `context.watch`. Só a aba é refeita.
typedef InsightSource<T> = InsightTabState<T> Function(BuildContext context);

/// De onde a página tira o que cada aba mostra. A composição do app liga os
/// Cubits; o catálogo e os testes, as fixtures. Uma aba sem fonte aparece e diz
/// que ainda não está disponível.
final class InsightSources {
  const InsightSources({
    this.findings,
    this.letter,
    this.questions,
    this.mirror,
    this.whatIf,
    this.onFindingsShown,
    this.onRetryFunds,
    this.onWriteLetter,
    this.onExplain,
  });

  final InsightSource<FindingsView>? findings;
  final InsightSource<LetterView>? letter;
  final InsightSource<QuestionsView>? questions;
  final InsightSource<MirrorView>? mirror;
  final InsightSource<WhatIfView>? whatIf;

  /// A aba Achados está à vista com achados novos.
  final void Function(BuildContext context)? onFindingsShown;

  /// Lê de novo só os fundos que não foram avaliados.
  final void Function(BuildContext context)? onRetryFunds;

  /// Pede a carta da semana.
  final void Function(BuildContext context)? onWriteLetter;

  /// Pede a explicação de uma resposta.
  final void Function(BuildContext context, QuestionId question)? onExplain;
}
