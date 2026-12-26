import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_models.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/services/tax_pdf_generator_service_impl.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';

class FakeTaxReportRepository implements TaxReportRepository {
  FakeTaxReportRepository({
    required this.onFetch,
    this.onReconcile,
    this.onSimulate,
    this.onUpdateInputs,
  });

  final Future<Result<TaxReportEntity>> Function(int? year) onFetch;
  final Future<Result<TaxReportEntity>> Function(List<int> fileBytes)?
  onReconcile;
  final Future<Result<TaxScenarioResultEntity>> Function(
    TaxScenarioRequestEntity request,
  )?
  onSimulate;
  final Future<Result<TaxReportEntity>> Function(
    int year,
    int? revision,
    TaxInputsEntity inputs,
  )?
  onUpdateInputs;

  @override
  Future<Result<TaxReportEntity>> fetchReport({int? year}) => onFetch(year);

  @override
  Future<Result<TaxReportEntity>> reconcileReport({
    required List<int> fileBytes,
  }) =>
      onReconcile?.call(fileBytes) ??
      Future.value(const Err(ServerFailure(message: 'Reconcile não mockado')));

  @override
  Future<Result<TaxScenarioResultEntity>> simulateScenario(
    TaxScenarioRequestEntity request,
  ) =>
      onSimulate?.call(request) ??
      Future.value(const Err(ServerFailure(message: 'Simulação não mockada')));

  @override
  Future<Result<TaxReportEntity>> updateInputs({
    required int year,
    required int? revision,
    required TaxInputsEntity inputs,
  }) =>
      onUpdateInputs?.call(year, revision, inputs) ??
      Future.value(const Err(ServerFailure(message: 'Update não mockado')));
}

class FakeTaxFileTransferService implements TaxFileTransferService {
  const FakeTaxFileTransferService();

  @override
  Future<Result<Uint8List?>> pickJsonFile({
    required int maxBytes,
    required String limitExceededMessage,
  }) async => const Success(null);

  @override
  Future<Result<void>> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async => const Success(null);
}

TaxReportCubit taxResponse() => TaxReportCubit(
  FakeTaxReportRepository(
    onFetch: (year) async => Success(
      TaxReportModel.fromJson({
        'year': year ?? 2025,
        'exercise': 2026,
        'years': [2025, 2024],
        'version': 'teste',
        'reconciliationTemplate': '{}',
        'notice': 'Revisão necessária',
        'sections': [
          for (final title in [
            'Renda variável',
            'Bens e Direitos',
            'Rendimentos',
          ])
            {
              'title': title,
              'empty': 'Sem vendas',
              'rows': title == 'Bens e Direitos'
                  ? [
                      {
                        'title': 'CDB A',
                        'detail': 'Conferir informe',
                        'copy': 'Referência enviada pela API',
                      },
                    ]
                  : <Object?>[],
              'csv': 'arquivo',
            },
        ],
      }),
    ),
  ),
  const TaxPdfGeneratorServiceImpl(),
  const FakeTaxFileTransferService(),
);
