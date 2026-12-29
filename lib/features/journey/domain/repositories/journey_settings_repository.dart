import 'package:comprei_no_topo_app/core/error/failure.dart'
    show ConflictFailure;
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';

abstract interface class JourneySettingsRepository {
  /// As escolhas da conta aberta. O servidor é lido uma vez por sessão, ou de
  /// novo com [refresh].
  Future<Result<JourneySettings>> read({bool refresh = false});

  /// Grava os degraus próprios. [base] é a leitura de onde a edição partiu: só
  /// a diferença entre ela e [steps] é aplicada.
  Future<Result<JourneySettings>> saveSteps(
    List<IncomeStep> steps, {
    required JourneySettings base,
  });

  /// Fecha [month] (`AAAA-MM`) com [record]. Um mês já fechado é recusado com
  /// [ConflictFailure] e não muda. Sem a confirmação do servidor, falha.
  Future<Result<JourneySettings>> closeMonth(
    String month,
    ClosingRecord record, {
    required JourneySettings base,
  });

  /// O que o servidor confirmou, para as outras telas abertas.
  Stream<JourneySettings> get changes;
}
