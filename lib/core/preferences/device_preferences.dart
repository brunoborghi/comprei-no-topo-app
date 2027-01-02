import 'app_density_preference.dart';
import 'app_lens_preference.dart';

/// Public display choices on this device. No credentials or portfolio data.
abstract interface class DevicePreferences {
  static const textScales = [100, 115, 130, 150, 200];
  static const pageSizes = [10, 20, 50];

  static int validScale(int? value) =>
      textScales.contains(value) ? value! : 100;
  static int validPageSize(int? value) =>
      pageSizes.contains(value) ? value! : 10;

  bool get lightTheme;
  bool get masked;
  int get pageSize;
  int get textScale;
  bool get highContrast;
  bool get reduceMotion;
  AppDensityPreference get density;

  /// "Tom descontraído". Só deste aparelho: o perfil da conta não a guarda.
  bool get playfulTone;

  /// "Mostrar leitura dos gráficos". Só deste aparelho.
  bool get chartReadings;

  /// Visão das telas de análise. Só deste aparelho.
  CntLens get lens;

  /// A "Tabela" de Meus ativos, o nível mais denso. Só deste aparelho: o contrato
  /// do perfil só conhece as outras duas densidades.
  bool get bench;

  /// Colunas da tabela escolhidas em cada visão. Nula, valem as da visão.
  List<String>? benchColumns(CntLens lens);

  /// Período do gráfico de patrimônio. Nulo antes da primeira escolha.
  String? get wealthPeriod;

  /// Barra lateral recolhida pela pessoa, no computador.
  bool get sidebarCollapsed;

  /// Um destaque de `CntMoment` já mostrado. O nome não leva valor.
  bool momentSeen(String event);

  /// Lembranças da Travessia que [ownerId] dispensou neste aparelho. O nome não
  /// leva ticker nem valor.
  Set<String> journeySeen(String ownerId);

  /// Alguém já entrou neste aparelho: a entrada abre no acesso, e não no
  /// começo da história. Não diz quem foi.
  bool get returning;

  /// A organização das telas de [ownerId], em JSON. Nula, vale o padrão.
  String? layout(String ownerId);

  Future<void> setLightTheme(bool light);
  Future<void> setMasked(bool masked);
  Future<void> setPageSize(int size);
  Future<void> setTextScale(int scale);
  Future<void> setHighContrast(bool enabled);
  Future<void> setReduceMotion(bool enabled);
  Future<void> setDensity(AppDensityPreference density);
  Future<void> setPlayfulTone(bool enabled);
  Future<void> setChartReadings(bool enabled);
  Future<void> setLens(CntLens lens);
  Future<void> setBench(bool enabled);
  Future<void> setBenchColumns(CntLens lens, List<String>? columns);
  Future<void> setWealthPeriod(String period);
  Future<void> setSidebarCollapsed(bool collapsed);
  Future<void> markMomentSeen(String event);
  Future<void> markJourneySeen(String ownerId, String id);
  Future<void> markReturning();
  Future<void> setLayout(String ownerId, String? json);
}
