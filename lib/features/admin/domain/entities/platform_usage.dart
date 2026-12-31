import 'package:equatable/equatable.dart';

/// Requisições por classe de uso. Nulo é contagem desconhecida, nunca zero.
final class UsageByClass extends Equatable {
  const UsageByClass({
    this.quote,
    this.history,
    this.events,
    this.profile,
    this.detail,
  });

  final int? quote, history, events, profile, detail;

  @override
  List<Object?> get props => [quote, history, events, profile, detail];
}

/// O consumo da BRAPI em um dia de [BrapiUsage.timezone].
final class UsageDay extends Equatable {
  const UsageDay({
    required this.day,
    this.sent,
    this.refused,
    this.total,
    this.budget,
    this.pausedMinutes,
    this.monthRemaining,
    this.monthLimit,
  });

  final DateTime day;
  final UsageByClass? sent, refused;
  final int? total, budget, pausedMinutes, monthRemaining, monthLimit;

  @override
  List<Object?> get props => [
    day,
    sent,
    refused,
    total,
    budget,
    pausedMinutes,
    monthRemaining,
    monthLimit,
  ];
}

final class BrapiUsage extends Equatable {
  const BrapiUsage({
    required this.days,
    required this.timezone,
    this.today,
    this.monthRemaining,
    this.monthLimit,
    this.monthReset,
  });

  /// Só os dias com contagem, em ordem de data.
  final List<UsageDay> days;
  final UsageDay? today;
  final int? monthRemaining, monthLimit;

  /// Como o provedor informa, sem formato garantido.
  final String? monthReset;
  final String timezone;

  @override
  List<Object?> get props => [
    days,
    today,
    monthRemaining,
    monthLimit,
    monthReset,
    timezone,
  ];
}

final class AiUsageEntry extends Equatable {
  const AiUsageEntry({
    required this.route,
    required this.model,
    required this.calls,
    required this.fallbacks,
    required this.failures,
    this.promptTokens,
    this.outputTokens,
  });

  final String route, model;
  final int calls, fallbacks, failures;

  /// Nulos quando o provedor não informou.
  final int? promptTokens, outputTokens;

  @override
  List<Object?> get props => [
    route,
    model,
    calls,
    fallbacks,
    failures,
    promptTokens,
    outputTokens,
  ];
}

final class AiUsageDay extends Equatable {
  const AiUsageDay({required this.day, required this.entries});

  final DateTime day;
  final List<AiUsageEntry> entries;

  @override
  List<Object?> get props => [day, entries];
}

final class AiUsage extends Equatable {
  const AiUsage({required this.days, required this.timezone});

  final List<AiUsageDay> days;
  final String timezone;

  @override
  List<Object?> get props => [days, timezone];
}
