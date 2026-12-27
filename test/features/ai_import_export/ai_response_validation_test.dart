import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/models/ai_import_models.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const analysis = <String, dynamic>{
    'summary': 'Resumo',
    'strengths': ['Destaque'],
    'risks': ['Risco'],
    'valuationRead': 'Preço',
    'dividendRead': 'Provento',
    'verdictLabel': 'Síntese',
  };
  const briefing = <String, dynamic>{
    'summary': 'Resumo',
    'headline': 'Mercado',
    'sentiment': 'Volátil',
    'macroHighlights': ['IPCA'],
    'portfolioImpact': 'Impacto',
    'watchToday': ['Selic'],
    'generatedAt': '2026-12-26T15:00:00Z',
    'model': 'stub',
  };
  test(
    'IA mantém o formato plano válido e o aviso explícito de DRE insuficiente',
    () {
      final asset = AiAssetAnalysisModel.fromJson({
        ...analysis,
        'insufficientData': true,
      });
      expect(
        asset.entity.summary,
        'DRE insuficiente para análise histórica. Resumo',
      );
      expect(
        AiMarketBriefingModel.fromJson(briefing).entity.sentiment,
        'Volátil',
      );
      expect(
        () => AiAssetAnalysisModel.fromJson({...analysis, 'analysis': null}),
        throwsFormatException,
      );
      expect(
        () => AiAssetAnalysisModel.fromJson({
          'analysis': <String, Object?>{},
          'insufficientData': true,
        }),
        throwsFormatException,
      );
      expect(
        () => AiMarketBriefingModel.fromJson({
          ...briefing,
          'briefing': <Object?>[],
        }),
        throwsFormatException,
      );
    },
  );
  test('IA exige cada campo sem converter dados ausentes em texto', () {
    for (final key in analysis.keys) {
      expect(
        () => AiAssetAnalysisModel.fromJson({...analysis}..remove(key)),
        throwsFormatException,
        reason: key,
      );
    }
    for (final key in briefing.keys) {
      expect(
        () => AiMarketBriefingModel.fromJson({...briefing}..remove(key)),
        throwsFormatException,
        reason: key,
      );
    }
    for (final patch in [
      {'summary': '  '},
      {
        'strengths': [null],
      },
      {
        'risks': [3],
      },
      {'cached': 'false'},
    ]) {
      expect(
        () => AiAssetAnalysisModel.fromJson({...analysis, ...patch}),
        throwsFormatException,
      );
    }
    for (final patch in [
      {'sentiment': 'indefinido'},
      {
        'macroHighlights': [' '],
      },
      {'watchToday': 1},
      {'generatedAt': '?'},
    ]) {
      expect(
        () => AiMarketBriefingModel.fromJson({...briefing, ...patch}),
        throwsFormatException,
      );
    }
  });
  test(
    'IA distingue corpo inválido, 502 e cota ao repetir a consulta',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final repo = AiImportExportRepositoryImpl(
        dio,
        LocalFileParserAndExporter(const PortfolioExportService()),
      );
      final responses = [
        (200, null),
        (200, <Object?>[]),
        (502, {'error': 'Falha do provedor'}),
        (429, {'error': 'Limite'}),
        (200, briefing),
      ].iterator;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            responses.moveNext();
            final (status, body) = responses.current;
            final res = Response<Object?>(
              requestOptions: request,
              statusCode: status,
              data: body,
            );
            if (status == 200) {
              handler.resolve(res);
            } else {
              handler.reject(
                DioException.badResponse(
                  statusCode: status,
                  requestOptions: request,
                  response: res,
                ),
              );
            }
          },
        ),
      );
      Future<Result<AiMarketBriefingEntity>> load() =>
          repo.generateMarketBriefing(
            portfolioTickers: [],
            allocationSummary: {},
            headlines: [],
            focus: [],
          );
      for (var i = 0; i < 2; i++) {
        expect(
          (await load()).failureOrNull,
          isA<ServerFailure>().having(
            (f) => f.code,
            'code',
            'AI_INVALID_RESPONSE',
          ),
        );
      }
      expect(
        (await load()).failureOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 502),
      );
      expect((await load()).failureOrNull, isA<AiQuotaOrTimeoutFailure>());
      expect((await load()).dataOrNull?.summary, 'Resumo');
    },
  );

  for (final isAsset in [true, false]) {
    final target = isAsset ? 'ativo' : 'mercado';
    for (final scenario in ['completo', 'objeto vazio', 'conteúdo vazio']) {
      final invalid = scenario != 'completo';
      test('IA de $target com HTTP 200 e $scenario', () async {
        final dio = Dio();
        addTearDown(dio.close);
        final calls = <String>[];
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              calls.add(request.path);
              final content = invalid
                  ? <String, dynamic>{}
                  : <String, dynamic>{
                      'summary': 'Resumo sintético.',
                      if (isAsset) ...{
                        'strengths': ['Dado disponível'],
                        'risks': ['Amostra'],
                        'valuationRead': 'Teste',
                        'dividendRead': 'Teste',
                        'verdictLabel': 'Teste',
                      } else ...{
                        'headline': 'Resumo do dia',
                        'sentiment': 'Neutro',
                        'macroHighlights': ['Teste'],
                        'portfolioImpact': 'Teste',
                        'watchToday': ['Teste'],
                      },
                    };
              final metadata = {
                'generatedAt': '2026-12-26T15:00:00Z',
                'model': 'synthetic',
                'cached': false,
                'usedFallback': false,
              };
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: request,
                  statusCode: 200,
                  data: scenario == 'objeto vazio'
                      ? <String, dynamic>{}
                      : <String, dynamic>{
                          if (isAsset) ...{
                            'analysis': content,
                            ...metadata,
                            'insufficientData': false,
                          } else
                            'briefing': {...content, ...metadata},
                        },
                ),
              );
            },
          ),
        );
        final bloc = AiAnalystBloc(
          AiImportExportRepositoryImpl(
            dio,
            LocalFileParserAndExporter(const PortfolioExportService()),
          ),
        );
        addTearDown(bloc.close);
        final result = bloc.stream
            .map((s) => isAsset ? s.assetStatus : s.briefingStatus)
            .firstWhere(
              (s) => s == AiLoadStatus.ready || s == AiLoadStatus.failure,
            )
            .timeout(const Duration(seconds: 5));
        if (isAsset) {
          final date = DateTime.utc(2026, 12, 26);
          bloc.add(
            AiAssetAnalysisRequested(
              asset: PortfolioAssetEntity(
                id: 'test',
                ownerId: 'A',
                ticker: 'TEST3',
                name: 'Teste',
                assetClass: AssetClass.acoesBr,
                sector: 'Teste',
                currency: CurrencyCode.brl,
                quantity: 1,
                avgPrice: 10,
                currentPrice: 12,
                fxRate: 1,
                balanceBrl: 12,
                investedBrl: 10,
                createdAt: date,
                updatedAt: date,
              ),
            ),
          );
        } else {
          bloc.add(
            const AiMarketBriefingRequested(
              portfolioTickers: ['TEST3'],
              allocationSummary: {},
              headlines: [],
              focus: [],
            ),
          );
        }
        final actual = await result;
        expect(calls, [
          isAsset ? '/api/ai/analyze-asset' : '/api/ai/market-briefing',
        ]);
        expect(actual, invalid ? AiLoadStatus.failure : AiLoadStatus.ready);
        if (invalid) {
          expect(
            isAsset ? bloc.state.assetAnalysis : bloc.state.briefing,
            isNull,
          );
          final failure = isAsset
              ? bloc.state.assetError
              : bloc.state.briefingError;
          expect(failure, isA<ServerFailure>());
          expect(failure?.code, 'AI_INVALID_RESPONSE');
          expect(failure?.message, contains('inválida'));
        } else {
          expect(
            isAsset
                ? bloc.state.assetAnalysis?.summary
                : bloc.state.briefing?.summary,
            'Resumo sintético.',
          );
        }
      });
    }
  }
}
