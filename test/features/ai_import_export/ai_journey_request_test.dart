import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/models/ai_import_models.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/ai_journey_note_check.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/briefing_fixture.dart';

void main() {
  late Dio dio;
  late Map<String, dynamic> sent, answer;
  setUp(() {
    answer = {'briefing': briefingJson()};
    dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            sent = request.data as Map<String, dynamic>;
            handler.resolve(
              Response(requestOptions: request, statusCode: 200, data: answer),
            );
          },
        ),
      );
  });
  tearDown(() => dio.close());

  Future<Result<AiMarketBriefingEntity>> load([JourneyDigest? journey]) =>
      AiImportExportRepositoryImpl(
        dio,
        LocalFileParserAndExporter(const PortfolioExportService()),
      ).generateMarketBriefing(
        portfolioTickers: const ['WEGE3'],
        allocationSummary: const {},
        headlines: const [],
        focus: const [],
        journey: journey,
      );

  test('sem resumo, o pedido é o de antes', () async {
    expect((await load()).dataOrNull?.journeyNote, isNull);
    expect(sent.keys, [
      'portfolioTickers',
      'allocationSummary',
      'headlines',
      'focus',
      'forceRefresh',
    ]);
  });

  test('o resumo segue o contrato e omite o que não se sabe', () async {
    await load(
      JourneyDigest(
        pins: [
          JourneyDigestPin(
            kind: 'topOvercome',
            date: DateTime.utc(2026, 12, 5),
            ticker: 'WEGE3',
            pct: 12.5,
            count: 7,
          ),
          JourneyDigestPin(kind: 'start', date: DateTime.utc(2026, 11, 20)),
        ],
        crossing: 2,
        nextStepPct: 87,
        playful: false,
      ),
    );
    expect(sent['journey'], {
      'pins': [
        {
          'kind': 'topOvercome',
          'date': '2026-12-05',
          'ticker': 'WEGE3',
          'pct': 12.5,
          'count': 7,
        },
        {'kind': 'start', 'date': '2026-11-20'},
      ],
      'crossing': 2,
      'nextStepPct': 87,
      'playful': false,
    });
  });

  test('a nota válida é lida, aparada', () async {
    answer = {'briefing': briefingJson(note: '  Onze meses em sequência. ')};
    expect((await load()).dataOrNull?.journeyNote, 'Onze meses em sequência.');
  });

  for (final (raw, issue) in [
    ('', AiJourneyNoteIssue.empty),
    (r'Já são R$ 1.200 guardados.', AiJourneyNoteIssue.money),
    ('compre mais', AiJourneyNoteIssue.advice),
    ('a' * 281, AiJourneyNoteIssue.tooLong),
    (42, AiJourneyNoteIssue.notText),
  ]) {
    test('a nota reprovada (${issue.name}) não invalida o boletim', () async {
      answer = {'briefing': briefingJson(note: raw)};
      final briefing = (await load()).dataOrNull;
      expect(briefing?.headline, 'Mercado');
      expect(briefing?.journeyNote, isNull);
      expect(AiMarketBriefingModel.fromJson(answer).noteIssue, issue);
    });
  }
}
