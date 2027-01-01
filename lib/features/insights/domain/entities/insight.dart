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

  /// A lista fechada do que pode ir no resumo enviado à IA.
  static const all = {pct, limit, targetPct, gapPp, correlation, months, days};
}

/// O assunto de um achado da carteira inteira, no identificador.
const wholePortfolioSubject = 'carteira';

final _code = RegExp(r'^[A-Z0-9^][A-Z0-9.=^-]*$');
final _notInName = RegExp(r'[^\p{L} /-]+', unicode: true);
final _spaces = RegExp(r' {2,}');

/// O nome como a API o aceita: código de ativo, ou até 40 letras, espaços,
/// barras e hífens. Fora disso ela descarta o achado sem avisar.
String insightSubject(String name) {
  final text = name.trim();
  if (_code.hasMatch(text)) return text;
  final clean = text
      .replaceAll(_notInName, ' ')
      .replaceAll(_spaces, ' ')
      .trim();
  return clean.length <= 40 ? clean : clean.substring(0, 40).trim();
}

/// O único lugar que monta o identificador `tipo:assunto:período`. As três
/// partes ficam preenchidas e sem `:`. [period] é `2027T1`, `2027-01` ou
/// `2027-01-04`.
String insightId(
  InsightKind kind, {
  required String subject,
  String? otherSubject,
  required String period,
}) {
  assert(RegExp(r'^\d{4}(T[1-4]|-\d{2}(-\d{2})?)$').hasMatch(period), period);
  final first = insightSubject(subject);
  final about = first.isEmpty
      ? wholePortfolioSubject
      : otherSubject == null
      ? first
      : '$first-${insightSubject(otherSubject)}';
  return '${kind.id}:$about:$period';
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

  /// De [insightId], como `asset_weight:PETR4:2027T1`.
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
