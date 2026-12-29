import 'dart:async';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/device_transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAiImportExportRepository extends Mock
    implements AiImportExportRepository {}

class _MockRecordTransactionUseCase extends Mock
    implements RecordTransactionUseCase {}

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(const ImportWindow('stub', 1, 0, 0, []));
  });

  const registry = ImportPresetRegistry();

  group('Investidor10PresetDetector & ImportPresetRegistry', () {
    test('Amortização do Investidor10 espera a decisão da pessoa', () {
      const sheet = ParsedSheetData(
        sheetName: 'carteira_investidor10_movimentacoes.csv',
        headers: [
          'id_movimentacao',
          'data',
          'ticker',
          'nome_ativo',
          'classe_ativo',
          'tipo_operacao',
          'efeito_na_quantidade',
          'quantidade',
          'preco_unitario',
          'valor_total',
          'moeda',
        ],
        rows: [
          {
            'id_movimentacao': '90',
            'data': '2026-09-10',
            'ticker': 'CDB-TESTE',
            'nome_ativo': 'CDB de teste',
            'classe_ativo': 'Renda Fixa',
            'tipo_operacao': 'Amortização',
            'efeito_na_quantidade': '',
            'quantidade': '0',
            'preco_unitario': '0',
            'valor_total': '400.00',
            'moeda': 'BRL',
          },
        ],
      );
      final match = registry.tryDetect(
        sheets: const [sheet],
        existingSnapshot: const PortfolioSnapshot(),
      );
      final row = (match as PresetMatched).rows.single;
      expect(row.type, TransactionType.amortizacao);
      expect(row.action, ImportRowAction.revisar);
      expect(row.reason, contains('contrato'));
    });

    test('detects Investidor10 movements with BOM, USD, Conversão, Split and CDI curve', () {
      const sheet = ParsedSheetData(
        sheetName: 'carteira_investidor10_movimentacoes.csv',
        headers: [
          '\uFEFFid_movimentacao',
          'data',
          'ticker',
          'nome_ativo',
          'classe_ativo',
          'tipo_operacao',
          'efeito_na_quantidade',
          'quantidade',
          'preco_unitario',
          'valor_total',
          'moeda',
          'corretora_ou_fonte',
          'fator_evento',
          'fator_multiplicador',
          'vencimento',
          'observacoes',
        ],
        rows: [
          {
            '\uFEFFid_movimentacao': '8',
            'data': '2020-04-01',
            'ticker': 'GOLL4',
            'nome_ativo': 'GOLL4',
            'classe_ativo': 'Ações BR',
            'tipo_operacao': 'Compra',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '200',
            'preco_unitario': '10.01',
            'valor_total': '2002.00',
            'moeda': 'BRL',
            'corretora_ou_fonte': 'B3',
          },
          {
            '\uFEFFid_movimentacao': '11',
            'data': '2020-04-01',
            'ticker': 'GOLL4',
            'nome_ativo': 'GOLL4',
            'classe_ativo': 'Ações BR',
            'tipo_operacao': 'Compra',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '200',
            'preco_unitario': '10.01',
            'valor_total': '2002.00',
            'moeda': 'BRL',
            'corretora_ou_fonte': 'B3',
          },
          {
            '\uFEFFid_movimentacao': '50',
            'data': '2024-06-10',
            'ticker': 'NVDA',
            'nome_ativo': 'NVDA',
            'classe_ativo': 'Stocks EUA',
            'tipo_operacao': 'Compra',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '2.3456',
            'preco_unitario': '120.50',
            'valor_total': '282.64',
            'moeda': 'USD',
            'corretora_ou_fonte': 'Manual',
          },
          {
            '\uFEFFid_movimentacao': '51',
            'data': '2024-07-01',
            'ticker': 'OLDT3',
            'nome_ativo': 'OLDT3',
            'classe_ativo': 'Ações BR',
            'tipo_operacao': 'Conversão',
            'efeito_na_quantidade': 'Saída',
            'quantidade': '100',
            'preco_unitario': '15.00',
            'valor_total': '1500.00',
            'moeda': 'BRL',
            'corretora_ou_fonte': 'Conversão',
          },
          {
            '\uFEFFid_movimentacao': '52',
            'data': '2024-07-01',
            'ticker': 'NEWT3',
            'nome_ativo': 'NEWT3',
            'classe_ativo': 'Ações BR',
            'tipo_operacao': 'Conversão',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '100',
            'preco_unitario': '15.00',
            'valor_total': '1500.00',
            'moeda': 'BRL',
            'corretora_ou_fonte': 'Conversão',
          },
          {
            '\uFEFFid_movimentacao': '60',
            'data': '2025-01-10',
            'ticker': 'BPAC11',
            'nome_ativo': 'BPAC11',
            'classe_ativo': 'Ações BR',
            'tipo_operacao': 'Desdobramento',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '20',
            'preco_unitario': '0',
            'valor_total': '0',
            'moeda': 'BRL',
            'fator_evento': 'De 1 para 3',
            'fator_multiplicador': '3',
          },
          {
            '\uFEFFid_movimentacao': '70',
            'data': '2025-02-01',
            'ticker': 'RDB-NU-CLT',
            'nome_ativo': 'RDB Nubank 120% CDI',
            'classe_ativo': 'Renda Fixa',
            'tipo_operacao': 'Compra',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '5500',
            'preco_unitario': '1',
            'valor_total': '5500',
            'moeda': 'BRL',
          },
          {
            '\uFEFFid_movimentacao': '80',
            'data': '2025-03-01',
            'ticker': 'TESOURO-IPCA45',
            'nome_ativo': 'Tesouro IPCA+ 2045',
            'classe_ativo': 'Tesouro Direto',
            'tipo_operacao': 'Compra',
            'efeito_na_quantidade': 'Entrada',
            'quantidade': '1.25',
            'preco_unitario': '1100.00',
            'valor_total': '1375.00',
            'moeda': 'BRL',
            'vencimento': '2045-05-15',
          },
        ],
      );

      final outcome = registry.tryDetect(
        sheets: const [sheet],
        existingSnapshot: const PortfolioSnapshot(),
      );

      expect(outcome, isA<PresetMatched>());
      final rows = (outcome! as PresetMatched).rows;
      expect(rows, hasLength(8));

      // Identical same-day orders both kept as novo with distinct externalId
      expect(rows[0].externalId, 'inv10:8');
      expect(rows[1].externalId, 'inv10:11');
      expect(rows[0].matchStatus, ImportMatchStatus.novo);
      expect(rows[1].matchStatus, ImportMatchStatus.novo);

      // USD Stock with full fractional precision
      expect(rows[2].currency, CurrencyCode.usd);
      expect(rows[2].reason, contains('Total em USD'));
      expect(rows[2].assetClass, AssetClass.stocksEua);
      expect(rows[2].quantity, closeTo(2.3456, 1e-6));

      // Conversão Saída -> Venda, Entrada -> Compra
      expect(rows[3].type, TransactionType.venda);
      expect(rows[4].type, TransactionType.compra);
      for (final row in rows.skip(3).take(2)) {
        final tx = row.copyWith().toImportTransaction(
          'test',
          DateTime.utc(2026),
        );
        expect(tx.group.label, 'Conversão');
        expect(
          TransactionGroup.fromContract(tx.group.label),
          TransactionGroup.conversao,
        );
      }
      expect(rows[0].importGroup, TransactionGroup.negociacao);

      // Desdobramento with totalBrl == 0 and eventFactor == 3
      expect(rows[5].type, TransactionType.desdobramento);
      expect(rows[5].totalBrl, 0.0);
      expect(rows[5].eventFactor, 3.0);

      // Renda Fixa CDI curve extraction
      expect(rows[6].assetClass, AssetClass.rendaFixa);
      expect(rows[6].yieldCurve?.curveType, YieldCurveType.pctCdi);
      expect(rows[6].yieldCurve?.rateValue, 120.0);

      // Tesouro Direto normalized to Tesouro with vencimento preserved
      expect(rows[7].assetClass, AssetClass.tesouro);
      expect(rows[7].notes, contains('2045-05-15'));
    });

    test('filters only tipo_registro == movimentacao in completa export', () {
      const sheet = ParsedSheetData(
        sheetName: 'carteira_investidor10_completa.csv',
        headers: [
          'tipo_registro',
          'id_movimentacao',
          'data',
          'ticker',
          'classe_ativo',
          'tipo_operacao',
          'quantidade',
          'preco_unitario',
          'valor_total',
          'moeda',
        ],
        rows: [
          {
            'tipo_registro': 'posicao',
            'ticker': 'ITUB4',
            'classe_ativo': 'Ações BR',
            'quantidade': '100',
          },
          {
            'tipo_registro': 'provento',
            'ticker': 'ITUB4',
            'classe_ativo': 'Ações BR',
            'valor_total': '50.00',
          },
          {
            'tipo_registro': 'movimentacao',
            'id_movimentacao': '1',
            'data': '2025-01-10',
            'ticker': 'ITUB4',
            'classe_ativo': 'Ações BR',
            'tipo_operacao': 'Compra',
            'quantidade': '100',
            'preco_unitario': '30.00',
            'valor_total': '3000.00',
            'moeda': 'BRL',
          },
        ],
      );

      final outcome = registry.tryDetect(
        sheets: const [sheet],
        existingSnapshot: const PortfolioSnapshot(),
      );

      expect(outcome, isA<PresetMatched>());
      final rows = (outcome! as PresetMatched).rows;
      expect(rows, hasLength(1));
      expect(rows.first.ticker, 'ITUB4');
      expect(rows.first.externalId, 'inv10:1');
    });

    test(
      'rejects positions-only and dividends-only CSVs (Movimentações-Only)',
      () {
        const positionsSheet = ParsedSheetData(
          sheetName: 'carteira_investidor10_posicoes.csv',
          headers: [
            'ticker',
            'nome_ativo',
            'preco_medio',
            'saldo_brl',
            'sinal_compra',
          ],
          rows: [
            {'ticker': 'PETR4', 'preco_medio': '35.00', 'saldo_brl': '3500.00'},
          ],
        );
        const dividendsSheet = ParsedSheetData(
          sheetName: 'carteira_investidor10_proventos.csv',
          headers: ['ticker', 'data_com', 'data_pagamento', 'valor_liquido'],
          rows: [
            {
              'ticker': 'PETR4',
              'data_com': '2026-01-10',
              'data_pagamento': '2026-02-10',
              'valor_liquido': '42.00',
            },
          ],
        );

        expect(
          registry.tryDetect(
            sheets: const [positionsSheet],
            existingSnapshot: const PortfolioSnapshot(),
          ),
          isA<PresetRejectedFile>(),
        );
        expect(
          registry.tryDetect(
            sheets: const [dividendsSheet],
            existingSnapshot: const PortfolioSnapshot(),
          ),
          isA<PresetRejectedFile>(),
        );
      },
    );

    test(
      'returns null for generic broker CSV so universal AI fallback runs',
      () {
        const genericSheet = ParsedSheetData(
          sheetName: 'extrato_corretora_x.csv',
          headers: ['Data Negocio', 'Papel', 'C/V', 'Qtd', 'Preco', 'Total'],
          rows: [
            {
              'Data Negocio': '10/01/2026',
              'Papel': 'WEGE3',
              'C/V': 'C',
              'Qtd': '10',
              'Preco': '50,00',
              'Total': '500,00',
            },
          ],
        );

        final outcome = registry.tryDetect(
          sheets: const [genericSheet],
          existingSnapshot: const PortfolioSnapshot(),
        );

        expect(outcome, isNull);
      },
    );
  });

  group('SmartImportBloc chunked batch commit', () {
    for (final (label, progress, expected)
        in <(String, Result<ImportCheckpoint?>, SmartImportState)>[
          (
            'falha de consulta',
            const Err(ServerFailure(message: 'detalhe interno')),
            const SmartImportError.fromFailure(
              NetworkFailure(
                message: 'Não foi possível consultar a importação. Nada foi enviado.',
              ),
            ),
          ),
          (
            'lote já concluído',
            const Success(ImportCheckpoint(400, 399, 1, 2)),
            const SmartImportCompleted(importedCount: 399, ignoredCount: 1),
          ),
          (
            'revisão alterada',
            const Success(ImportCheckpoint(450, 400, 0, 2)),
            SmartImportError(
              'Carteira alterada. 400 confirmados e 50 não enviados. Confira o extrato antes de continuar.',
              refresh: true,
            ),
          ),
        ]) {
      test('$label impede a prévia e o envio de novos lotes', () async {
        final preview = _MockAiImportExportRepository();
        final portfolio = _MockPortfolioRepository();
        when(
          () => portfolio.importProgress(
            'A',
            any(),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => progress);
        final bloc = SmartImportBloc(
          preview,
          const ImportDeduplicationService(),
          _MockRecordTransactionUseCase(),
          portfolio,
          PortfolioCommandCoordinator(),
          DeviceTransferFiles(),
        );
        addTearDown(bloc.close);
        bloc.add(
          SmartImportFileSelected(
            fileName: 'sample.csv',
            bytes: Uint8List(0),
            ownerId: 'A',
            existingSnapshot: const PortfolioSnapshot(revision: 1),
          ),
        );
        await expectLater(
          bloc.stream,
          emitsInOrder([isA<SmartImportReadingFile>(), expected]),
        );
        verifyZeroInteractions(preview);
        verify(
          () => portfolio.importProgress(
            'A',
            any(),
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
        verifyNoMoreInteractions(portfolio);
      });
    }

    test('cancelamento descarta erro tardio da leitura', () async {
      final repo = _MockAiImportExportRepository();
      final pending = Completer<Result<ParsedFileOutcome>>();
      when(
        () => repo.parseLocalFile(
          fileName: any(named: 'fileName'),
          bytes: any(named: 'bytes'),
        ),
      ).thenAnswer((_) => pending.future);
      final bloc = SmartImportBloc(
        repo,
        const ImportDeduplicationService(),
        _MockRecordTransactionUseCase(),
        _MockPortfolioRepository(),
        PortfolioCommandCoordinator(),
        DeviceTransferFiles(),
      );
      bloc.add(
        SmartImportFileSelected(
          fileName: 'cancelado.csv',
          bytes: Uint8List(0),
          existingSnapshot: const PortfolioSnapshot(),
        ),
      );
      await bloc.stream.firstWhere((s) => s is SmartImportReadingFile);
      bloc.add(const SmartImportReset());
      await bloc.stream.firstWhere((s) => s is SmartImportIdle);
      pending.complete(const Err(ServerFailure(message: 'erro tardio')));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<SmartImportIdle>());
      await bloc.close();
    });
    for (final mode in ['fail', 'success', 'resume', 'stop']) {
      final fail = mode == 'fail';
      final resume = mode == 'resume';
      final stop = mode == 'stop';
      final snapshot = PortfolioSnapshot(
        revision: resume ? 2 : 0,
        importEpoch: resume ? 0 : 7,
      );
      test(
        '$mode splits 850 rows (including zero-cost split) into 3 API batch chunks',
        () async {
          final aiRepo = _MockAiImportExportRepository();
          final recordUc = _MockRecordTransactionUseCase();
          final portfolioRepo = _MockPortfolioRepository();

          final rows = List.generate(850, (i) {
            if (i == 849) {
              return {
                'id_movimentacao': '${i + 1}',
                'data': '2025-06-01',
                'ticker': 'BPAC11',
                'classe_ativo': 'Ações BR',
                'tipo_operacao': 'Desdobramento',
                'efeito_na_quantidade': 'Entrada',
                'quantidade': '10',
                'preco_unitario': '0',
                'valor_total': '0',
                'moeda': 'BRL',
                'fator_multiplicador': '2',
              };
            }
            return {
              'id_movimentacao': '${i + 1}',
              'data': '2025-01-10',
              'ticker': 'ITUB4',
              'classe_ativo': 'Ações BR',
              'tipo_operacao': 'Compra',
              'efeito_na_quantidade': 'Entrada',
              'quantidade': '1',
              'preco_unitario': '30.00',
              'valor_total': '30.00',
              'moeda': 'BRL',
            };
          });

          when(
            () => aiRepo.parseLocalFile(
              fileName: any(named: 'fileName'),
              bytes: any(named: 'bytes'),
            ),
          ).thenAnswer(
            (_) async => Success(
              ParsedFileOutcome(
                fileName: 'mov.csv',
                fileType: 'csv',
                sheets: [
                  ParsedSheetData(
                    sheetName: 'mov.csv',
                    headers: const [
                      'id_movimentacao',
                      'data',
                      'ticker',
                      'classe_ativo',
                      'tipo_operacao',
                      'efeito_na_quantidade',
                      'quantidade',
                      'preco_unitario',
                      'valor_total',
                      'moeda',
                      'fator_multiplicador',
                    ],
                    rows: rows,
                  ),
                ],
              ),
            ),
          );

          final chunkSizes = <int>[];
          final queue = PortfolioCommandCoordinator();
          final history = <String>[];
          Future<void>? waiting;
          late final SmartImportBloc bloc;
          when(
            () => portfolioRepo.importProgress(
              'uid-1',
              any(),
              cancellation: any(named: 'cancellation'),
            ),
          ).thenAnswer(
            (_) async =>
                Success(resume ? const ImportCheckpoint(850, 800, 0, 2) : null),
          );
          when(
            () => portfolioRepo.importTransactionsBatch(
              window: any(named: 'window'),
              ownerId: any(named: 'ownerId'),
              isAuthenticated: any(named: 'isAuthenticated'),
              transactions: any(named: 'transactions'),
            ),
          ).thenAnswer((inv) async {
            final txs =
                inv.namedArguments[#transactions]
                    as List<PortfolioTransactionEntity>;
            final window = inv.namedArguments[#window] as ImportWindow;
            expect(window.index, resume ? 2 : chunkSizes.length);
            expect(window.revision, window.index);
            expect(window.total, 850);
            expect(window.id.startsWith('r7_'), !resume);
            chunkSizes.add(txs.length);
            history.add('lote ${window.index}');
            waiting ??= queue.run('uid-1', () async {
              history.add('próximo comando');
            });
            await Future<void>.delayed(Duration.zero);
            expect(history, isNot(contains('próximo comando')));
            if (stop) {
              bloc.add(const SmartImportStopRequested());
              await Future<void>.delayed(Duration.zero);
            }
            if (fail && chunkSizes.length == 2) {
              return const Err(ServerFailure(message: 'erro sintético'));
            }
            return Success(
              PortfolioBatchImportResultEntity(
                importedCount: txs.length,
                skippedDuplicatesCount: 0,
                consolidatedAssetsCount: 2,
              ),
            );
          });

          bloc = SmartImportBloc(
            aiRepo,
            const ImportDeduplicationService(),
            recordUc,
            portfolioRepo,
            queue,
            DeviceTransferFiles(),
          );

          bloc.add(
            SmartImportFileSelected(
              fileName: 'mov.csv',
              ownerId: 'uid-1',
              bytes: Uint8List(0),
              existingSnapshot: snapshot,
            ),
          );

          await expectLater(
            bloc.stream,
            emitsThrough(isA<SmartImportReviewingProposal>()),
          );

          bloc.add(
            SmartImportCommitRequested(
              ownerId: 'uid-1',
              isAuthenticated: true,
              currentSnapshot: snapshot,
            ),
          );

          await expectLater(
            bloc.stream,
            emitsThrough(
              stop
                  ? isA<SmartImportError>().having(
                      (e) => e.message,
                      'stop',
                      contains('450 não enviados'),
                    )
                  : fail
                  ? isA<SmartImportError>()
                        .having((e) => e.refresh, 'refresh', true)
                        .having(
                          (e) => e.message,
                          'message',
                          contains('parte 2 de 3. Antes dela, 400'),
                        )
                  : const SmartImportCompleted(
                      importedCount: 850,
                      ignoredCount: 0,
                    ),
            ),
          );

          await waiting;
          expect(history.last, 'próximo comando');
          expect(
            chunkSizes,
            stop
                ? [400]
                : resume
                ? [50]
                : fail
                ? [400, 400]
                : [400, 400, 50],
          );
          verifyNever(
            () => aiRepo.analyzeImportWithAi(
              cancellation: any(named: 'cancellation'),
              fileName: any(named: 'fileName'),
              fileType: any(named: 'fileType'),
              sheets: any(named: 'sheets'),
            ),
          );
          await bloc.close();
        },
      );
    }
  });
}
