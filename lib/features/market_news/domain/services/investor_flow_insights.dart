import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:equatable/equatable.dart';

final class InvestorFlowProfileInsight extends Equatable {
  const InvestorFlowProfileInsight({
    required this.profile,
    required this.netMn,
    required this.streakDays,
    required this.streakInflow,
    required this.deltaVsPreviousMn,
  });

  final String profile;
  final double netMn;
  final int streakDays;
  final bool streakInflow;
  final double? deltaVsPreviousMn;

  @override
  List<Object?> get props => [
    profile,
    netMn,
    streakDays,
    streakInflow,
    deltaVsPreviousMn,
  ];
}

/// Deterministic reading of a B3 investor-flow series.
final class InvestorFlowInsights {
  const InvestorFlowInsights._();

  static List<InvestorFlowProfileInsight> fromSeries(
    List<InvestorFlowPointEntity> series, {
    List<InvestorFlowPointEntity> history = const [],
    bool fullPeriod = false,
  }) {
    if (series.isEmpty) return const [];
    final ordered = [...series]..sort((a, b) => a.date.compareTo(b.date));
    final windows = fullPeriod
        ? (current: ordered, previous: const <InvestorFlowPointEntity>[])
        : _windows(ordered, history);
    return [
      _profile(
        'Estrangeiro',
        windows.current,
        windows.previous,
        (p) => p.foreignMn,
      ),
      _profile(
        'Institucional',
        windows.current,
        windows.previous,
        (p) => p.institutionalMn,
      ),
      _profile(
        'Pessoa Física',
        windows.current,
        windows.previous,
        (p) => p.individualMn,
      ),
    ];
  }

  static ({
    List<InvestorFlowPointEntity> current,
    List<InvestorFlowPointEntity> previous,
  })
  _windows(
    List<InvestorFlowPointEntity> series,
    List<InvestorFlowPointEntity> history,
  ) {
    if (history.isNotEmpty) {
      final orderedHistory = [...history]
        ..sort((a, b) => a.date.compareTo(b.date));
      final first = series.first.date;
      final before = orderedHistory
          .where((point) => point.date.compareTo(first) < 0)
          .toList(growable: false);
      final previous = before.length <= series.length
          ? before
          : before.sublist(before.length - series.length);
      return (current: series, previous: previous);
    }
    if (series.length < 2) {
      return (current: series, previous: const []);
    }
    final window = series.length ~/ 2;
    return (
      current: series.sublist(series.length - window),
      previous: series.sublist(
        series.length - window * 2,
        series.length - window,
      ),
    );
  }

  static InvestorFlowProfileInsight _profile(
    String name,
    List<InvestorFlowPointEntity> current,
    List<InvestorFlowPointEntity> previous,
    double Function(InvestorFlowPointEntity point) pick,
  ) {
    final net = current.fold<double>(0, (sum, point) => sum + pick(point));
    final previousNet = previous.isEmpty
        ? null
        : previous.fold<double>(0, (sum, point) => sum + pick(point));
    var streak = 0;
    var inflow = false;
    for (var i = current.length - 1; i >= 0; i--) {
      final value = pick(current[i]);
      if (value == 0) break;
      final pointInflow = value > 0;
      if (streak == 0) {
        inflow = pointInflow;
        streak = 1;
        continue;
      }
      if (pointInflow != inflow) break;
      streak += 1;
    }
    return InvestorFlowProfileInsight(
      profile: name,
      netMn: net,
      streakDays: streak,
      streakInflow: inflow,
      deltaVsPreviousMn: previousNet == null ? null : net - previousNet,
    );
  }
}
