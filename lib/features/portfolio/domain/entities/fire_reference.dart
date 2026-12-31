import 'package:equatable/equatable.dart';

import 'fire_goal.dart';
export 'fire_goal.dart';

final class FireIncome extends Equatable {
  FireIncome({
    this.source,
    this.fromExclusive,
    this.through,
    this.complete,
    this.receivedBrl,
    this.announcedBrl,
    this.paidCount,
    this.announcedCount,
    this.unresolved,
    this.estimatedTaxCount,
    Iterable<String> origins = const [],
    Iterable<String> fxReferences = const [],
  }) : origins = List.unmodifiable(origins),
       fxReferences = List.unmodifiable(fxReferences);
  final String? source, fromExclusive, through;
  final bool? complete;
  final double? receivedBrl, announcedBrl;
  final int? paidCount, announcedCount, unresolved, estimatedTaxCount;
  final List<String> origins, fxReferences;

  @override
  List<Object?> get props => [
    source,
    fromExclusive,
    through,
    complete,
    receivedBrl,
    announcedBrl,
    paidCount,
    announcedCount,
    unresolved,
    estimatedTaxCount,
    origins,
    fxReferences,
  ];
}

/// The goal is versioned independently of the income window and class targets.
final class FireReference extends Equatable {
  const FireReference({this.goal, this.income});
  final FireGoal? goal;
  final FireIncome? income;

  @override
  List<Object?> get props => [goal, income];
}

extension FireReferenceGoal on FireReference? {
  FireGoal get effectiveGoal => goalOr(FireGoal.defaults);

  /// A meta gravada manda. [initial] só vale enquanto não há uma.
  FireGoal goalOr(FireGoal initial) => this?.goal ?? initial;
}
