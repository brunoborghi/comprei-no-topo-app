import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_access_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_history_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_settings_bloc.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_usage_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_tabs.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// As abas da Administração. O estado da API sozinho fica em `moldura.dart`.
/// E-mails, contagens e valores são fictícios.
const administracaoScreens = <ScreenStory>[
  ScreenStory('Administração: Configuração', [
    ScreenState('Todas as chaves', _settings),
    ScreenState('Com alterações', _pending),
    ScreenState('A configuração mudou', _conflict),
    ScreenState('Deploy no comando', _deploy),
    ScreenState('Carregando', _settingsLoading),
    ScreenState('Falha', _settingsFailed),
  ]),
  ScreenStory('Administração: Acesso', [
    ScreenState('Listas', _access),
    ScreenState('Carregando', _accessLoading),
    ScreenState('Falha', _accessFailed),
  ]),
  ScreenStory('Administração: Consumo', [
    ScreenState('30 dias', _usage),
    ScreenState('Primeiro dia, sem detalhe', _usageFirst),
    ScreenState('Sem registro', _usageEmpty),
    ScreenState('Carregando', _usageLoading),
    ScreenState('Falha', _usageFailed),
  ]),
  ScreenStory('Administração: Histórico', [
    ScreenState('Alterações', _history),
    ScreenState('Vazio', _historyEmpty),
    ScreenState('Carregando', _historyLoading),
    ScreenState('Falha', _historyFailed),
  ]),
];

Widget _settings(BuildContext _) => const CatalogAdminTabs(AdminTab.settings);
Widget _pending(BuildContext _) => const CatalogAdminTabs(
  AdminTab.settings,
  edits: {
    'market.quote.openSeconds': 180,
    'session.b3.close': '09:00',
    'flags.newsEnabled': false,
  },
);
Widget _conflict(BuildContext _) => const CatalogAdminTabs(
  AdminTab.settings,
  edits: {'market.quote.openSeconds': 180},
  save: true,
);
Widget _deploy(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.settings, kind: CatalogAdminKind.deploy);
Widget _settingsLoading(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.settings, kind: CatalogAdminKind.loading);
Widget _settingsFailed(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.settings, kind: CatalogAdminKind.failed);

Widget _access(BuildContext _) => const CatalogAdminTabs(AdminTab.access);
Widget _accessLoading(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.access, kind: CatalogAdminKind.loading);
Widget _accessFailed(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.access, kind: CatalogAdminKind.failed);

Widget _usage(BuildContext _) => const CatalogAdminTabs(AdminTab.usage);
Widget _usageFirst(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.usage, kind: CatalogAdminKind.first);
Widget _usageEmpty(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.usage, kind: CatalogAdminKind.empty);
Widget _usageLoading(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.usage, kind: CatalogAdminKind.loading);
Widget _usageFailed(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.usage, kind: CatalogAdminKind.failed);

Widget _history(BuildContext _) => const CatalogAdminTabs(AdminTab.history);
Widget _historyEmpty(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.history, kind: CatalogAdminKind.empty);
Widget _historyLoading(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.history, kind: CatalogAdminKind.loading);
Widget _historyFailed(BuildContext _) =>
    const CatalogAdminTabs(AdminTab.history, kind: CatalogAdminKind.failed);

/// Como o servidor fictício responde.
enum CatalogAdminKind { ready, deploy, first, empty, loading, failed }

/// A Administração com um servidor em memória: editar, salvar e trocar de aba
/// funcionam. Com [save], a primeira gravação encontra outra revisão.
class CatalogAdminTabs extends StatefulWidget {
  const CatalogAdminTabs(
    this.tab, {
    super.key,
    this.kind = CatalogAdminKind.ready,
    this.edits = const {},
    this.save = false,
  });

  final AdminTab tab;
  final CatalogAdminKind kind;
  final Map<String, Object> edits;
  final bool save;

  @override
  State<CatalogAdminTabs> createState() => _CatalogAdminTabsState();
}

