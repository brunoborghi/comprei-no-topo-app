/// O que a tela diz quando o administrador desliga ou pausa um recurso.
abstract final class PlatformCopy {
  static const maintenanceTitle = 'Plataforma em manutenção';
  static const maintenance =
      'Você pode consultar tudo normalmente. Se uma alteração for recusada, '
      'tente de novo mais tarde.';

  static const sectionOff = 'Seção desligada pelo administrador';
  static const newsOff = 'Notícias desligadas pelo administrador';
  static const aiOff = 'Leitura com IA desligada pelo administrador';

  static const importsPaused =
      'A importação está pausada pelo administrador. Tente mais tarde.';
  static const entriesPaused =
      'O registro de movimentações está pausado pelo administrador. '
      'Tente mais tarde.';
}
