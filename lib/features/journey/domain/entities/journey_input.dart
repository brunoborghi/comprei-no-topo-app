import 'package:comprei_no_topo_app/features/dividends/domain/services/income_status.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:equatable/equatable.dart';

/// Um provento como a carteira entrega. [date] é `AAAA-MM-DD`.
typedef IncomeEntry = ({
  String date,
  String ticker,
  double totalBrl,
  String status,
});

/// Total recebido em um mês `AAAA-MM`.
typedef IncomeMonthTotal = ({String month, double total});

/// O que a Travessia lê da carteira já carregada.
final class JourneyInput extends Equatable {
  JourneyInput({
    required this.transactions,
    required this.balances,
    required this.incomeMonths,
    required this.incomeEntries,
    required this.complete,
    required DateTime now,
    this.incomeEntriesSince,
    this.incomeSteps = const [],
    this.closings = const [],
  }) : now = DateTime.utc(now.year, now.month, now.day);

  final List<PortfolioTransactionEntity> transactions;

  /// Um saldo por mês, em ordem.
  final List<MonthBalance> balances;
  final List<IncomeMonthTotal> incomeMonths;
  final List<IncomeEntry> incomeEntries;

  /// A leitura trouxe a história inteira.
  final bool complete;

  /// O dia de hoje, sem hora.
  final DateTime now;

  /// Quando a origem corta a lista de proventos, o dia do mais antigo que veio.
  /// Até ele podem faltar pagamentos. Nulo, a lista está inteira.
  final DateTime? incomeEntriesSince;

  /// Os degraus da trilha da renda, da meta e próprios.
  final List<IncomeStep> incomeSteps;

  /// Os meses fechados, gravados na conta.
  final List<MonthClosing> closings;

  /// A lista de proventos tem todos os pagamentos de [year].
  bool hasIncomeEntriesOf(int year) =>
      incomeEntriesSince == null || incomeEntriesSince!.year < year;

  /// Os proventos que já caíram na conta, com o dia em UTC.
  late final List<({DateTime day, String ticker, double totalBrl})> received =
      List.unmodifiable([
        for (final entry in incomeEntries)
          if (isReceivedIncome(entry.status) && entry.totalBrl.isFinite)
            if (dayOf(entry.date) case final day? when !day.isAfter(now))
              (
                day: day,
                ticker: entry.ticker.trim().toUpperCase(),
                totalBrl: entry.totalBrl,
              ),
      ]);

  /// As transações que aconteceram, com o dia em UTC.
  late final List<(DateTime, PortfolioTransactionEntity)> settled =
      List.unmodifiable([
        for (final tx in transactions)
          if (!tx.status.trim().toLowerCase().startsWith('cancelad'))
            if (dayOf(tx.date) case final day? when !day.isAfter(now))
              (day, tx),
      ]);

  /// O dia de uma data ISO, em UTC. Nulo quando não é data.
  static DateTime? dayOf(String raw) {
    final date = DateTime.tryParse(raw.trim());
    return date == null ? null : DateTime.utc(date.year, date.month, date.day);
  }

  /// A mesma carteira com os fechamentos gravados.
  JourneyInput withClosings(List<MonthClosing> closings) => JourneyInput(
    transactions: transactions,
    balances: balances,
    incomeMonths: incomeMonths,
    incomeEntries: incomeEntries,
    complete: complete,
    now: now,
    incomeEntriesSince: incomeEntriesSince,
    incomeSteps: incomeSteps,
    closings: closings,
  );

  @override
  List<Object?> get props => [
    transactions,
    balances,
    incomeMonths,
    incomeEntries,
    complete,
    now,
    incomeEntriesSince,
    incomeSteps,
    closings,
  ];
}
