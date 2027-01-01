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
        'Acontece. O alfinete marca a data no gráfico, e a carteira passa a ter '
        'memória.',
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

  /// O primeiro item do foco, visível só com ele.
  static const skip = 'Pular para o acesso';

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

// ---------------------------------------------------------------------------
// Índice e painel de detalhe (`design.md` D7).

/// O que uma área resolve, no painel de detalhe.
typedef CntLandingDetail = ({String body, List<String> points});

/// Os textos do índice e do painel de detalhe. Cada afirmação foi conferida com
/// a spec e com o código da área; o que caiu do protótipo está no fim de
/// `design.md`. O que a área faz mudou: o texto dela aqui muda junto.
abstract final class CntLandingGuide {
  static const title = 'Tudo que o app faz';
  static const support =
      'As mesmas áreas que você encontra no menu depois de entrar. Toque em '
      'qualquer uma para ver o que ela resolve.';
  static const footer =
      'Acesso por convite. Sua carteira é privada, e só você a vê.';

  static const CntLandingDetail visaoGeral = (
    body:
        'A primeira tela depois de entrar. Abre com uma frase calculada pela '
        'sua carteira.',
    points: [
      'Patrimônio, valor investido e resultado sobre o custo',
      'Rentabilidade, maior patrimônio e distância do topo',
      'Blocos na ordem da visão Técnica ou Fundamentos, ou na que você montar',
    ],
  );
  static const CntLandingDetail bussola = (
    body:
        'O app calcula o que mudou na carteira e o que merece atenção. A IA '
        'explica o que o cálculo achou, e não recomenda compra nem venda.',
    points: [
      'Achados de concentração, desvio da meta, renda e risco',
      'Carta da semana e perguntas prontas, respondidas por cálculo',
      'Espelho das suas compras e "E se": os mesmos aportes no CDI e no '
          'Ibovespa',
    ],
  );
  static const CntLandingDetail ativos = (
    body:
        'Cada compra fica alfinetada no gráfico do ativo, na data em que '
        'aconteceu. Inclusive aquela.',
    points: [
      'Raio-X do ativo: fundamentos, resultados, notícias e a sua tese',
      'Colunas que mudam com a visão, Técnica ou Fundamentos',
      'Tabela densa, com teclado, em tela larga',
    ],
  );
  static const CntLandingDetail proventos = (
    body:
        'A renda que chega enquanto a linha não volta: dividendos, JCP e '
        'rendimentos, por mês e por ativo.',
    points: [
      'Recebido e a receber, sem misturar os dois',
      'Maiores pagadores, por valor, DY ou Yield on Cost',
      'Mapa do ano, mês a mês, e comparação entre anos',
    ],
  );
  static const CntLandingDetail extrato = (
    body:
        'Tudo o que entrou e saiu, em ordem de data. É daqui que saem a '
        'posição e o preço médio.',
    points: [
      'Registro de compra, venda, aporte e provento',
      'Desdobramento, grupamento e bonificação ajustam o preço médio',
      'Movimentação errada pode ser corrigida ou excluída',
    ],
  );
  static const CntLandingDetail risco = (
    body:
        'Troca o susto por método: quanto a carteira oscila, onde está '
        'concentrada e para onde pode ir o próximo aporte.',
    points: [
      'Diagrama do Cerrado: a nota que você dá define o peso ideal do ativo',
      'Aporte simulado nos ativos abaixo do peso ideal, sem vender',
      'Volatilidade, Sharpe, correlação e a maior queda',
    ],
  );
  static const CntLandingDetail pendencias = (
    body:
        'O app diz quando um dado está estimado ou faltando, em vez de mostrar '
        'um número bonito e errado.',
    points: [
      'O que pede a sua conferência, com o passo a seguir',
      'O que se atualiza sozinho, sem ação sua',
      'Histórico de rentabilidade, com os meses estimados marcados',
    ],
  );
  static const CntLandingDetail mercado = (
    body:
        'Gráfico de velas com indicadores e o tempo que falta para a vela '
        'fechar, para olhar antes de decidir.',
    points: [
      'Ações da B3 e dos Estados Unidos, e cripto',
      'Ibovespa, IFIX, S&P 500, dólar e Bitcoin como referência',
      'As suas compras e o preço médio sobre as velas',
    ],
  );
  static const CntLandingDetail panorama = (
    body:
        'O contexto em um lugar só: o que saiu na imprensa, o que o mercado '
        'projeta e o que vem na agenda.',
    points: [
      'Notícias, com filtro pelos ativos da sua carteira',
      'Boletim Focus, juros e inflação',
      'Tesouro Direto, fluxo de investidores na B3 e calendário',
    ],
  );
  static const CntLandingDetail explorar = (
    body: 'Para estudar o que ainda não está na carteira.',
    points: [
      'Busca com filtros em ações, fundos imobiliários, fundos listados e '
          'ações dos Estados Unidos',
      'Comparador de até quatro ativos, lado a lado',
      'Alertas de preço, de variação no dia e de provento anunciado',
    ],
  );
  static const CntLandingDetail fire = (
    body:
        'Um simulador da distância até a renda cobrir o custo de vida. É '
        'conta, não promessa.',
    points: [
      'Patrimônio alvo pela renda mensal que você quer',
      'Prazo em três cenários, conforme o aporte e o retorno',
      'Magic Number: quantas cotas pagam mais uma por mês',
    ],
  );
  static const CntLandingDetail travessia = (
    body:
        'O registro do caminho. Os marcos premiam comportamento, nunca '
        'resultado nem giro. Não há confete: o app lembra e fala pouco.',
    points: [
      'Linha do patrimônio, com os marcos alfinetados mês a mês',
      'Topos: as compras perto da máxima, em travessia e superadas',
      'Renda, hábitos e a retrospectiva do ano',
    ],
  );
  static const CntLandingDetail ir = (
    body:
        'O que a declaração pede, separado por ano. É um cálculo auxiliar: não '
        'substitui a apuração oficial.',
    points: [
      'Vendas em bolsa por mês, com a isenção e o imposto estimado',
      'Bens e direitos em 31 de dezembro',
      'Rendimentos isentos e de tributação exclusiva',
    ],
  );
  static const CntLandingDetail importar = (
    body:
        'Traga o histórico em XLSX, CSV ou JSON. O arquivo é lido no seu '
        'aparelho, e nada é gravado antes da sua revisão.',
    points: [
      'Em planilha desconhecida, a IA identifica as colunas sem receber os '
          'valores',
      'Linhas novas, repetidas e em conflito separadas na revisão',
      'Exportação em Excel, CSV e JSON',
    ],
  );
  static const CntLandingDetail privacidade = (
    body:
        'Um toque esconde dinheiro e quantidade nas telas do app. Percentuais '
        'e dados de mercado continuam visíveis.',
    points: [
      'Tema escuro, claro e alto contraste',
      'Entrada com a conta Google, por convite',
      'A carteira é privada, e só você a vê',
    ],
  );
  static const CntLandingDetail widget = (
    body:
        'A variação do dia e a linha dos últimos 30 dias na tela inicial, sem '
        'abrir o app.',
    points: [
      'Faixa que muda com a hora: pregão, proventos a receber e novo topo',
      'Atualiza em segundo plano, com o tema e os valores ocultos do app',
      'Toque na variação para abrir a Visão geral',
    ],
  );
}
