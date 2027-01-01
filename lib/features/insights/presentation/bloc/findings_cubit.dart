import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_input.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_engine.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'findings_state.dart';

/// As leituras que completam os achados. Uma que falta deixa só o que depende
/// dela de fora.
typedef FindingsReads = ({
  LoadSeenFindings? seen,
  MarkFindingsSeen? markSeen,
  LoadTheses? theses,
  LoadFiiInsight? fund,
  DateTime Function() now,
});

/// Os achados da carteira aberta e os que a conta já viu. É um só para o app: a
/// página, o ponto da navegação e as outras telas leem o mesmo estado.
@lazySingleton
final class FindingsCubit extends Cubit<FindingsState> {
  FindingsCubit() : super(const FindingsLoading());

  /// Quantos fundos a vacância avalia, e quantos por vez.
  static const maxFunds = 40, fundsAtOnce = 3;

  FindingsReads? _reads;
  PortfolioView? _view;
  (String, bool)? _session;

  /// Vale até a troca de titular.
  CancellationSignal _account = CancellationSignal();

  Set<String>? _seen;
  bool _seenFailed = false;
  final _sent = <String>{};
  List<Thesis>? _theses;
  bool _readingTheses = false, _thesesAnswered = false;
  CntSectorWeights? _sectors;

  // A visita à aba.
  bool _open = false;
  final _fresh = <String>{};
  final _order = <String>[];

  // A vacância. O que foi lido vale até a releitura da revisão seguinte.
  final _vacancy = <String, List<InsightVacancy>>{};
  final _done = <String>{}, _failed = <String>{};
  int? _vacancyRevision;
  CancellationSignal? _funds;
  bool _retrying = false;

  /// Liga as leituras. O construtor fica sem dependências porque o Cubit nasce
  /// com o app, antes da sessão.
  void attach(FindingsReads reads) => _reads = reads;

  /// A carteira mudou.
  void show(PortfolioView view) {
    if (isClosed) return;
    _view = view;
    final session = (view.ownerId, view.isAuthenticated);
    if (session != _session) {
      _session = session;
      _forget();
      if (view.isAuthenticated) {
        unawaited(_loadSeen());
        unawaited(_loadTheses());
      }
    }
    _publish();
    if (_open) unawaited(_readFunds());
  }

  /// A tela de Risco leu os pesos por setor. Valem para a conta e a revisão
  /// deles: com a carteira alterada, o achado sai até a leitura seguinte.
  void showSectors(CntSectorWeights weights) {
    if (isClosed || weights.ownerId != _view?.ownerId) return;
    _sectors = weights;
    _publish();
  }

  /// A aba Achados apareceu ou saiu da tela.
  void setOpen(bool open) {
    if (open == _open || isClosed) return;
    _open = open;
    if (open) {
      // Uma tese conferida no Raio-X muda o achado.
      unawaited(_loadTheses());
      _publish();
      unawaited(_readFunds());
    } else {
      _stopFunds();
      _fresh.clear();
      _order.clear();
      _publish();
    }
  }

  /// Os achados à vista foram exibidos. Marca todos em um pedido, sem esperar a
  /// resposta: se ela falhar, a conta os vê como novos na próxima sessão.
  void markShown() {
    final state = this.state, mark = _reads?.markSeen, owner = _view?.ownerId;
    if (state is! FindingsReady || mark == null || owner == null) return;
    final ids = [
      for (final finding in state.findings)
        if (_seen?.contains(finding.id) != true && !_sent.contains(finding.id))
          finding.id,
    ].take(MarkFindingsSeen.maxAtOnce).toList();
    if (ids.isEmpty) return;
    _sent.addAll(ids);
    if (_seen case final seen?) _seen = {...seen, ...ids};
    _publish();
    unawaited(mark(owner, ids, signal: _account));
  }

  /// Lê de novo só os fundos que falharam.
  void retryFunds() {
    if (_funds != null || _failed.isEmpty) return;
    _retrying = true;
    _publish();
    unawaited(_readFunds(failed: true));
  }

  void _forget() {
    _account.cancel();
    _account = CancellationSignal();
    _stopFunds();
    _seen = null;
    _seenFailed = false;
    _sent.clear();
    _theses = null;
    _readingTheses = false;
    _thesesAnswered = false;
    _sectors = null;
    _fresh.clear();
    _order.clear();
    _vacancy.clear();
    _done.clear();
    _failed.clear();
    _vacancyRevision = null;
  }

  Future<void> _loadSeen() async {
    final load = _reads?.seen, account = _account;
    if (load == null) return;
    final result = await load(_view!.ownerId, signal: account);
    if (isClosed || account.cancelled) return;
    switch (result) {
      case Success(:final data):
        _seen = {...data, ..._sent};
      case Err():
        _seenFailed = true;
    }
    _publish();
  }

