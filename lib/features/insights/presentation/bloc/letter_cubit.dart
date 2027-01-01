import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/letter_week.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'letter_state.dart';

/// Em que pé está a carteira de onde sai o resumo da carta.
enum LetterBasis {
  /// A carteira ou os achados ainda não chegaram.
  waiting,

  /// Falta parte da história: não há achado certo.
  partial,
  failed,
  ready,
}

/// O que a carta precisa saber da sessão e da carteira.
typedef LetterWallet = ({
  String ownerId,
  bool authenticated,
  bool aiEnabled,
  LetterBasis basis,
  List<InsightDigestItem> findings,
  bool playful,

  /// O resumo da Travessia com o que já está em memória. Só é montado quando há
  /// uma carta a pedir, e não espera por nada.
  JourneyDigest? Function() journey,
});

/// As cartas guardadas da conta e o pedido da desta semana.
///
/// Só lê com a aba à vista. Sem a carta da semana, pede uma vez; depois de uma
/// falha, só por toque, porque cada tentativa conta no teto do dia. Sair da aba
/// não cancela um pedido feito: a API já o contou, e a carta fica guardada.
@injectable
final class LetterCubit extends Cubit<LetterState> {
  LetterCubit({
    @ignoreParam this._load,
    @ignoreParam this._write,
    @ignoreParam this._budget,
    @ignoreParam this._now = DateTime.now,
  }) : super(const LetterLoading());

  static const maxArchive = 26;

  final LoadLetters? _load;
  final WriteLetter? _write;
  final LoadAiBudget? _budget;
  final DateTime Function() _now;

  LetterWallet? _wallet;
  bool _visible = false;

  /// Muda com a sessão: descarta a resposta pedida na anterior.
  int _ticket = 0;

  /// Da mais nova à mais antiga. Nulas até a primeira leitura.
  List<Letter>? _letters;
  bool _loadFailed = false;
  CancellationSignal? _reading;

  int? _remaining;
  CancellationSignal? _countingSignal;
  Future<void>? _counting;

  InsightAiStatus _status = InsightAiStatus.ready;

  /// A semana em que a carta já foi pedida sem toque.
  String? _askedWeek;

  /// Não há o que contar. [_declined], quando foi a API que disse.
  bool _nothing = false, _declined = false;

  void show(LetterWallet wallet) {
    final before = _wallet;
    _wallet = wallet;
    if (before == null ||
        before.ownerId != wallet.ownerId ||
        before.authenticated != wallet.authenticated) {
      _forget();
      if (before != null) emit(const LetterLoading());
      if (_visible) _visit();
      return;
    }
    if (_declined && !_sameFindings(before.findings, wallet.findings)) {
      _askAgain();
    }
    _advance();
  }

  /// A aba apareceu ou saiu da tela.
  void setVisible(bool visible) {
    if (visible == _visible) return;
    _visible = visible;
    if (visible) {
      _visit();
    } else {
      _stopReading();
      _publish();
    }
  }

  /// Lê as cartas de novo, a pedido da pessoa.
  void reload() {
    if (_reading == null) unawaited(_readLetters());
  }

  /// Pede a carta da semana por toque.
  void write() {
    if (_canWrite) unawaited(_ask());
  }

  static bool _sameFindings(
    List<InsightDigestItem> before,
    List<InsightDigestItem> after,
  ) =>
      before.length == after.length &&
      before.indexed.every((entry) => entry.$2.id == after[entry.$1].id);

  void _forget() {
    _ticket++;
    _stopReading();
    _countingSignal?.cancel();
    _counting = null;
    _letters = null;
    _loadFailed = false;
    _remaining = null;
    _status = InsightAiStatus.ready;
    _askedWeek = null;
    _nothing = false;
    _declined = false;
  }

  void _askAgain() {
    _askedWeek = null;
    _declined = false;
  }

  void _stopReading() {
    _reading?.cancel();
    _reading = null;
  }

  void _visit() {
    if (_wallet?.authenticated != true) return;
    // O teto vale por dia, e a resposta sem assunto não gastou nada.
    if (_status == InsightAiStatus.dailyLimit) {
      _status = InsightAiStatus.ready;
      _askAgain();
    } else if (_declined) {
      _askAgain();
    }
    unawaited(_counting = _count());
    if (_current == null && _status != InsightAiStatus.loading) {
      // Outro aparelho pode tê-la escrito.
      unawaited(_readLetters());
    } else {
      _advance();
    }
  }

  /// A desta semana. Com o relógio do aparelho atrasado, a mais nova.
  Letter? get _current {
    final newest = _letters?.firstOrNull, week = letterWeek(_now());
    return newest != null && newest.week.compareTo(week) >= 0 ? newest : null;
  }

