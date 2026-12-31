import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';

/// As abas de `/admin`, na ordem. [id] vai na URL e não muda.
enum AdminTab {
  status('estado', 'Estado'),
  settings('config', 'Configuração'),
  access('acesso', 'Acesso'),
  usage('consumo', 'Consumo'),
  history('historico', 'Histórico');

  const AdminTab(this.id, this.label);
  final String id, label;

  /// "/admin?tab=config".
  String get path => '${AppDestination.administracao.path}?tab=$id';

  /// Sem aba no endereço, ou com uma desconhecida, vale o estado.
  static AdminTab parse(String? id) =>
      values.firstWhere((tab) => tab.id == id, orElse: () => status);
}
