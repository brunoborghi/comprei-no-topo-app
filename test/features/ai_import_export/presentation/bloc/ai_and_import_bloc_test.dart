import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/models/ai_import_models.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAiRepo extends Mock implements AiImportExportRepository {}

class _MockPortfolioRepo extends Mock implements PortfolioRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  final now = DateTime.utc(2026, 12, 18);

  group('OpenAPI AI Models Serialization', () {
    test('parses AiMarketBriefingModel with usedFallback=true metadata', () {
      final model = AiMarketBriefingModel.fromJson(const {
        'briefing': {
          'headline': 'Mercado acompanha Copom e bolsas globais',
          'summary': 'Dia de cautela moderada.',
          'sentiment': 'Cauteloso',
          'macroHighlights': ['Selic estável'],
          'portfolioImpact': 'Carteira defensiva bem posicionada.',
          'watchToday': ['Ata do Copom'],
          'generatedAt': '2026-12-18T12:00:00Z',
          'model': 'gemini-3.5-flash-lite',
          'usedFallback': true,
          'cached': false,
        },
      }).entity;

      expect(model.model, 'gemini-3.5-flash-lite');
      expect(model.usedFallback, isTrue);
      expect(model.sentiment, 'Cauteloso');
    });

    test('parses AiAssetAnalysisModel and ImportProposalModel', () {
      final analysis = AiAssetAnalysisModel.fromJson(const {
        'analysis': {
          'summary': 'Empresa sólida',
          'strengths': ['ROE elevado'],
          'risks': ['Câmbio'],
          'valuationRead': 'Justo',
          'dividendRead': 'Consistente',
          'verdictLabel': 'Qualidade Premium',
        },
        'model': 'gemini-4-hydrogen',
        'usedFallback': false,
        'cached': true,
        'generatedAt': '2026-12-18T12:00:00Z',
      }).entity;
      expect(analysis.verdictLabel, 'Qualidade Premium');
      expect(analysis.cached, isTrue);

      final proposal = ImportProposalModel.fromJson(const {
        'proposal': {
          'detectedSource': 'B3 CEI',
          'summary': '1 aba mapeada',
          'sheets': [
            {
              'sheetName': 'Negociacao',
              'category': 'transactions',
              'confidence': 'alta',
              'notes': 'OK',
              'currency': 'BRL',
              'defaultAssetClass': 'Ações BR',
              'defaultTransactionType': 'Compra',
              'columnMap': {'ticker': 'Codigo', 'totalBrl': 'Valor'},
            },
          ],
        },
        'model': 'gemini-4-hydrogen',
        'usedFallback': false,
        'generatedAt': '2026-12-18T12:00:00Z',
      }).entity;
      expect(proposal.sheets.single.columnMap['ticker'], 'Codigo');
    });
  });

  group('AiAnalystBloc', () {
    late _MockAiRepo aiRepo;

    setUp(() {
      aiRepo = _MockAiRepo();
    });

    test('troca de conta descarta briefing ainda em geração e cancela requisição', () async {
      final pending = Completer<void>();
      Future<void>? capturedCancelled;
      var cancelledTriggered = false;
      when(
        () => aiRepo.generateMarketBriefing(
          portfolioTickers: any(named: 'portfolioTickers'),
          allocationSummary: any(named: 'allocationSummary'),
          headlines: any(named: 'headlines'),
          focus: any(named: 'focus'),
          forceRefresh: any(named: 'forceRefresh'),
          cancelled: any(named: 'cancelled'),
        ),
      ).thenAnswer((invocation) async {
        capturedCancelled =
            invocation.namedArguments[#cancelled] as Future<void>?;
        if (capturedCancelled != null) {
          unawaited(capturedCancelled!.then((_) => cancelledTriggered = true));
        }
        await pending.future;
        return Success(
          AiMarketBriefingEntity(
            headline: 'Resumo rápido',
            summary: 'Failover bem-sucedido.',
            sentiment: 'Neutro',
            macroHighlights: const ['IPCA'],
            portfolioImpact: 'Neutro',
            watchToday: const ['Copom'],
            generatedAt: now,
            model: 'gemini-3.5-flash-lite',
            usedFallback: true,
            cached: false,
          ),
        );
      });

      final previous = AiAnalystBloc(aiRepo);
      final next = AiAnalystBloc(aiRepo);
      final results = <AiAnalystState>[];
      previous.stream.listen(results.add);
      previous.add(
        const AiMarketBriefingRequested(
          portfolioTickers: ['AAA3'],
          allocationSummary: {'A': 90},
          headlines: ['A'],
          focus: [],
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(previous.state.briefingStatus, AiLoadStatus.loading);
      final closing = previous.close();
      pending.complete();
      await closing;
      expect(capturedCancelled, isNotNull);
      expect(cancelledTriggered, isTrue);
      expect(results.every((s) => s.briefing == null), isTrue);
      expect(next.state.briefing, isNull);
      await next.close();
    });

    blocTest<AiAnalystBloc, AiAnalystState>(
      'emits ready briefing with fallback model metadata on failover response',
      build: () {
        when(
          () => aiRepo.generateMarketBriefing(
            portfolioTickers: any(named: 'portfolioTickers'),
            allocationSummary: any(named: 'allocationSummary'),
            headlines: any(named: 'headlines'),
            focus: any(named: 'focus'),
            forceRefresh: any(named: 'forceRefresh'),
            cancelled: any(named: 'cancelled'),
          ),
        ).thenAnswer(
          (_) async => Success(
            AiMarketBriefingEntity(
              headline: 'Resumo rápido',
              summary: 'Failover bem-sucedido.',
              sentiment: 'Neutro',
              macroHighlights: const ['IPCA'],
              portfolioImpact: 'Neutro',
              watchToday: const ['Copom'],
              generatedAt: now,
              model: 'gemini-3.5-flash-lite',
              usedFallback: true,
              cached: false,
            ),
          ),
        );
        return AiAnalystBloc(aiRepo);
      },
      act: (bloc) => bloc.add(
        const AiMarketBriefingRequested(
          portfolioTickers: ['ITUB4'],
          allocationSummary: {'Ações BR': 50},
          headlines: ['Manchete'],
          focus: [],
        ),
      ),
      expect: () => [
        isA<AiAnalystState>().having(
          (s) => s.briefingStatus,
          'status',
          AiLoadStatus.loading,
        ),
        isA<AiAnalystState>()
            .having((s) => s.briefingStatus, 'status', AiLoadStatus.ready)
            .having((s) => s.briefing?.usedFallback, 'usedFallback', isTrue),
      ],
    );

    blocTest<AiAnalystBloc, AiAnalystState>(
      'emits failure with retryable error on AiQuotaOrTimeoutFailure',
      build: () {
        when(
          () => aiRepo.generateMarketBriefing(
            portfolioTickers: any(named: 'portfolioTickers'),
            allocationSummary: any(named: 'allocationSummary'),
            headlines: any(named: 'headlines'),
            focus: any(named: 'focus'),
            forceRefresh: any(named: 'forceRefresh'),
            cancelled: any(named: 'cancelled'),
          ),
        ).thenAnswer((_) async => const Err(AiQuotaOrTimeoutFailure()));
        return AiAnalystBloc(aiRepo);
      },
      act: (bloc) => bloc.add(
        const AiMarketBriefingRequested(
          portfolioTickers: ['ITUB4'],
          allocationSummary: {},
          headlines: [],
          focus: [],
        ),
      ),
      expect: () => [
        isA<AiAnalystState>().having(
          (s) => s.briefingStatus,
          'status',
          AiLoadStatus.loading,
        ),
        isA<AiAnalystState>()
            .having((s) => s.briefingStatus, 'status', AiLoadStatus.failure)
            .having((s) => s.briefingError, 'error', isNotNull),
      ],
    );
  });

  group('SmartImportBloc', () {
    late _MockAiRepo aiRepo;
    late _MockPortfolioRepo portfolioRepo;

    setUp(() {
      aiRepo = _MockAiRepo();
      portfolioRepo = _MockPortfolioRepo();
    });

    blocTest<SmartImportBloc, SmartImportState>(
      'offers explicit local fallback when AI mapping fails on external CSV',
      build: () {
        final sheets = [
          const ParsedSheetData(
            sheetName: 'extrato.csv',
            headers: ['Data', 'Tipo', 'Ticker', 'Total'],
            rows: [
              {
                'Data': '2026-10-10',
                'Tipo': 'Compra',
                'Ticker': 'WEGE3',
                'Total': '1500,00',
              },
            ],
          ),
        ];

        when(
          () => aiRepo.parseLocalFile(
            fileName: 'extrato.csv',
            bytes: any(named: 'bytes'),
          ),
        ).thenAnswer(
          (_) async => Success(
            ParsedFileOutcome(
              fileName: 'extrato.csv',
              fileType: 'csv',
              sheets: sheets,
            ),
          ),
        );

        when(
          () => aiRepo.analyzeImportWithAi(
            fileName: 'extrato.csv',
            fileType: 'csv',
            sheets: sheets,
            cancelled: any(named: 'cancelled'),
          ),
        ).thenAnswer((_) async => const Err(AiQuotaOrTimeoutFailure()));

        return SmartImportBloc(
          aiRepo,
          const ImportDeduplicationService(),
          RecordTransactionUseCase(
            portfolioRepo,
            const PortfolioValuationService(),
            const CustomCurveEngine(),
          ),
        );
      },
      act: (bloc) async {
        bloc.add(
          SmartImportFileSelected(
            fileName: 'extrato.csv',
            bytes: Uint8List(4),
            existingSnapshot: const PortfolioSnapshot(),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          const SmartImportFallbackLocalRequested(
            existingSnapshot: PortfolioSnapshot(),
          ),
        );
      },
      expect: () => [
        isA<SmartImportReadingFile>(),
        isA<SmartImportAnalyzingWithAi>(),
        isA<SmartImportAiFailed>(),
        isA<SmartImportReviewingProposal>()
            .having((s) => s.usedFallback, 'usedFallback', isTrue)
            .having((s) => s.rows.length, 'rows.length', 1)
            .having((s) => s.rows.first.ticker, 'ticker', 'WEGE3'),
      ],
    );
  });
}
