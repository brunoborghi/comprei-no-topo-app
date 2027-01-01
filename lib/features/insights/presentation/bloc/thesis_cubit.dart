import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/asset_ai_status.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart'
    show ThesisSave;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'thesis_state.dart';

/// A tese de um ativo e a conferência dela. Vive com um titular e um ativo:
/// trocar qualquer um fecha este cubit, e a resposta atrasada se perde.
@injectable
final class ThesisCubit extends Cubit<ThesisState> {
  ThesisCubit({
    @ignoreParam this.ownerId = '',
    @ignoreParam this.ticker = '',
    @ignoreParam this._load,
    @ignoreParam this._save,
    @ignoreParam this._delete,
    @ignoreParam this._check,
  }) : super(const ThesisLoading());

  final String ownerId, ticker;
  final LoadTheses? _load;
  final SaveThesis? _save;
  final DeleteThesis? _delete;
  final CheckThesis? _check;
  final _reads = CancellationSignal();

  bool _aiEnabled = true;

  /// Muda a cada gravação: a conferência do texto anterior não vale mais.
  int _edition = 0;

  /// Lê a tese e pede a conferência. A API só chama o modelo quando há dado mais
  /// novo que o da última.
  Future<void> open({required bool aiEnabled}) async {
    if (_load == null) return;
    _aiEnabled = aiEnabled;
    emit(
      state is ThesisFailure
          ? const ThesisFailure(retrying: true)
          : const ThesisLoading(),
    );
    final read = await _read();
    if (isClosed) return;
    switch (read) {
      case Err(:final failure):
        if (!isCancelled(failure)) emit(const ThesisFailure());
      case Success(:final data):
        emit(ThesisReady(thesis: data, ai: _idle));
        await _runCheck();
    }
  }

  /// A plataforma ligou ou desligou a IA com a tela aberta.
  Future<void> allowAi(bool enabled) async {
    if (enabled == _aiEnabled) return;
    _aiEnabled = enabled;
    final now = state;
    if (now is! ThesisReady) return;
    _edition++;
    emit(now.copyWith(ai: _idle));
    await _runCheck();
  }

  /// Confere de novo, mesmo sem dado novo.
  Future<void> checkAgain() => _runCheck(force: true);

  Future<void> save(String typed) async {
    final now = state, save = _save;
    if (now is! ThesisReady || now.busy || save == null) return;
    // A API recusa quebra de linha.
    final text = typed.trim().replaceAll(RegExp(r'\s+'), ' ');
    _edition++;
    emit(now.copyWith(ai: _idle, save: ThesisSave.saving));
    final result = await save(
      ownerId,
      ticker,
      text: text,
      baseVersion: now.thesis?.version,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        await _saved(data);
      case Err(:final failure):
        switch (failure) {
          case InsightFailure(refusal: InsightRefusal.staleVersion):
            await _conflict(now, text);
          case InsightFailure(refusal: InsightRefusal.tooMany):
            emit(now.copyWith(ai: _idle, save: ThesisSave.tooMany));
          default:
            emit(now.copyWith(ai: _idle, save: ThesisSave.failed));
        }
    }
  }

  /// O texto novo ainda não tem situação: pede a primeira.
  Future<void> _saved(Thesis thesis) async {
    emit(ThesisReady(thesis: thesis, ai: _idle));
    if (thesis.check == null) await _runCheck();
  }

  /// Outra versão foi gravada antes. A atual aparece, e a próxima tentativa
  /// parte dela.
  Future<void> _conflict(ThesisReady before, String text) async {
    final read = await _read();
    if (isClosed) return;
    switch (read) {
      // A tentativa anterior chegou à API, e só a resposta se perdeu.
      case Success(:final data?) when data.text == text:
        await _saved(data);
      case Success(:final data?):
        emit(ThesisReady(thesis: data, ai: _idle, save: ThesisSave.conflict));
      case Success():
        emit(ThesisReady(ai: _idle, save: ThesisSave.failed));
      case Err():
        emit(before.copyWith(ai: _idle, save: ThesisSave.failed));
    }
  }

  Future<void> delete() async {
    final now = state, delete = _delete;
    if (now is! ThesisReady || now.thesis == null || now.busy) return;
    if (delete == null) return;
    _edition++;
    emit(now.copyWith(ai: _idle, save: ThesisSave.deleting));
    final result = await delete(ownerId, ticker);
    if (isClosed) return;
    emit(switch (result) {
      Success() => ThesisReady(ai: _idle),
      Err() => now.copyWith(ai: _idle, save: ThesisSave.deleteFailed),
    });
  }

  /// A pessoa desistiu de editar: o aviso da última tentativa não vale mais.
  void dismiss() {
    final now = state;
    if (now is ThesisReady && !now.busy) {
      emit(now.copyWith(save: ThesisSave.idle));
    }
  }

  InsightAi get _idle => InsightAi(
    status: _aiEnabled ? InsightAiStatus.ready : InsightAiStatus.off,
  );

  Future<Result<Thesis?>> _read() async =>
      switch (await _load!(ownerId, signal: _reads)) {
        Success(:final data) => Success(
          data.where((thesis) => thesis.ticker == _code).firstOrNull,
        ),
        Err(:final failure) => Err(failure),
      };

  String get _code => ticker.trim().toUpperCase();

  /// Não é cancelada ao sair: a API já contou a chamada, e só guarda o texto se
  /// terminar.
  Future<void> _runCheck({bool force = false, bool again = false}) async {
    final now = state, check = _check;
    if (now is! ThesisReady || check == null || !_aiEnabled) return;
    final thesis = now.thesis;
    if (thesis == null || now.busy) return;
    if (now.ai.status == InsightAiStatus.loading) return;
    final edition = _edition;
    emit(now.copyWith(ai: const InsightAi(status: InsightAiStatus.loading)));
    final result = await check(ownerId, ticker, force: force);
    final after = state;
    if (isClosed || edition != _edition || after is! ThesisReady) return;
    switch (result) {
      case Success(:final data) when _rejected(data.check, thesis.check):
        // O motivo não passou na conferência do texto: vale a situação anterior.
        emit(
          after.copyWith(ai: const InsightAi(status: InsightAiStatus.failed)),
        );
      case Success(:final data):
        emit(ThesisReady(thesis: data, ai: _idle, save: after.save));
      case Err(:final failure) when isCancelled(failure):
        emit(after.copyWith(ai: _idle));
      // Apagada em outro aparelho.
      case Err(failure: InsightFailure(refusal: InsightRefusal.noThesis)):
        emit(ThesisReady(ai: _idle));
      // Editada em outro aparelho durante a conferência.
      case Err(failure: InsightFailure(refusal: InsightRefusal.staleVersion))
          when !again:
        final read = await _read();
        if (isClosed || edition != _edition) return;
        switch (read) {
          case Success(:final data):
            emit(ThesisReady(thesis: data, ai: _idle));
            await _runCheck(force: force, again: true);
          case Err(:final failure):
            emit(after.copyWith(ai: assetAiAfter(failure)));
        }
      case Err(:final failure):
        emit(after.copyWith(ai: assetAiAfter(failure)));
    }
  }

  /// Situação nova sem motivo: o texto da IA foi descartado.
  static bool _rejected(ThesisCheck? next, ThesisCheck? before) =>
      next != null &&
      next != before &&
      next.reason == null &&
      next.status != ThesisStatus.noData;

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
