import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/insights/data/repositories/insights_repository_impl.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

const _weight = 'asset_weight:CNTA3:2027T1',
    _peak = 'below_peak:carteira:2027T1';

Letter _letter({
  List<LetterItem> items = const [
    LetterItem(findingId: _weight, text: 'CNTA3 é 31% da carteira.'),
  ],
  List<String> findingIds = const [_weight],
  String opening = 'Uma semana calma.',
  String closing = 'Até a próxima.',
}) => Letter(
  week: '2027-S01',
  weekStart: DateTime(2027, 1, 4),
  generatedAt: DateTime(2027, 1, 5),
  opening: opening,
  items: items,
  findingIds: findingIds,
  closing: closing,
);

final _finding = InsightDigestItem(
  id: _weight,
  kind: InsightKind.assetWeight,
  subject: 'CNTA3',
  metrics: const {InsightMetric.pct: 31, InsightMetric.limit: 25},
);

void main() {
  late FakeInsightsRepository api;
  setUp(() => api = FakeInsightsRepository(now: () => DateTime(2027, 1, 5)));

  Matcher refused(InsightRefusal refusal) =>
      isA<InsightFailure>().having((f) => f.refusal, 'recusa', refusal);

  group('carta', () {
    Future<Letter?> write({
      List<InsightDigestItem>? findings,
      JourneyDigest? journey,
    }) async => (await WriteLetter(api)(
      'dono',
      findings: findings ?? [_finding],
      journey: journey,
      playful: true,
    )).dataOrNull;

    test('sem achado nem Travessia, nada é pedido', () async {
      final result = await WriteLetter(api)(
        'dono',
        findings: const [],
        playful: false,
      );
      expect((result.isSuccess, result.dataOrNull), (true, null));
      expect(api.calls, isEmpty);
    });

    test('o item reprovado some, e os outros ficam', () async {
      api.newLetter = _letter(
        items: const [
          LetterItem(findingId: _weight, text: 'vale vender parte'),
          LetterItem(findingId: _weight, text: 'CNTA3 é 45% da carteira.'),
          LetterItem(findingId: _peak, text: 'Longe do topo.'),
          LetterItem(findingId: _weight, text: 'CNTA3 é 31% da carteira.'),
        ],
      );
      expect((await write())!.items.single.text, 'CNTA3 é 31% da carteira.');
      expect(api.sentPlayful, isTrue);
    });

    test('abertura, fecho ou todos os itens reprovados: sem carta', () async {
      for (final letter in [
        _letter(opening: r'Você ganhou R$ 10.'),
        _letter(closing: 'Mantenha tudo.'),
        _letter(opening: 'A carteira subiu 99%.'),
        _letter(
          items: const [LetterItem(findingId: _weight, text: 'Compre mais.')],
        ),
      ]) {
        api.newLetter = letter;
        final result = await WriteLetter(api)(
          'dono',
          findings: [_finding],
          playful: false,
        );
        expect(result.failureOrNull, refused(InsightRefusal.textRejected));
      }
    });

    test('só com a Travessia, a carta vem sem item e vale', () async {
      api.newLetter = _letter(
        opening: 'São 11 meses em sequência, a 40% do próximo degrau.',
        items: const [],
        findingIds: const [],
      );
      const journey = JourneyDigest(
        pins: [],
        playful: false,
        streakMonths: 11,
        nextStepPct: 40,
      );
      expect(await write(findings: const [], journey: journey), isNotNull);
      expect(api.sentJourney, journey);
    });

    test('a guardada de outro aparelho aparece com os números dela', () async {
      api
        ..letterStored = true
        ..newLetter = _letter(
          items: const [
            LetterItem(findingId: _peak, text: 'A carteira está 12% abaixo.'),
            LetterItem(findingId: 'x:y:2027T1', text: 'Não foi enviado.'),
          ],
          findingIds: const [_peak],
        );
      expect((await write())!.items.single.findingId, _peak);
    });

    test('no máximo oito achados por pedido', () async {
      api.newLetter = _letter();
      await write(findings: List.filled(10, _finding));
      expect(api.sentFindings, hasLength(8));
    });

    test('o arquivo só mostra carta que passa', () async {
      api.letters = [
        _letter(),
        _letter(opening: r'Foram R$ 10.'),
        _letter(
          items: const [
            LetterItem(findingId: _weight, text: 'Venda tudo.'),
            LetterItem(findingId: _weight, text: 'CNTA3 é 45%.'),
          ],
        ),
      ];
      final letters = (await LoadLetters(api)('dono')).dataOrNull!;
      expect(letters, hasLength(2));
      expect(letters.last.items.single.text, 'CNTA3 é 45%.');
    });
  });

  group('explicação', () {
    const question = Question.answered(
      QuestionId.concentration,
      facts: [
        QuestionFact('asset1Pct', 31, subject: 'CNTA3'),
        QuestionFact('balanceBrl', 45),
      ],
    );

    test('leva só os fatos fechados e confere contra eles', () async {
      api.explanation = 'CNTA3 tem 31% da carteira.';
      final explain = ExplainAnswer(api);
      final result = await explain('dono', question, revision: 7);
      expect(result.dataOrNull!.text, api.explanation);
      expect(api.sentFacts, {
        'topAssets': ['CNTA3'],
        'asset1Pct': 31,
      });
      // O fato que ficou no aparelho não autoriza o número.
      api.explanation = 'CNTA3 tem 45% da carteira.';
      expect(
        (await explain('dono', question, revision: 7)).failureOrNull,
        refused(InsightRefusal.textRejected),
      );
    });

    test('sem fato enviável, nada é pedido', () async {
      final result = await ExplainAnswer(api)(
        'dono',
        const Question.unanswered(
          QuestionId.incomeSources,
          QuestionGap.noIncome,
        ),
        revision: 7,
      );
      expect(result.failureOrNull, refused(InsightRefusal.noFacts));
      expect(api.calls, isEmpty);
    });
  });

  group('tese', () {
    test('gravar, editar, conflito, conferir e apagar', () async {
      final save = SaveThesis(api), check = CheckThesis(api);
      final first = await save('dono', ' cnta3 ', text: ' Paga bem. ');
      expect(
        (first.dataOrNull!.ticker, first.dataOrNull!.text),
        ('CNTA3', 'Paga bem.'),
      );
      expect(
        (await save('dono', 'CNTA3', text: 'Outra.')).failureOrNull,
        refused(InsightRefusal.staleVersion),
      );
      expect(
        (await save(
          'dono',
          'CNTA3',
          text: 'Outra.',
          baseVersion: 1,
        )).dataOrNull!.version,
        2,
      );
      expect(
        (await check('dono', 'CNTA3', force: true)).dataOrNull!.check!.status,
        ThesisStatus.noData,
      );
      expect(api.calls.last, 'checkThesis CNTA3 force');
      await DeleteThesis(api)('dono', 'CNTA3');
      expect((await LoadTheses(api)('dono')).dataOrNull, isEmpty);
      expect(
        (await check('dono', 'CNTA3')).failureOrNull,
        refused(InsightRefusal.noThesis),
      );
    });

    test('texto e código inválidos não saem do aparelho', () async {
      for (final text in ['', '  ', 'a' * 241, 'duas\nlinhas']) {
        expect(
          (await SaveThesis(api)('dono', 'CNTA3', text: text)).failureOrNull,
          refused(InsightRefusal.invalidText),
        );
      }
      for (final result in [
        await SaveThesis(api)('dono', ' ', text: 'x'),
        await DeleteThesis(api)('dono', ''),
        await CheckThesis(api)('dono', ''),
        await LoadEarningsNote(api)('dono', ''),
      ]) {
        expect(result.failureOrNull, refused(InsightRefusal.invalidTicker));
      }
      expect(api.calls, isEmpty);
    });

    test('o motivo reprovado some, e a situação fica', () async {
      Thesis thesis(String reason) => Thesis(
        ticker: 'CNTA3',
        text: 'Paga bem.',
        version: 1,
        updatedAt: DateTime(2027),
        check: ThesisCheck(
          status: ThesisStatus.broken,
          checkedAt: DateTime(2027),
          reason: reason,
          referencePeriod: '3T26',
        ),
      );
      for (final (reason, shown) in [
        ('A margem caiu de 20% para 15%.', 'A margem caiu de 20% para 15%.'),
        ('Reduza a posição.', null),
      ]) {
        api.theses['CNTA3'] = thesis(reason);
        final check = (await LoadTheses(api)('dono')).dataOrNull!.single.check!;
        expect(
          (check.status, check.reason, check.referencePeriod),
          (ThesisStatus.broken, shown, '3T26'),
        );
      }
    });
  });

  test('o balanço com um trecho reprovado não aparece', () async {
    EarningsNote note({String attention = 'O custo cresceu 8%.'}) =>
        EarningsNote(
          ticker: 'CNTA3',
          quarter: '3T26',
          generatedAt: DateTime(2027),
          headline: 'Lucro maior',
          changes: const ['Um', 'Dois', 'Três'],
          attention: attention,
        );
    final load = LoadEarningsNote(api);
    api.note = note();
    expect((await load('dono', 'cnta3')).dataOrNull, note());
    api.note = note(attention: r'O lucro foi de R$ 2 bi.');
    expect(
      (await load('dono', 'CNTA3')).failureOrNull,
      refused(InsightRefusal.textRejected),
    );
  });

  test('vistos: sem repetição e até 50 por pedido', () async {
    final result = await MarkFindingsSeen(api)('dono', [
      'a:b:0',
      for (var i = 0; i < 60; i++) 'a:b:$i',
    ]);
    expect(result.dataOrNull, hasLength(50));
    expect((await LoadSeenFindings(api)('dono')).dataOrNull, hasLength(50));
    expect(api.calls, ['markFindingsSeen', 'loadSeenFindings']);
  });

  test('a falha do repositório chega como veio', () async {
    final failure = api.failure = InsightFailure(InsightRefusal.dailyLimit);
    for (final result in [
      await LoadAiBudget(api)('dono'),
      await LoadLetters(api)('dono'),
      await WriteLetter(api)('dono', findings: [_finding], playful: false),
      await LoadTheses(api)('dono'),
      await CheckThesis(api)('dono', 'CNTA3'),
      await LoadEarningsNote(api)('dono', 'CNTA3'),
    ]) {
      expect(result.failureOrNull, failure);
    }
  });

  test('a injeção entrega o repositório e os onze casos de uso', () async {
    SharedPreferences.setMockInitialValues({});
    final getIt = GetIt.asNewInstance();
    getIt.allowReassignment = true;
    await getIt.init();
    getIt
      ..registerSingleton<FirebaseAuth>(_Auth())
      ..registerSingleton<Dio>(Dio());
    expect(getIt<InsightsRepository>(), isA<InsightsRepositoryImpl>());
    for (final useCase in [
      getIt<LoadAiBudget>(),
      getIt<LoadSeenFindings>(),
      getIt<MarkFindingsSeen>(),
      getIt<LoadLetters>(),
      getIt<WriteLetter>(),
      getIt<ExplainAnswer>(),
      getIt<LoadTheses>(),
      getIt<SaveThesis>(),
      getIt<DeleteThesis>(),
      getIt<CheckThesis>(),
      getIt<LoadEarningsNote>(),
    ]) {
      expect(useCase, isNotNull);
    }
  });
}
