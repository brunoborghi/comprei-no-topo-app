import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

/// Uma posição, com o peso na carteira.
typedef InsightAsset = ({
  String ticker,
  AssetClass assetClass,
  String? sector,
  double weightPct,
});

/// Uma classe, com a meta. [deviationPp] é o peso menos a meta.
typedef InsightClass = ({
  AssetClass assetClass,
  double actualPct,
  double targetPct,
  double deviationPp,
});

/// A parte de um ativo ou setor em um total.
typedef InsightShare = ({String name, double sharePct});

/// Um provento. [date] é o dia do pagamento e [exDate], a data-com.
typedef InsightIncome = ({
  String ticker,
  DateTime date,
  DateTime? exDate,
  double totalBrl,
  bool received,
});

/// A correlação de dois ativos, medida em [months] meses.
typedef InsightPair = ({
  String first,
  String second,
  double correlation,
  int months,
});

/// O retorno de um mês `AAAA-MM`, em porcento.
typedef InsightMonth = ({String month, double portfolioPct, double? cdiPct});

/// A vacância de um fundo em um mês `AAAA-MM`, em porcento.
typedef InsightVacancy = ({String month, double vacancyPct});

/// O que a Bússola lê da carteira já carregada.
final class InsightInput extends Equatable {
  InsightInput({
    required this.complete,
    required DateTime now,
    this.assets = const [],
    this.classes = const [],
    this.topThreePct,
    this.incomeShare = const [],
    this.incomeEntries = const [],
    this.incomeEntriesSince,
    this.pairs = const [],
    this.fromPeakPct,
    this.months = const [],
    this.sectors,
    this.theses,
    this.vacancy,
  }) : now = DateTime.utc(now.year, now.month, now.day);

  /// A leitura trouxe a história inteira. Sem isso, não há achado.
  final bool complete;

  /// O dia de hoje em Brasília, sem hora.
  final DateTime now;
  final List<InsightAsset> assets;
  final List<InsightClass> classes;

  /// Soma dos três maiores. Nulo quando não se sabe.
  final double? topThreePct;

  /// Parte de cada ativo nos proventos de 12 meses.
  final List<InsightShare> incomeShare;
  final List<InsightIncome> incomeEntries;

  /// Quando a origem corta a lista de proventos, o dia do mais antigo que veio.
  /// Nulo, a lista está inteira.
  final DateTime? incomeEntriesSince;
  final List<InsightPair> pairs;

  /// Distância do maior patrimônio, em porcento. Negativa abaixo dele.
  final double? fromPeakPct;

  /// Os 12 últimos meses, em ordem.
  final List<InsightMonth> months;

  /// Nulo quando a exposição por setor ainda não foi lida nesta sessão.
  final List<InsightShare>? sectors;

  /// Nulo quando as teses ainda não foram lidas.
  final List<Thesis>? theses;

  /// Por código do fundo. Nulo antes da leitura sob demanda.
  final Map<String, List<InsightVacancy>>? vacancy;

  @override
  List<Object?> get props => [
    complete,
    now,
    assets,
    classes,
    topThreePct,
    incomeShare,
    incomeEntries,
    incomeEntriesSince,
    pairs,
    fromPeakPct,
    months,
    sectors,
    theses,
    vacancy,
  ];
}
