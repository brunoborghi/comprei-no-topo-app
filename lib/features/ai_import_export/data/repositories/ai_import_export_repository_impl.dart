import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/cancellable_request.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/models/ai_import_models.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AiImportExportRepository)
class AiImportExportRepositoryImpl implements AiImportExportRepository {
  AiImportExportRepositoryImpl(this._dio, this._fileService);

  final Dio _dio;
  final LocalFileParserAndExporter _fileService;

  @override
  Future<Result<AiStatusEntity>> fetchAiStatus() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/ai/status');
      if (response.data == null) {
        return const Err(
          ServerFailure(message: 'Resposta vazia ao consultar status da IA.'),
        );
      }
      return Success(AiStatusModel.fromJson(response.data!).entity);
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e, isAiRoute: true));
    } catch (_) {
      return const Err(AiQuotaOrTimeoutFailure());
    }
  }

  static const _invalidAnalysis = ServerFailure(
    code: 'AI_INVALID_RESPONSE',
    message:
        'A IA retornou uma resposta incompleta ou inválida. Tente novamente.',
  );

  @override
  Future<Result<AiAssetAnalysisEntity>> analyzeAsset({
    required PortfolioAssetEntity asset,
    Map<String, dynamic>? valuation,
    CancellationSignal? cancellation,
    bool forceRefresh = false,
  }) async {
    final request = CancellableRequest(cancellation);
    try {
      final response = await _dio.post<Object?>(
        '/api/ai/analyze-asset',
        options: DioClientFactory.aiRequestOptions(),
        cancelToken: request.token,
        data: <String, dynamic>{
          'ticker': asset.ticker,
          'name': asset.name,
          'assetClass': asset.assetClass.label,
          'sector': asset.sector,
          'price': asset.currentPrice,
          'currency': asset.currency.code,
          'valuation': ?valuation,
          'forceRefresh': forceRefresh,
        },
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) return const Err(_invalidAnalysis);
      return Success(AiAssetAnalysisModel.fromJson(body).entity);
    } on FormatException {
      return const Err(_invalidAnalysis);
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e, isAiRoute: true));
    } finally {
      request.dispose();
    }
  }

  @override
  Future<Result<AiMarketBriefingEntity>> generateMarketBriefing({
    required List<String> portfolioTickers,
    required Map<String, double> allocationSummary,
    required List<String> headlines,
    required List<Map<String, dynamic>> focus,
    JourneyDigest? journey,
    CancellationSignal? cancellation,
    bool forceRefresh = false,
  }) async {
    final request = CancellableRequest(cancellation);
    try {
      final response = await _dio.post<Object?>(
        '/api/ai/market-briefing',
        options: DioClientFactory.aiRequestOptions(),
        cancelToken: request.token,
        data: <String, dynamic>{
          'portfolioTickers': portfolioTickers,
          'allocationSummary': allocationSummary,
          'headlines': headlines.take(8).toList(growable: false),
          'focus': focus,
          'journey': ?(journey == null ? null : journeyDigestJson(journey)),
          'forceRefresh': forceRefresh,
        },
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) return const Err(_invalidAnalysis);
      return Success(AiMarketBriefingModel.fromJson(body).entity);
    } on FormatException {
      return const Err(_invalidAnalysis);
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e, isAiRoute: true));
    } finally {
      request.dispose();
    }
  }

  @override
  Future<Result<ParsedFileOutcome>> parseLocalFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    try {
      return Success(_fileService.parse(fileName: fileName, bytes: bytes));
    } on FormatException catch (e) {
      return Err(ImportParseFailure(message: e.message));
    } catch (_) {
      return const Err(
        ImportParseFailure(
          message: 'Não foi possível ler o arquivo selecionado.',
        ),
      );
    }
  }

  @override
  Future<Result<ImportProposalEntity>> analyzeImportWithAi({
    required String fileName,
    required String fileType,
    CancellationSignal? cancellation,
    required List<ParsedSheetData> sheets,
  }) async {
    final request = CancellableRequest(cancellation);
    try {
      // Only the schema leaves the device. Restore names after mapping.
      final payloadSheets = sheets
          .take(8)
          .indexed
          .map((entry) {
            final (index, sheet) = entry;
            return <String, dynamic>{
              'sheetName': 'Planilha ${index + 1}',
              'headers': sheet.headers
                  .take(40)
                  .map((h) => h.trim())
                  .where(
                    (h) =>
                        h.isNotEmpty &&
                        h.length <= 80 &&
                        !RegExp(r'[@\x00-\x1f]|\d{5}').hasMatch(h),
                  )
                  .toList(),
              'rowCount': sheet.rows.length,
              'sampleRows': const <Object?>[],
            };
          })
          .toList(growable: false);

      final response = await _dio.post<Map<String, dynamic>>(
        '/api/ai/analyze-import',
        options: DioClientFactory.aiRequestOptions(),
        cancelToken: request.token,
        data: <String, dynamic>{
          'fileName': 'arquivo',
          'fileType': fileType,
          'sheets': payloadSheets,
        },
      );
      if (response.data == null) {
        return const Err(AiQuotaOrTimeoutFailure());
      }
      final data = response.data!;
      final proposal = data['proposal'] ?? data;
      for (final mapping in proposal['sheets'] as List) {
        final index = payloadSheets.indexWhere(
          (s) => s['sheetName'] == mapping['sheetName'],
        );
        if (index < 0) throw const FormatException('Aba desconhecida.');
        mapping['sheetName'] = sheets[index].sheetName;
      }
      return Success(ImportProposalModel.fromJson(data).entity);
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e, isAiRoute: true));
    } catch (_) {
      return const Err(AiQuotaOrTimeoutFailure());
    } finally {
      request.dispose();
    }
  }
}
