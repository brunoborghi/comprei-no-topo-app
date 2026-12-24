# Revisão visual da biblioteca

[Comparar as quatro versões](http://127.0.0.1:51937/revisao/index.html#15). Selecione o grupo e o exemplo. Cada imagem tem um link para interagir no Widgetbook. A captura cobre o estado inicial no viewport. Abra o exemplo para testar menus, estados transitórios, conteúdo abaixo da dobra e teclado.

A biblioteca reúne 39 exemplos nos oito grupos. Os cinco pilotos de busca continuam separados da matriz. Os temas Papel quente e Grafite sóbrio mantêm a identidade do produto. A adaptação usa as referências de [botões](https://carbondesignsystem.com/components/button/style/), [campos](https://carbondesignsystem.com/components/text-input/style/), [navegação](https://carbondesignsystem.com/components/breadcrumb/usage/), [avisos](https://carbondesignsystem.com/components/notification/usage/) e [diálogos](https://carbondesignsystem.com/components/modal/usage/) do Carbon.

| Grupo e exemplos | Roteiro de inspeção |
|---|---|
| 01 Fundamentos · 1–3 | Compare superfícies e bordas nos dois temas. Verifique alinhamento de números tabulares, hierarquia da IBM Plex Sans e intervalos de espaçamento. |
| 02 Ações · 4–6 | Abra o menu e percorra os botões pelo teclado. Confira foco de 2 dp, indicador inferior de seleção nas abas, contraste e área de toque na densidade compacta. |
| 03 Formulários · 7–9 | Experimente zero, texto e 12,50. Confira linha de erro e recuperação, seleção, data, checkbox, rádio e switch. Observe o espaço entre rótulo e controle. |
| 04 Dados financeiros · 10–11 | Compare negativo, zero e N/D. Alterne a máscara e confira se o valor fica protegido sem deslocar os demais controles. |
| 05 Visualização · 12–26 | Compare cabeçalho e ações da tabela com os cartões mobile. Percorra páginas e confira página atual e limites. Siga o roteiro de gráficos abaixo. |
| 06 Navegação · 27 | Confira hierarquia com separador /, item selecionado, abertura e fechamento do menu em largura reduzida. |
| 07 Feedback · 28–38 | Confira alerta e recuperação, carregamento, vazio, falha inicial, erro de atualização e atualização em curso. Nos exemplos 34 a 38 alterne Carregando e Conteúdo e teste pausa e redução de movimento. Diferencie falha inicial de falha com dados disponíveis. |
| 08 Sobreposições · 39 | Abra diálogo, painel e folha. Verifique título, fechamento, rolagem e acesso às ações no telefone. |

## Gráficos

Referências de [estrutura](https://carbondesignsystem.com/data-visualization/chart-anatomy/) e [paletas](https://carbondesignsystem.com/data-visualization/color-palettes/). O leitor de valores e a lista de dados permitem consultar séries sem depender de hover. Nos gráficos cartesianos com mais de seis pontos, amplie e percorra a janela. Confira a escala vertical e a data da seleção antes e depois. Alterne entre gráfico e dados e selecione uma linha.

- 15–16 · Patrimônio e retorno. Compare a série principal com referências tracejadas, distinguindo CDI de Ibovespa. Confira extremos sem suavização artificial.
- 17 · Alocação. Confira correspondência entre fatia e legenda. Uma posição zerada não deve ganhar área.
- 18–20 · Renda mensal, anual e comparativo. Verifique legibilidade das barras estreitas, mês absoluto ao ampliar e anos fornecidos pela carteira.
- 21–23 · Fundamentos, Focus e FIRE. Confira a linha de zero, as interrupções de série para dados ausentes e a leitura da projeção.
- 24–25 · Curva de juros e fluxo de investidores. Confira vencimentos, categorias e sinais com os mesmos controles de consulta.
- 26 · Minigráficos. Confira a ordem real das observações mesmo quando o retorno é negativo. Histórico insuficiente exibe travessão.

## Reprodução na raiz do app

```sh
flutter test --no-pub --dart-define=CAPTURE_CATALOG=true test/widgetbook/carbon_matrix_test.dart
flutter build web --no-pub --target lib/widgetbook/main.dart --output build/widgetbook-pilot --no-web-resources-cdn --no-wasm-dry-run
dart tool/carbon_review.dart
python -m http.server 51937 --bind 127.0.0.1 --directory build/widgetbook-pilot
```

Gere a galeria após cada build. O servidor só precisa ser iniciado se a porta estiver livre. As 156 imagens locais usam dados de demonstração e fontes da aplicação em 390 × 844 e 1200 × 900, nos dois temas. Os testes verificam renderização e exceções de layout. A inspeção humana foi amostral. A homologação autenticada dos cinco fluxos segue pendente.

## Arredondamento

Em Fundamentos → Espaçamento e bordas, compare os raios de 6 dp nos elementos compactos, 8 nos controles, 10 nos painéis, 14 nos cartões e 18 nos diálogos e topo das folhas. A célula de ordenação continua retangular para preencher a coluna.
