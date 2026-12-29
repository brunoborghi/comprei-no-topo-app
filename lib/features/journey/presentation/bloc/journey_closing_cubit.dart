import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A situação do imposto do mês. [read] devolve nulo quando não foi possível
/// conferir.
typedef ClosingTaxSource = ({
  Future<ClosingTax?> Function() read,
  void Function() cancel,
  void Function() dispose,
});

/// Grava o fechamento. Nulo quando o servidor confirmou.
typedef SaveClosing = Future<Failure?> Function(ClosingTax? tax);

final class JourneyClosingState extends Equatable {
  const JourneyClosingState({
    this.tax,
    this.readingTax = false,
    this.saving = false,
    this.failure,
    this.closed = false,
  });

  /// Nula, a conferir.
  final ClosingTax? tax;
  final bool readingTax, saving;

  /// A última gravação falhou. O mês continua aberto, salvo em conflito.
  final Failure? failure;
  final bool closed;

  @override
  List<Object?> get props => [tax, readingTax, saving, failure, closed];
}

/// Um roteiro de fechamento aberto: a leitura do imposto, só no passo dele, e a
/// gravação. Quem cria encerra.
final class JourneyClosingCubit extends Cubit<JourneyClosingState> {
  JourneyClosingCubit({
    required this._tax,
    required this._save,
  }) : super(const JourneyClosingState());

  final ClosingTaxSource _tax;
  final SaveClosing _save;
  int _ticket = 0;

  /// Chegou ao passo do imposto. O que já foi conferido não é lido de novo.
  Future<void> enterTax() async {
    if (state.tax != null || state.readingTax || state.saving) return;
    final ticket = ++_ticket;
    emit(const JourneyClosingState(readingTax: true));
    final tax = await _tax.read();
    if (isClosed || ticket != _ticket) return;
    emit(JourneyClosingState(tax: tax));
  }

  /// Saiu do passo: a leitura pendente é cancelada e fica a conferir.
  void leaveTax() {
    if (!state.readingTax) return;
    _ticket++;
    _tax.cancel();
    emit(const JourneyClosingState());
  }

  Future<void> save() async {
    if (state.saving || state.closed) return;
    leaveTax();
    final tax = state.tax;
    emit(JourneyClosingState(tax: tax, saving: true));
    final failure = await _save(tax);
    if (isClosed) return;
    emit(
      JourneyClosingState(tax: tax, failure: failure, closed: failure == null),
    );
  }

  @override
  Future<void> close() {
    _ticket++;
    _tax.dispose();
    return super.close();
  }
}
