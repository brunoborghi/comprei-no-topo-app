import 'package:equatable/equatable.dart';

/// Os achados que o app sabe calcular, na ordem de prioridade dentro do mesmo
/// nível. [id] vai no identificador e no resumo enviado à IA: não muda.
enum InsightKind {
  assetWeight('asset_weight'),
  topThree('top_three'),
  sectorWeight('sector_weight'),
  classDrift('class_drift'),
  incomeCut('income_cut'),
  incomeRaise('income_raise'),
  incomeDependency('income_dependency'),
  twinAssets('twin_assets'),
  belowPeak('below_peak'),
  behindCdi('behind_cdi'),
  exDateSoon('ex_date_soon'),
  thesisChanged('thesis_changed'),
  vacancyUp('vacancy_up');

  const InsightKind(this.id);
  final String id;
}

enum InsightLevel { attention, info }

/// A tela que explica o achado. Quem abre é a apresentação.
enum InsightTarget {
  /// O Raio-X de [Insight.subject].
  asset,
  positions,
  risk,
  goals,
  dividends,
  receivables,
  journeyLine,
  overview,
}

/// As chaves de [Insight.metrics]. Percentuais, pontos percentuais, contagens e
/// dias. Nenhuma guarda valor em reais, saldo nem quantidade.
abstract final class InsightMetric {
  /// O percentual que dispara o achado.
  static const pct = 'pct';

  /// O limite que o app acompanha, na mesma unidade da medida.
  static const limit = 'limit';
  static const targetPct = 'targetPct';

  /// Diferença em pontos percentuais, com sinal.
  static const gapPp = 'gapPp';
  static const correlation = 'correlation';
  static const months = 'months';
  static const days = 'days';
}

/// Um fato da carteira que merece atenção. A mesma carteira produz os mesmos
/// achados, com os mesmos identificadores.
final class Insight extends Equatable {
  const Insight({
    required this.id,
    required this.kind,
    required this.level,
    required this.subject,
    required this.metrics,
    required this.target,
    this.otherSubject,
    this.date,
  });

  /// `tipo:assunto:período`, como `asset_weight:PETR4:2027T1`.
  final String id;
  final InsightKind kind;
  final InsightLevel level;

  /// Código do ativo, nome da classe ou do setor. Vazio quando o achado é da
  /// carteira inteira.
  final String subject;

  /// O outro ativo de um par.
  final String? otherSubject;

  /// De [InsightMetric].
  final Map<String, num> metrics;

  /// A data-com ou o dia da conferência da tese.
  final DateTime? date;
  final InsightTarget target;

  @override
  List<Object?> get props => [
    id,
    kind,
    level,
    subject,
    otherSubject,
    metrics,
    date,
    target,
  ];
}