  bool get _canWrite {
    final wallet = _wallet;
    return !isClosed &&
        wallet != null &&
        wallet.authenticated &&
        wallet.aiEnabled &&
        wallet.basis == LetterBasis.ready &&
        _letters != null &&
        !_loadFailed &&
        _reading == null &&
        _status != InsightAiStatus.loading &&
        _current == null;
  }

  void _advance() {
    if (_visible && _canWrite && _askedWeek != letterWeek(_now())) {
      unawaited(_ask());
    } else {
      _publish();
    }
  }

  Future<void> _readLetters() async {
    final wallet = _wallet;
    if (isClosed || wallet == null || !wallet.authenticated) return;
    final signal = _reading = CancellationSignal();
    _publish();
    final result = await _load?.call(wallet.ownerId, signal: signal);
    if (isClosed || _reading != signal) return;
    _reading = null;
    switch (result) {
      case Success(:final data):
        _letters = data;
        _loadFailed = false;
      case Err(:final failure) when failure.code == _cancelled:
        break;
      case Err() || null:
        _loadFailed = true;
    }
    _advance();
  }

  /// As chamadas que restam. Sem a resposta, não se sabe, e a carta é pedida.
  Future<void> _count() async {
    final wallet = _wallet, ticket = _ticket;
    if (wallet == null) return;
    _countingSignal?.cancel();
    final signal = _countingSignal = CancellationSignal();
    final result = await _budget?.call(wallet.ownerId, signal: signal);
    if (isClosed || ticket != _ticket || signal.cancelled) return;
    _remaining = result?.dataOrNull?.remaining;
    _publish();
  }

  Future<void> _ask() async {
    final wallet = _wallet!, ticket = _ticket, journey = wallet.journey();
    _nothing = wallet.findings.isEmpty && journey == null;
    if (_nothing) {
      _status = InsightAiStatus.ready;
      _publish();
      return;
    }
    _askedWeek = letterWeek(_now());
    _status = InsightAiStatus.loading;
    _publish();
    await _counting;
    if (isClosed || ticket != _ticket) return;
    if (_remaining == 0) {
      _status = InsightAiStatus.dailyLimit;
      _publish();
      return;
    }
    final result = await _write?.call(
      wallet.ownerId,
      findings: wallet.findings,
      journey: journey,
      playful: wallet.playful,
    );
    if (isClosed || ticket != _ticket) return;
    _status = InsightAiStatus.ready;
    switch (result) {
      case Success(data: final letter?):
        _letters = [
          letter,
          for (final old in _letters ?? const <Letter>[])
            if (old.week != letter.week) old,
        ]..sort((a, b) => b.week.compareTo(a.week));
      case Success():
        _nothing = _declined = true;
      case Err(failure: InsightFailure(refusal: InsightRefusal.dailyLimit)):
        _status = InsightAiStatus.dailyLimit;
      case Err(:final failure) when failure.code == _cancelled:
        _askedWeek = null;
      case Err() || null:
        _status = InsightAiStatus.failed;
    }
    _publish();
    // Até a resposta recusada na conferência conta no teto.
    unawaited(_counting = _count());
  }

  static const _cancelled = 'cancelled';

  void _publish() {
    final wallet = _wallet;
    if (isClosed || wallet == null || !wallet.authenticated) return;
    final letters = _letters, retrying = _reading != null;
    if (letters == null) {
      emit(
        _loadFailed ? LetterFailure(retrying: retrying) : const LetterLoading(),
      );
      return;
    }
    final current = _current;
    final needsWallet = current == null && wallet.aiEnabled;
    final archive = letters
        .where((letter) => letter != current)
        .take(maxArchive)
        .toList();
    if (needsWallet && archive.isEmpty) {
      switch (wallet.basis) {
        case LetterBasis.partial:
          return emit(const LetterPartial());
        case LetterBasis.failed:
          return emit(const LetterFailure());
        case LetterBasis.waiting || LetterBasis.ready:
          break;
      }
    }
    if (needsWallet && wallet.basis == LetterBasis.waiting) {
      return emit(const LetterLoading());
    }
    emit(
      LetterReady(
        current: current,
        archive: List.unmodifiable(archive),
        ai: InsightAi(
          status: current != null
              ? InsightAiStatus.ready
              : wallet.aiEnabled
              ? _status
              : InsightAiStatus.off,
          remaining: _remaining,
        ),
        nothingNew:
            needsWallet && _nothing && wallet.basis == LetterBasis.ready,
        stale: _loadFailed || needsWallet && wallet.basis != LetterBasis.ready,
        retrying: retrying,
      ),
    );
  }

  @override
  Future<void> close() {
    _reading?.cancel();
    _countingSignal?.cancel();
    return super.close();
  }
}
