import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/admin/data/datasources/admin_api.dart';
import 'package:comprei_no_topo_app/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Server implements HttpClientAdapter {
  _Server(this.status, this.body);
  final int status;
  final Object? body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(AdminRepository, _Server) _build(Object? body, {int status = 200}) {
  final server = _Server(status, body);
  final dio = DioClientFactory.create(baseUrl: 'https://api.example')
    ..httpClientAdapter = server;
  addTearDown(dio.close);
  return (AdminRepositoryImpl(AdminApi(dio)), server);
}

Map<String, Object?> _item(
  String key,
  String type,
  Object? value, {
  Map<String, Object?> more = const {},
}) => {
  'key': key,
  'group': 'recarga',
  'type': type,
  'value': value,
  'default': value,
  'min': null,
  'max': null,
  'choices': null,
  'origin': 'default',
  'audience': 'server',
  'updatedBy': null,
  'updatedAt': null,
  ...more,
};

void main() {
  test('lê as chaves com valor, limites e origem', () async {
    final (repository, server) = _build({
      'revision': 3,
      'source': 'platform',
      'settings': [
        _item(
          'refresh.b3Seconds',
          'int',
          60,
          more: {
            'default': 15,
            'min': 30,
            'max': 900,
            'origin': 'platform',
            'audience': 'client',
            'updatedBy': 'a@example.com',
            'updatedAt': '2027-01-08T14:00:00Z',
          },
        ),
        _item(
          'market.b3Primary',
          'choice',
          'brapi',
          more: {
            'choices': ['brapi', 'yahoo'],
            'origin': 'env',
          },
        ),
        _item('lists.discovery', 'list', ['AAPL', 'KO']),
        _item('chave.nova', 'matriz', {'a': 1}),
      ],
    });
    final settings = (await LoadAdminSettings(repository)()).dataOrNull!;
    expect(server.requests.single.path, '/api/v1/admin/config');
    expect((settings.revision, settings.fromDeploy), (3, false));
    expect(
      settings.settings.first,
      AdminSetting(
        key: 'refresh.b3Seconds',
        group: 'recarga',
        type: SettingType.int,
        value: 60,
        defaultValue: 15,
        min: 30,
        max: 900,
        origin: SettingOrigin.platform,
        usedByApp: true,
        updatedBy: 'a@example.com',
        updatedAt: DateTime.utc(2027, 1, 8, 14),
      ),
    );
    expect(settings.settings[1].choices, ['brapi', 'yahoo']);
    expect(settings.settings[1].origin, SettingOrigin.env);
    expect(settings.settings[2].value, ['AAPL', 'KO']);
    expect(settings.settings[3].type, SettingType.unknown);
    expect(settings.settings[3].value, '{a: 1}');
  });

  test('source env marca a configuração do deploy', () async {
    final (repository, _) = _build({
      'revision': 0,
      'source': 'env',
      'settings': <Object>[],
    });
    expect((await repository.loadSettings()).dataOrNull!.fromDeploy, isTrue);
  });

  test(
    'grava só as alterações, com a revisão lida e nulo para o padrão',
    () async {
      final (repository, server) = _build({
        'revision': 4,
        'source': 'platform',
        'settings': <Object>[],
      });
      final saved = await SaveAdminSettings(repository)(
        baseRevision: 3,
        changes: {'refresh.b3Seconds': 120, 'flags.maintenance': null},
      );
      expect(saved.dataOrNull!.revision, 4);
      expect(server.requests.single.method, 'PUT');
      expect(server.requests.single.data, {
        'baseRevision': 3,
        'changes': {'refresh.b3Seconds': 120, 'flags.maintenance': null},
      });
    },
  );

  test('409 é conflito de revisão, com a revisão atual', () async {
    final (repository, server) = _build({
      'code': 'revision_conflict',
      'error': 'texto do servidor',
      'revision': 9,
    }, status: 409);
    final failure = (await repository.saveSettings(
      baseRevision: 3,
      changes: {'refresh.b3Seconds': 120},
    )).failureOrNull!;
    expect(failure, isA<ConflictFailure>());
    expect(failure.code, AdminConflict.revision);
    expect((failure as ConflictFailure).revision, 9);
    expect(failure.message, isNot(contains('servidor')));
    expect(server.requests, hasLength(1));
  });

  test('409 do deploy se distingue pelo código', () async {
    for (final code in [
      AdminConflict.settingsFromDeploy,
      AdminConflict.accessFromDeploy,
    ]) {
      final (repository, _) = _build({
        'code': code,
        'error': 'x',
        'revision': null,
      }, status: 409);
      final failure = (await repository.saveAccess(
        baseRevision: 0,
        allowed: const [],
        admins: const [],
      )).failureOrNull;
      expect(
        failure,
        isA<ConflictFailure>()
            .having((f) => f.code, 'code', code)
            .having((f) => f.revision, 'revision', isNull),
      );
    }
  });

  test('422 traz o motivo de cada chave e os limites', () async {
    final (repository, _) = _build({
      'errors': [
        {
          'key': 'refresh.b3Seconds',
          'code': 'below_min',
          'min': 30,
          'max': 900,
        },
        {'key': 'session.b3.open', 'code': 'cross_check'},
        {'code': 'sem chave'},
      ],
    }, status: 422);
    final failure = (await repository.saveSettings(
      baseRevision: 3,
      changes: {'refresh.b3Seconds': 1},
    )).failureOrNull;
    expect((failure! as RefusedFailure).fields, const [
      RefusedField(
        key: 'refresh.b3Seconds',
        code: 'below_min',
        min: 30,
        max: 900,
      ),
      RefusedField(key: 'session.b3.open', code: 'cross_check'),
    ]);
  });

  test('histórico com valor anterior e novo, e limite de 1 a 100', () async {
    final (repository, server) = _build({
      'revisions': [
        {
          'revision': 2,
          'updatedBy': null,
          'updatedAt': null,
          'changes': [
            {
              'key': 'lists.highlights',
              'before': null,
              'after': ['EWZ'],
            },
            {'key': 'flags.maintenance', 'before': true, 'after': null},
          ],
        },
      ],
    });
    final load = LoadSettingsHistory(repository);
    expect((await load()).dataOrNull, const [
      SettingsRevision(
        revision: 2,
        changes: [
          SettingChange(key: 'lists.highlights', after: ['EWZ']),
          SettingChange(key: 'flags.maintenance', before: true),
        ],
      ),
    ]);
    await load(limit: 500);
    expect(
      [for (final r in server.requests) r.queryParameters['limit']],
      [20, 100],
    );
  });

  test('consumo da BRAPI: contagem desconhecida fica nula', () async {
    final day = {
      'day': '2027-01-08',
      'sent': null,
      'refused': {'quote': 1, 'history': null},
      'total': 7,
      'budget': 100,
      'pausedMinutes': null,
      'monthRemaining': 5000,
      'monthLimit': null,
    };
    final (repository, server) = _build({
      'days': [day],
      'today': day,
      'monthRemaining': 5000,
      'monthLimit': null,
      'monthReset': null,
      'timezone': 'UTC',
    });
    final usage = (await LoadBrapiUsage(repository)(days: 90)).dataOrNull!;
    expect(server.requests.single.queryParameters, {'days': 90});
    expect(
      usage.today,
      UsageDay(
        day: DateTime(2027, 1, 8),
        refused: const UsageByClass(quote: 1),
        total: 7,
        budget: 100,
        monthRemaining: 5000,
      ),
    );
    expect(usage.days, [usage.today]);
    expect((usage.monthLimit, usage.timezone), (null, 'UTC'));
  });

  test('consumo da IA por dia, rota e modelo', () async {
    final (repository, server) = _build({
      'timezone': 'UTC',
      'days': [
        {
          'day': '2027-01-08',
          'entries': [
            {
              'route': 'market-briefing',
              'model': 'm',
              'calls': 3,
              'fallbacks': 1,
              'failures': 0,
              'promptTokens': null,
              'outputTokens': 40,
            },
          ],
        },
      ],
    });
    final usage = (await LoadAiUsage(repository)()).dataOrNull!;
    expect(server.requests.single.path, '/api/v1/admin/usage/ai');
    expect(usage.days.single.entries, const [
      AiUsageEntry(
        route: 'market-briefing',
        model: 'm',
        calls: 3,
        fallbacks: 1,
        failures: 0,
        outputTokens: 40,
      ),
    ]);
  });

  final access = {
    'revision': 1,
    'allowed': [
      {'email': 'a@example.com', 'origin': 'deploy'},
      {'email': 'b@example.com', 'origin': 'platform'},
      {'email': 'c@example.com', 'origin': 'outra'},
    ],
    'admins': <Object>[],
    'updatedBy': null,
    'updatedAt': null,
    'takesEffectSeconds': 60,
    'tokenLifetimeSeconds': 3600,
  };

  test('listas de acesso com a origem travada quando desconhecida', () async {
    final (repository, _) = _build(access);
    final lists = (await LoadAccessLists(repository)()).dataOrNull!;
    expect(lists.allowed, const [
      AccessEntry(email: 'a@example.com', fromDeploy: true),
      AccessEntry(email: 'b@example.com', fromDeploy: false),
      AccessEntry(email: 'c@example.com', fromDeploy: true),
    ]);
    expect(lists.takesEffect, const Duration(minutes: 1));
    expect(lists.tokenLifetime, const Duration(hours: 1));
  });

  test('grava e-mails limpos e sem repetição', () async {
    final (repository, server) = _build(access);
    await SaveAccessLists(repository)(
      baseRevision: 1,
      allowed: [' B@Example.com ', 'b@example.com', ''],
      admins: const [],
    );
    expect(server.requests.single.data, {
      'baseRevision': 1,
      'allowed': ['b@example.com'],
      'admins': <String>[],
    });
  });

  test('resposta sem a lista é falha, não lista vazia', () async {
    final (repository, _) = _build({'revision': 1});
    for (final result in [
      await repository.loadSettings(),
      await repository.loadHistory(limit: 20),
      await repository.loadBrapiUsage(days: 30),
      await repository.loadAiUsage(days: 30),
      await repository.loadAccess(),
    ]) {
      expect(result.failureOrNull?.code, 'invalid_format');
    }
  });

  test('sem permissão continua sendo falta de permissão', () async {
    final (repository, _) = _build({'error': 'x'}, status: 403);
    expect(
      (await repository.loadSettings()).failureOrNull,
      isA<PermissionFailure>(),
    );
  });
}
