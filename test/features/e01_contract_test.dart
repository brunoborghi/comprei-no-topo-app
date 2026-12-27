import 'dart:convert';
import 'dart:io';

import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/benchmark_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tax_response.dart';

void main() {
  group('E01 · corpo v1 gerado pela API', () {
    Map<String, dynamic> fixture(String name) =>
        jsonDecode(File('test/fixtures/e01/$name.json').readAsStringSync())
            as Map<String, dynamic>;

    Dio client(Map<String, dynamic> routes) {
      final dio = Dio();
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(routes.containsKey(request.path), isTrue);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: routes[request.path] as Map<String, dynamic>,
              ),
            );
          },
        ),
      );
      return dio;
    }

    test(
      'E07 · relatório parcial e modelo da API usam a mesma revisão',
      () async {
        final payload = const bool.fromEnvironment('ACCEPTANCE_23')
            ? jsonDecode(File('build/financial.json').readAsStringSync())
                  as Map<String, dynamic>
            : fixture('financial');
        final bloc = taxBloc((request) async {
          expect(request.path, '/api/v1/portfolio/tax-report');
          expect(request.queryParameters['year'], 2026);
          return payload['tax'] as TaxData;
        });
        addTearDown(bloc.close);
        final state = await requestTax(
          bloc,
          const TaxReportRequested(year: 2026, revision: 19),
        );
        final report = state.report!;
        expect(report.asOf, DateTime.utc(2026, 3, 12));
        expect(report.exercise, 2027);
        expect(report.fields['calendar'], hasLength(3));
        final template = jsonDecode(
          report.fields['reconciliationTemplate'] as String,
        );
        expect(template['revision'], report.revision);
        expect(template['year'], report.year);
      },
      tags: 'integration',
    );

    test('retornos preservam percentuais, moeda, zero e mês ausente', () async {
      final dio = client({
        '/api/v1/portfolio/benchmarks': fixture('financial')['benchmarks'],
      });
      final history = await BenchmarkApi(dio).load('synthetic');
      expect(history['^BVSP']!.currency, 'BRL');
      expect(history['^BVSP']!.returnsPct, {'2025-01': -1.25, '2025-02': 0.0});
      expect(history['IFIX']!.returnsPct, isEmpty);
    }, tags: 'integration');

    test(
      'E06 · a abertura autenticada inclui a evidência sem outra rota',
      () async {
        SharedPreferences.setMockInitialValues({});
        Map<String, dynamic> sample(String file) =>
            const bool.fromEnvironment('ACCEPTANCE_23')
            ? jsonDecode(File('build/$file.json').readAsStringSync())
                  as Map<String, dynamic>
            : fixture(file);
        final book = sample('23-http')['snapshot'] as Map<String, dynamic>;
        final evidence = sample('financial')['evidence'];
        final dio = client({
          '/api/v1/portfolio': {...book, 'incomeEvidence': evidence},
        });
        final portfolio = await PortfolioApiDataSourceImpl(dio)
            .fetchPortfolio(ownerId: book['ownerId'] as String);
        expect(
          portfolio.returnReport!.incomeEvidence,
          decodeIncomeEvidence(evidence),
        );
        final returns = book['consolidatedSummary']['returns'];
        final rights =
            book['consolidatedSummary']['dividendsSummary']['incomeBook'];
        final report = portfolio.returnReport!;
        final management = report.management;
        expect(report.revision, returns['revision']);
        expect(report.through, returns['through']);
        expect(management.primary!.revision, report.revision);
        expect(management.primary!.through, report.through);
        expect(
          management.selector!.series,
          returns['primaryManagement']['series'],
        );
        expect(
          management.primary!.months.last.returnPct,
          returns['primaryManagement']['returnPct'],
        );
        expect(
          report.portfolio!.points.length,
          returns['portfolio']['points'].length,
        );
        final last = returns['portfolio']['points'].last;
        expect(
          report.portfolio!.points.last.input.capital,
          last['input']['capital'],
        );
        expect(report.portfolio!.points.last.gap, last['gap']);
        expect(report.portfolio!.points.last.returnPct, last['returnPct']);
        expect(report.incomeEvidence!.through, evidence['through']);
        expect(report.incomeEvidence!.revision, portfolio.revision);
        expect(portfolio.revision, evidence['revision']);
        final incomeBook = portfolio.dividendsSummary!.incomeBook!;
        expect(incomeBook.through, rights['through']);
        expect(incomeBook.complete, rights['complete']);
        expect(incomeBook.rights.length, rights['rights'].length);
        final income = portfolio.fire!.income!;
        expect(income.through, book['fire']['income']['through']);
        expect(income.complete, book['fire']['income']['complete']);
        expect(income.receivedBrl, book['fire']['income']['receivedBrl']);
        expect(income.paidCount, book['fire']['income']['paidCount']);
        expect(portfolio.returnReport!.incomeEvidenceUnavailable, isNull);
      },
      tags: 'integration',
    );

    for (final valid in [true, false]) {
      test('risco e evidências compatíveis com a revisão = $valid', () async {
        final data = fixture('financial');
        final snapshot = fixture('23-http')['snapshot'] as Map<String, dynamic>;
        final revision = snapshot['consolidatedSummary']['returns']['revision'];
        snapshot['risk'] = {
          'revision': valid ? revision : 'anterior',
          'portfolio': {
            'volatility': data['estimated'],
            'beta': data['insufficient'],
          },
        };
        if (!valid) data['evidence']['revision'] = 18;
        final dio = client({
          '/api/v1/portfolio': snapshot,
          '/api/v1/portfolio/income-evidence': data['evidence'],
        });
        final portfolio = await PortfolioApiDataSourceImpl(dio)
            .fetchPortfolio();
        final report = portfolio.returnReport!;
        if (!valid) {
          expect(report.risk, isNull);
          expect(report.incomeEvidence, isNull);
          expect(report.incomeEvidenceUnavailable, isTrue);
          return;
        }
        expect(report.incomeEvidence!.managementOnly, isTrue);
        expect(report.incomeEvidence!.revision, portfolio.revision);
        expect(report.incomeEvidence!.estimatedGrossMonths, isNull);
        final risk = report.risk!;
        expect(
          RiskMetricsSummary.portfolioCaption(risk, 'volatility'),
          contains('Estimado · TWR com RDB'),
        );
        expect(
          RiskMetricsSummary.portfolioCaption(risk, 'beta'),
          contains('n=11'),
        );
        expect(risk.portfolio!.beta!.value, isNull);
      }, tags: 'integration');
    }
  });
}
