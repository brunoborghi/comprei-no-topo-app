import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminRepository extends Mock implements AdminRepository {}

AdminSetting setting(
  String key, {
  String group = 'tempos',
  SettingType type = SettingType.int,
  Object value = 120,
  Object? standard,
  double? min,
  double? max,
  List<String> choices = const [],
  SettingOrigin origin = SettingOrigin.standard,
}) => AdminSetting(
  key: key,
  group: group,
  type: type,
  value: value,
  defaultValue: standard ?? value,
  min: min,
  max: max,
  choices: choices,
  origin: origin,
);

final openQuote = setting('market.quote.openSeconds', min: 60, max: 900);
final openB3 = setting(
  'session.b3.open',
  group: 'pregao',
  type: SettingType.time,
  value: '10:00',
);
final closeB3 = setting(
  'session.b3.close',
  group: 'pregao',
  type: SettingType.time,
  value: '18:00',
);
final dailyBudget = setting(
  'brapi.dailyBudget',
  group: 'brapi',
  value: 9000,
  standard: 12000,
  min: 30,
  max: 20000,
  origin: SettingOrigin.platform,
);
final quoteBudget = setting(
  'brapi.quoteDailyBudget',
  group: 'brapi',
  value: 6000,
  min: 5,
  max: 20000,
  origin: SettingOrigin.env,
);
final news = setting(
  'flags.newsEnabled',
  group: 'chaves',
  type: SettingType.bool,
  value: true,
);
final strange = setting(
  'novidade.semNome',
  group: 'novidade',
  min: 1,
  max: 9,
  value: 3,
);

AdminSettings settings({
  int revision = 7,
  bool fromDeploy = false,
  List<AdminSetting>? all,
}) => AdminSettings(
  revision: revision,
  fromDeploy: fromDeploy,
  settings:
      all ??
      [openQuote, openB3, closeB3, dailyBudget, quoteBudget, news, strange],
);

AccessLists access({
  int revision = 3,
  List<String> allowed = const ['a@example.com', 'b@example.com'],
  List<String> admins = const ['a@example.com'],
  List<String> deployAllowed = const ['deploy@example.com'],
  List<String> deployAdmins = const ['deploy@example.com'],
}) => AccessLists(
  revision: revision,
  allowed: [
    for (final email in deployAllowed)
      AccessEntry(email: email, fromDeploy: true),
    for (final email in allowed) AccessEntry(email: email, fromDeploy: false),
  ],
  admins: [
    for (final email in deployAdmins)
      AccessEntry(email: email, fromDeploy: true),
    for (final email in admins) AccessEntry(email: email, fromDeploy: false),
  ],
  takesEffect: const Duration(minutes: 1),
  tokenLifetime: const Duration(hours: 1),
);

UsageDay usageDay(
  DateTime day, {
  UsageByClass? sent = const UsageByClass(
    quote: 10,
    history: 5,
    events: 0,
    profile: 2,
    detail: 1,
  ),
  int? total = 18,
}) => UsageDay(
  day: day,
  sent: sent,
  refused: sent == null ? null : const UsageByClass(quote: 1),
  total: total,
  budget: 12000,
  pausedMinutes: sent == null ? null : 0,
);

BrapiUsage brapiUsage(int count, {bool detailed = true}) {
  final days = [
    for (var i = 0; i < count; i++)
      usageDay(
        DateTime.utc(2027, 1, 1 + i),
        sent: detailed
            ? const UsageByClass(
                quote: 10,
                history: 5,
                events: 0,
                profile: 2,
                detail: 1,
              )
            : null,
      ),
  ];
  return BrapiUsage(
    days: days,
    today: days.lastOrNull,
    monthRemaining: 400000,
    monthLimit: 500000,
    timezone: 'UTC',
  );
}

AiUsage aiUsage(int count) => AiUsage(
  timezone: 'UTC',
  days: [
    for (var i = 0; i < count; i++)
      AiUsageDay(
        day: DateTime.utc(2027, 1, 1 + i),
        entries: const [
          AiUsageEntry(
            route: 'market-briefing',
            model: 'gemini-teste',
            calls: 4,
            fallbacks: 1,
            failures: 0,
            promptTokens: 900,
            outputTokens: 300,
          ),
          AiUsageEntry(
            route: 'analyze-asset',
            model: 'gemini-teste',
            calls: 2,
            fallbacks: 0,
            failures: 1,
          ),
        ],
      ),
  ],
);

List<SettingsRevision> revisions(int count) => [
  for (var i = count; i > 0; i--)
    SettingsRevision(
      revision: i,
      updatedBy: 'a@example.com',
      updatedAt: DateTime.utc(2027, 1, 1, 12).add(Duration(minutes: i)),
      changes: const [
        SettingChange(
          key: 'market.quote.openSeconds',
          before: null,
          after: 180,
        ),
      ],
    ),
];