class _CatalogAdminTabsState extends State<CatalogAdminTabs> {
  late AdminTab _tab;
  late _Server _server;
  late AdminSettingsBloc _bloc;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _tab = widget.tab;
    _server = _Server(widget.kind, conflicts: widget.save);
    _bloc = AdminSettingsBloc(
      load: LoadAdminSettings(_server),
      save: SaveAdminSettings(_server),
      onSaved: () {},
    );
    if (widget.edits.isNotEmpty) unawaited(_edit(_bloc));
  }

  Future<void> _edit(AdminSettingsBloc bloc) async {
    await bloc.stream.firstWhere((state) => state is AdminSettingsReady);
    if (bloc.isClosed) return;
    for (final MapEntry(:key, :value) in widget.edits.entries) {
      bloc.add(AdminSettingEdited(key, value));
    }
    if (widget.save) bloc.add(const AdminSettingsSaveRequested());
  }

  @override
  void didUpdateWidget(CatalogAdminTabs old) {
    super.didUpdateWidget(old);
    if (old.tab == widget.tab &&
        old.kind == widget.kind &&
        old.edits == widget.edits &&
        old.save == widget.save) {
      return;
    }
    unawaited(_bloc.close());
    _start();
  }

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    key: ValueKey(_server),
    providers: [
      BlocProvider<ApiHealthCubit>(create: (_) => _Health()),
      BlocProvider<AdminSettingsBloc>.value(value: _bloc),
      BlocProvider(
        create: (_) => AdminAccessCubit(
          load: LoadAccessLists(_server),
          save: SaveAccessLists(_server),
          self: 'ana@example.com',
        ),
      ),
      BlocProvider(
        create: (_) => AdminUsageCubit(
          brapi: LoadBrapiUsage(_server),
          ai: LoadAiUsage(_server),
        ),
      ),
      BlocProvider(
        create: (_) => AdminHistoryCubit(LoadSettingsHistory(_server)),
      ),
    ],
    child: AdminPanelPage(
      access: AdminAccess.allowed,
      tab: _tab,
      onTab: (tab) => setState(() => _tab = tab),
    ),
  );
}

class _Health extends Cubit<ApiHealthState> implements ApiHealthCubit {
  _Health() : super(const ApiHealthState(status: HealthLoadStatus.online));

  @override
  Future<void> checkHealth() async {}
}

class _Server implements AdminRepository {
  _Server(this.kind, {required this.conflicts});
  final CatalogAdminKind kind;
  bool conflicts;

  late var _settings = AdminSettings(
    revision: 12,
    settings: _catalog,
    fromDeploy: kind == CatalogAdminKind.deploy,
  );
  var _access = AccessLists(
    revision: 4,
    allowed: _entries(
      ['deploy@example.com'],
      ['ana@example.com', 'caio@example.com', 'lia@example.com'],
    ),
    admins: _entries(['deploy@example.com'], ['ana@example.com']),
    takesEffect: const Duration(minutes: 1),
    tokenLifetime: const Duration(hours: 1),
  );
  late final List<SettingsRevision> _revisions = kind == CatalogAdminKind.empty
      ? []
      : [
          for (var i = 12; i > 0; i--)
            SettingsRevision(
              revision: i,
              updatedBy: i.isEven ? 'ana@example.com' : 'caio@example.com',
              updatedAt: DateTime.utc(2027, 1, i, 14, 30),
              changes: [
                if (i % 3 == 0)
                  const SettingChange(
                    key: 'flags.maintenance',
                    before: false,
                    after: true,
                  ),
                SettingChange(
                  key: 'market.quote.openSeconds',
                  before: i == 1 ? null : 60 + i * 10,
                  after: i == 12 ? null : 70 + i * 10,
                ),
              ],
            ),
        ];

  static List<AccessEntry> _entries(List<String> deploy, List<String> own) => [
    for (final email in deploy) AccessEntry(email: email, fromDeploy: true),
    for (final email in own) AccessEntry(email: email, fromDeploy: false),
  ];

  Future<Result<T>> _answer<T>(T Function() data) => switch (kind) {
    CatalogAdminKind.loading => Completer<Result<T>>().future,
    CatalogAdminKind.failed => Future.value(Err(const NetworkFailure())),
    _ => Future.value(Success(data())),
  };

  @override
  Future<Result<AdminSettings>> loadSettings() => _answer(() => _settings);

