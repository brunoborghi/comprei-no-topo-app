import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';

/// Repository contract for the IRPF Tax Center (`/api/v1/portfolio/tax-report*`).
abstract interface class TaxReportRepository {
  Future<Result<TaxReportEntity>> fetchReport({int? year});

  Future<Result<TaxReportEntity>> reconcileReport({
    required List<int> fileBytes,
  });

  Future<Result<TaxScenarioResultEntity>> simulateScenario(
    TaxScenarioRequestEntity request,
  );

  Future<Result<TaxReportEntity>> updateInputs({
    required int year,
    required int? revision,
    required TaxInputsEntity inputs,
  });
}

/// Service abstraction for generating the annual IRPF conference PDF guide.
abstract interface class TaxPdfGeneratorService {
  Future<Uint8List> generatePdf(TaxReportEntity report);
}

/// Platform file save/pick abstraction keeping `file_picker` outside `presentation/`.
abstract interface class TaxFileTransferService {
  Future<Result<void>> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  Future<Result<Uint8List?>> pickJsonFile({
    required int maxBytes,
    required String limitExceededMessage,
  });
}