  /// A falha mantém as teses de antes e não impede os outros achados.
  Future<void> _loadTheses() async {
    final load = _reads?.theses, account = _account;
    final view = _view;
    if (load == null ||
        view == null ||
        !view.isAuthenticated ||
        _readingTheses) {
      return;
    }
    _readingTheses = true;
    final result = await load(view.ownerId, signal: account);
    if (isClosed || account.cancelled) return;
    _readingTheses = false;
    _thesesAnswered = true;
    if (result case Success(:final data)) _theses = data;
    _publish();
  }

  void _stopFunds() {
    _funds?.cancel();
    _funds = null;
    _retrying = false;
  }

  /// Os maiores fundos imobiliários da carteira.
  List<String> _fundsOf(PortfolioView view) {
    final funds = [
      for (final asset in view.snapshot.assets)
        if (asset.assetClass == AssetClass.fiis &&
            asset.ticker.trim().isNotEmpty)
          asset,
    ]..sort((a, b) => b.balanceBrl.compareTo(a.balanceBrl));
    return {for (final fund in funds) fund.ticker.trim().toUpperCase()}
        .take(maxFunds)
        .toList();
  }

  Future<void> _readFunds({bool failed = false}) async {
    final load = _reads?.fund, view = _view;
    final revision = view?.snapshot.revision;
    if (!_open ||
        load == null ||
        view == null ||
        !view.isAuthenticated ||
        revision == null) {
      return;
    }
    if (revision != _vacancyRevision) {
      _stopFunds();
      _vacancyRevision = revision;
      _done.clear();
      _failed.clear();
    }
    if (_funds != null) return;
    final pending = Queue.of([
      for (final fund in _fundsOf(view))
        if (!_done.contains(fund) && _failed.contains(fund) == failed) fund,
    ]);
    if (pending.isEmpty) {
      _retrying = false;
      return _publish();
    }
    final signal = _funds = CancellationSignal();
    Future<void> next() async {
      while (pending.isNotEmpty && !signal.cancelled) {
        final fund = pending.removeFirst();
        final result = await load(fund, read: signal);
        if (isClosed || signal.cancelled) return;
        switch (result) {
          case Success(:final data):
            _done.add(fund);
            _failed.remove(fund);
            _vacancy[fund] = vacancyReading(data.dataOrNull);
          case Err():
            _failed.add(fund);
        }
        _publish();
      }
    }

    await Future.wait([
      for (var i = math.min(fundsAtOnce, pending.length); i > 0; i--) next(),
    ]);
    if (isClosed || signal.cancelled) return;
    _funds = null;
    _retrying = false;
    _publish();
  }

  void _publish() {
    final view = _view, reads = _reads;
    if (isClosed || view == null || reads == null) return;
    final input = view.isAuthenticated
        ? insightReading(
            view,
            now: reads.now(),
            sectors: switch (_sectors) {
              final read? when read.revision == view.snapshot.wealthRevision =>
                [
                  for (final sector in read.sectors)
                    (name: sector.name, sharePct: sector.weightPct),
                ],
              _ => null,
            },
            theses: _theses,
            vacancy: _vacancy,
          )
        : null;
    if (input == null) {
      return emit(
        view.isAuthenticated && view.readFailed
            ? const FindingsFailure()
            : const FindingsLoading(),
      );
    }
    if (!input.complete) return emit(const FindingsPartial());
    final computed = InsightEngine.findings(input);
    // A mesma lista enquanto nada muda: as outras telas não são refeitas.
    final findings = switch (state) {
      FindingsReady(:final findings) when listEquals(findings, computed) =>
        findings,
      _ => computed,
    };
    if (_open) {
      _order.addAll([
        for (final finding in findings)
          if (!_order.contains(finding.id)) finding.id,
      ]);
      if (_seen case final seen?) {
        _fresh.addAll([
          for (final finding in findings)
            if (!seen.contains(finding.id)) finding.id,
        ]);
      }
    }
    emit(
      FindingsReady(
        findings,
        seen: _seen,
        fresh: {..._fresh},
        order: [..._order],
        // Durante a primeira leitura, um fundo ainda pode chegar.
        skippedFunds: _funds == null || _retrying ? {..._failed} : const {},
        retryingFunds: _retrying,
        stale: view.readFailed,
        thesesPending: reads.theses != null && !_thesesAnswered,
      ),
    );
    // Sem saber o que já foi visto não há selo, mas o que foi exibido conta.
    if (_open && _seenFailed) markShown();
  }

  @override
  Future<void> close() {
    _account.cancel();
    _stopFunds();
    return super.close();
  }
}
