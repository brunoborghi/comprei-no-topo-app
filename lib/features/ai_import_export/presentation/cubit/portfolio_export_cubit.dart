import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class PortfolioExportState extends Equatable {
  const PortfolioExportState({
    this.exporting,
    this.lastFormat,
    this.statusMessage,
    this.isError = false,
  });

  final ExportFormat? exporting;
  final ExportFormat? lastFormat;
  final String? statusMessage;
  final bool isError;

  @override
  List<Object?> get props => [exporting, lastFormat, statusMessage, isError];
}

@injectable
final class PortfolioExportCubit extends Cubit<PortfolioExportState> {
  PortfolioExportCubit(AiImportExportRepository repository)
    : _resolve = (() => repository),
      super(const PortfolioExportState());

  /// Resolves the repository only on the first export, so hosts that never
  /// export (and tests without DI) do not need the dependency at build time.
  PortfolioExportCubit.lazy(this._resolve)
    : super(const PortfolioExportState());

  final AiImportExportRepository Function() _resolve;

  Future<void> export({
    required PortfolioSnapshot snapshot,
    required ExportFormat format,
  }) async {
    if (state.exporting != null) return;
    emit(
      PortfolioExportState(
        exporting: format,
        lastFormat: format,
        statusMessage: null,
        isError: false,
      ),
    );
    try {
      final result = await _resolve().exportPortfolio(
        snapshot: snapshot,
        format: format,
      );
      if (isClosed) return;
      result.fold(
        onSuccess: (name) => emit(
          PortfolioExportState(
            exporting: null,
            lastFormat: format,
            statusMessage:
                'Arquivo preparado: $name. Confira os downloads ou o destino escolhido.',
            isError: false,
          ),
        ),
        onFailure: (failure) => emit(
          PortfolioExportState(
            exporting: null,
            lastFormat: format,
            statusMessage: failure.message,
            isError: failure.message != 'Exportação cancelada.',
          ),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        PortfolioExportState(
          exporting: null,
          lastFormat: format,
          statusMessage: 'Falha ao preparar o arquivo. Tente novamente.',
          isError: true,
        ),
      );
    }
  }
}