  @override
  Future<Result<AdminSettings>> saveSettings({
    required int baseRevision,
    required Map<String, Object?> changes,
  }) async {
    if (conflicts) {
      conflicts = false;
      _settings = AdminSettings(
        revision: _settings.revision + 1,
        settings: _settings.settings,
      );
      return const Err(
        ConflictFailure(message: '', code: AdminConflict.revision),
      );
    }
    final before = {for (final s in _settings.settings) s.key: s};
    _settings = AdminSettings(
      revision: baseRevision + 1,
      settings: [
        for (final s in _settings.settings)
          if (!changes.containsKey(s.key))
            s
          else
            _of(
              s,
              changes[s.key] ?? s.defaultValue,
              changes[s.key] == null
                  ? SettingOrigin.standard
                  : SettingOrigin.platform,
            ),
      ],
    );
    _revisions.insert(
      0,
      SettingsRevision(
        revision: baseRevision + 1,
        updatedBy: 'ana@example.com',
        updatedAt: DateTime.utc(2027, 1, 13, 9),
        changes: [
          for (final MapEntry(:key, :value) in changes.entries)
            SettingChange(key: key, before: before[key]?.value, after: value),
        ],
      ),
    );
    return Success(_settings);
  }

  @override
  Future<Result<List<SettingsRevision>>> loadHistory({required int limit}) =>
      _answer(() => _revisions.take(limit).toList());

  @override
  Future<Result<BrapiUsage>> loadBrapiUsage({required int days}) => _answer(() {
    final rows = _days(days);
    return BrapiUsage(
      days: rows,
      today: rows.lastOrNull,
      monthRemaining: 412380,
      monthLimit: 500000,
      timezone: 'UTC',
    );
  });

  List<UsageDay> _days(int days) => switch (kind) {
    CatalogAdminKind.empty => const [],
    CatalogAdminKind.first => [
      UsageDay(day: DateTime.utc(2027, 1, 12), total: 3180, budget: 12000),
    ],
    _ => [
      for (var i = days - 1; i >= 0; i--)
        // Um dia sem requisição não tem registro.
        if (i != 4)
          UsageDay(
            day: DateTime.utc(2027, 1, 12 - i),
            budget: 12000,
            // O dia mais antigo é anterior à contagem por classe.
            sent: i == days - 1
                ? null
                : UsageByClass(
                    quote: 1500 + (i * 137) % 900,
                    history: 420 + (i * 71) % 300,
                    events: 180 + (i * 53) % 160,
                    profile: 120 + (i * 29) % 90,
                    detail: 40 + (i * 17) % 60,
                  ),
            refused: i == days - 1
                ? null
                : UsageByClass(quote: i % 5 == 0 ? 24 : 0),
            total: i == days - 1
                ? 2400
                : 2260 +
                      (i * 137) % 900 +
                      (i * 71) % 300 +
                      (i * 53) % 160 +
                      (i * 29) % 90 +
                      (i * 17) % 60,
            pausedMinutes: i == days - 1 ? null : (i % 5 == 0 ? 15 : 0),
          ),
    ],
  };

  @override
  Future<Result<AiUsage>> loadAiUsage({required int days}) => _answer(
    () => AiUsage(
      timezone: 'UTC',
      days: [
        if (kind != CatalogAdminKind.empty)
          for (
            var i = kind == CatalogAdminKind.first ? 0 : days - 1;
            i >= 0;
            i--
          )
            AiUsageDay(
              day: DateTime.utc(2027, 1, 12 - i),
              entries: [
                AiUsageEntry(
                  route: 'market-briefing',
                  model: 'gemini-modelo-principal',
                  calls: 6 + i % 5,
                  fallbacks: i % 4 == 0 ? 1 : 0,
                  failures: i % 7 == 0 ? 1 : 0,
                  promptTokens: 9000 + i * 40,
                  outputTokens: 2100 + i * 15,
                ),
                AiUsageEntry(
                  route: 'analyze-asset',
                  model: 'gemini-modelo-principal',
                  calls: 3 + i % 3,
                  fallbacks: 0,
                  failures: 0,
                  promptTokens: 5000 + i * 30,
                  outputTokens: 1400,
                ),
                if (i % 3 == 0)
                  const AiUsageEntry(
                    route: 'analyze-import',
                    model: 'gemini-modelo-reserva',
                    calls: 2,
                    fallbacks: 1,
                    failures: 0,
                  ),
              ],
            ),
      ],
    ),
  );

