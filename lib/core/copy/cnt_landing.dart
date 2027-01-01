/// O texto de uma parada da entrada.
typedef CntLandingStop = ({
  /// Na faixa de paradas.
  String name,
  String overline,
  String title,

  /// A resposta ao título, com mais destaque que [body].
  String? lead,
  String body,
  String? hint,
});

/// Os textos da entrada (`design.md` D5 da mudança `entrada-travessia`). Nenhum
/// promete resultado. Os nomes das áreas não ficam aqui: vêm de
/// `AppDestination`.
abstract final class CntLanding {
  static const CntLandingStop partida = (
    name: 'Partida',
    overline: 'Investir é uma travessia',
    title: 'Todo mundo já comprou no topo.',
    lead: 'O que importa é o que você faz depois.',
    body:
        'São cinco momentos, e o app tem um lugar em cada um. O caminhante é '
        'você.',
    hint: 'Role para atravessar',
  );
  static const CntLandingStop euforia = (
    name: 'Euforia',
    overline: '1 · Euforia',
    title: 'Todo mundo está comprando.',
    lead: null,
    body: 'Você sobe junto. Antes do próximo passo, dá para olhar o terreno.',
    hint: null,
  );
  static const CntLandingStop topo = (
    name: 'Topo',
    overline: '2 · Topo',
    title: 'Você comprou aqui.',
    lead: null,
    body:
        'Acontece. O alfinete fica no gráfico, com data e preço, e a carteira '
        'passa a ter memória.',
    hint: null,
  );
  static const CntLandingStop arrependimento = (
    name: 'Arrependimento',
    overline: '3 · Arrependimento',
    title: 'Dá vontade de vender tudo.',
    lead: null,
    body: 'O vale é onde se decide pior. Aqui o app troca o susto por leitura.',
    hint: null,
  );
  static const CntLandingStop paciencia = (
    name: 'Paciência',
    overline: '4 · Paciência',
    title: 'Quem ficou seguiu aportando.',
    lead: null,
    body: 'Enquanto a linha não volta, a renda chega. E dá para contar.',
    hint: null,
  );
  static const CntLandingStop novoTopo = (
    name: 'Novo topo',
    overline: '5 · Novo topo',
    title: 'O topo antigo ficou para trás.',
    lead: null,
    body:
        'A Travessia guarda os marcos do caminho: o que você fez, não quanto '
        'ganhou.',
    hint: null,
  );
  static const CntLandingStop chegada = (
    name: 'Chegada',
    overline: 'Sua vez',
    title: 'A sua linha começa aqui.',
    lead: null,
    body:
        'O caminho acima é o de todo mundo. O seu fica guardado depois de '
        'entrar.',
    hint: null,
  );

  // Acesso.
  static const enter = 'Entrar';
  static const access =
      'Use a conta Google autorizada. O acesso é por convite. Sua carteira é '
      'privada, e só você a vê.';
  static const enterWithGoogle = 'Entrar com Google';
  static const entering = 'Entrando…';
  static const tour = 'Conhecer o app';

  /// Nome da faixa para o leitor de tela, e de cada parada nela.
  static const strip = 'Momentos da travessia';
  static String stopLabel(int number, int total, String name) =>
      'Parada $number de $total, $name';

  // O que vale para o app inteiro e não tem tela no menu.
  static const everywhere = 'Em todo o app';
  static const importar = (
    name: 'Importação e exportação',
    subtitle: 'Planilha para dentro, arquivo para fora',
  );
  static const privacidade = (
    name: 'Privacidade e aparência',
    subtitle: 'Valores ocultos, temas e conta',
  );
  static const widget = (
    name: 'Widget no Android',
    subtitle: 'A carteira na tela inicial',
  );
}
