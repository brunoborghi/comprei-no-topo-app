import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:flutter/widgets.dart';

/// O que a pessoa fez na entrada, e de onde: os pontos de medição da proposta
/// `entrada-travessia`. Todos chegam a `LandingPage.onAction`, e só a ele.
///
/// Ninguém os envia ainda: o catálogo de eventos é de `medicao-de-produto`. A
/// tarefa 3.5 traduz cada um aqui ao lado e liga o tradutor no portão.
sealed class LandingAction extends Notification {
  const LandingAction();
}

/// A parada ficou ativa pela primeira vez nesta visita: `landing_stop_view`.
/// As que só passam durante um salto não contam.
final class LandingStopSeen extends LandingAction {
  const LandingStopSeen(this.stop);
  final LandingStop stop;
}

/// Toque na faixa de paradas: `landing_stop_jump`.
final class LandingStopChosen extends LandingAction {
  const LandingStopChosen(this.stop);
  final LandingStop stop;
}

/// De onde partiu o acesso.
enum LandingSignInSource {
  header('header'),
  arrival('arrival'),
  guide('index');

  const LandingSignInSource(this.id);

  /// Identificador estável, para a medição.
  final String id;
}

/// Toque em uma ação de entrar: `landing_sign_in_start`.
final class LandingSignInStarted extends LandingAction {
  const LandingSignInStarted(this.source);
  final LandingSignInSource source;
}

/// "Conhecer o app": `landing_tour_start`.
final class LandingTourStarted extends LandingAction {
  const LandingTourStarted();
}

/// De onde o painel de detalhe foi aberto.
enum LandingFeatureOrigin {
  stop('stop'),
  guide('index');

  const LandingFeatureOrigin(this.id);

  /// Identificador estável, para a medição.
  final String id;
}

/// Painel de detalhe aberto: `surface_open`, com `surface: landing_feature`.
final class LandingFeatureOpened extends LandingAction {
  const LandingFeatureOpened(this.feature, this.origin);
  final LandingFeature feature;
  final LandingFeatureOrigin origin;
}
