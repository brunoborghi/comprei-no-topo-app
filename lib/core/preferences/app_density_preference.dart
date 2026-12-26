/// Density preference enum matching `openspec/contracts/firestore-contract.json`.
enum AppDensityPreference {
  confortavel('confortavel'),
  compacta('compacta');

  const AppDensityPreference(this.value);
  final String value;

  static AppDensityPreference fromContract(String? raw) {
    return raw == 'compacta'
        ? AppDensityPreference.compacta
        : AppDensityPreference.confortavel;
  }
}