  @override
  Future<Result<AccessLists>> loadAccess() => _answer(() => _access);

  @override
  Future<Result<AccessLists>> saveAccess({
    required int baseRevision,
    required List<String> allowed,
    required List<String> admins,
  }) async {
    _access = AccessLists(
      revision: baseRevision + 1,
      allowed: _entries(['deploy@example.com'], allowed),
      admins: _entries(['deploy@example.com'], admins),
      takesEffect: _access.takesEffect,
      tokenLifetime: _access.tokenLifetime,
    );
    return Success(_access);
  }
}

AdminSetting _of(AdminSetting s, Object value, SettingOrigin origin) =>
    AdminSetting(
      key: s.key,
      group: s.group,
      type: s.type,
      value: value,
      defaultValue: s.defaultValue,
      min: s.min,
      max: s.max,
      choices: s.choices,
      origin: origin,
      usedByApp: s.usedByApp,
    );

AdminSetting _setting(
  String group,
  String key,
  SettingType type,
  Object value, {
  Object? standard,
  double? min,
  double? max,
  List<String> choices = const [],
}) => AdminSetting(
  key: key,
  group: group,
  type: type,
  value: value,
  defaultValue: standard ?? value,
  min: min,
  max: max,
  choices: choices,
  origin: standard == null ? SettingOrigin.standard : SettingOrigin.platform,
);

/// Uma amostra de cada grupo e de cada tipo.
final _catalog = <AdminSetting>[
  _setting(
    'tempos',
    'market.quote.openSeconds',
    SettingType.int,
    90,
    standard: 120,
    min: 60,
    max: 900,
  ),
  _setting(
    'tempos',
    'market.newsSeconds',
    SettingType.int,
    1800,
    min: 300,
    max: 21600,
  ),
  _setting('pregao', 'session.b3.open', SettingType.time, '10:00'),
  _setting('pregao', 'session.b3.close', SettingType.time, '18:00'),
  _setting(
    'pregao',
    'session.b3.extraClosedDates',
    SettingType.list,
    const ['2027-12-24', '2027-12-31'],
    standard: const <String>[],
    min: 0,
    max: 40,
  ),
  _setting(
    'recarga',
    'refresh.closedSeconds',
    SettingType.int,
    0,
    min: 300,
    max: 3600,
  ),
  _setting(
    'brapi',
    'brapi.dailyBudget',
    SettingType.int,
    12000,
    min: 30,
    max: 20000,
  ),
  _of(
    _setting(
      'brapi',
      'market.b3Primary',
      SettingType.choice,
      'brapi',
      choices: const ['brapi', 'yahoo'],
    ),
    'brapi',
    SettingOrigin.env,
  ),
  _setting('chaves', 'flags.maintenance', SettingType.bool, false),
  _setting('chaves', 'flags.newsEnabled', SettingType.bool, true),
  _setting(
    'chaves',
    'market.disabledAdapters',
    SettingType.list,
    const <String>[],
    choices: const ['rates', 'focus', 'curve', 'treasury', 'flow'],
    min: 0,
    max: 5,
  ),
  _setting(
    'ia',
    'ai.primaryModel',
    SettingType.text,
    'gemini-modelo-principal',
  ),
  _setting(
    'listas',
    'lists.newsQueries',
    SettingType.list,
    const ['Inflação OR juros', 'Fundos imobiliários'],
    min: 1,
    max: 6,
  ),
  _setting(
    'limites',
    'limits.rate.apiPerMinute',
    SettingType.int,
    240,
    min: 60,
    max: 1200,
  ),
  _setting(
    'financeiros',
    'finance.cdiFallbackPct',
    SettingType.decimal,
    12.15,
    min: 0,
    max: 40,
  ),
  _setting(
    'financeiros',
    'finance.fire.monthlyIncome',
    SettingType.decimal,
    8000,
    min: 500,
    max: 40000,
  ),
  _setting('novidade', 'novidade.semNome', SettingType.int, 3, min: 1, max: 9),
];
