# Decisões

Respondidas pelo responsável em 30/12/2026, por questionário.

| # | Pergunta | Resposta |
|---|---|---|
| P-01 | Quem encolhe ao pressionar | Só cards e linhas de lista. Linha de tabela densa só muda de cor. Botões pequenos param de encolher |
| P-02 | Hover | 90 ms (`instant`) em todo alvo, como o documento já diz |
| P-03 | Entrada dos 17 desenhos próprios e do `CntSparkline` | Animar os principais: treemap, cascata e desvio, com medição de quadros. Os demais ficam registrados como "aparecem prontos" |
| P-04 | Exceções sem registro | Os laços e demais exceções da Travessia ficam, escritos em `padroes.md`. Importar/Exportar troca direto e perde o gesto de arrastar entre abas |
| P-05 | Realce colado no conteúdo | O realce cresce para fora do conteúdo. O texto continua alinhado ao card e nada muda de lugar sem o ponteiro |
| P-06 | Seta que a linha de tabela desenha no hover | Lugar reservado, e não é desenhada quando a linha já tem seta própria |
| P-07 | Regra de respiro | Aprovada: 8 px (`x2`) no mínimo entre o realce e o conteúdo, 8 px entre seta e texto, 12 px (`x3`) entre seta e borda, com teste que mede. Os sete casos de 4 a 6 px sobem para 8 |
| P-08 | Onde entram respiro e setas | Na onda 1 desta mudança |
| P-09 | O lugar reservado da seta tira 22 px de toda linha clicável (era Q-01) | Manter como está: em toda linha e em toda largura, inclusive nas manchetes e no toque. A página um pouco mais alta é aceita |
| P-10 | Os 8 px valem acima e abaixo? (era Q-02) | Também na vertical, em hover, pressão, foco e seleção. O alvo baixo ganha altura, e listas e tabelas ficam mais altas. O realce não cobre a linha vizinha |
| P-11 | Faixa de aviso do celular, item de menu e opção de combobox (eram Q-03 e Q-04) | Nenhum encolhe |
| P-12 | Quatro mudanças visíveis sem o ponteiro (ajuda de 24 para 32 de largura; "Maior alta" e "Maior queda" no meio da altura do alvo; recuo de 12 na tabela de dados do gráfico; 4 px nas pontas da legenda que rola) | Aceitas as quatro, depois de ver as imagens |
| P-13 | Linha da Tabela de Meus ativos com o respiro vertical (Q-05) | 36 px. A especificação passa a dizer 36 |
| P-14 | Passo de 2 px da seta do link de ação no hover (Q-06) | Fica. A medida de 12 px vale com a seta parada |
| P-15 | Crescimento dos alvos e das páginas com o respiro vertical | Mantido como medido na onda 1 |
| P-16 | Os quatro esmaecimentos que a onda 4 deixou lineares (opacidade de `dropIn`, divisor do painel, fundo do realce de `CntRollingNumber` e onda de `CntEndDot`) | Curva que o tema já publica, com teste de cada um |
| P-17 | O que sobra do Material no calendário com movimento reduzido (era Q-07) | Aceitar os dois movimentos fixos de 200 ms e registrar a exceção em `padroes.md`. Um calendário próprio vira proposta separada |
| P-18 | Tooltip de `CntIconButton` | Usar `CntTooltip` no lugar do tooltip do Material |
| P-19 | Voltar arrastando da borda, no iPhone, com movimento reduzido | Conferir com teste. Se a página solta no meio desliza, corrigir em `CntPageRoute`, sem desligar o gesto |
| P-20 | Entrada do mapa de posições (era Q-3.1) | Revelar da esquerda para a direita, uma vez, em `deliberate`, com o recorte que o app já usa. Crescer mudaria a área, que é o dado |
| P-21 | A cascata deixou o quadro que monta a Independência 4,5 ms mais lento na mediana (223,6 para 228,1), num quadro que varia até 86 ms entre rodadas da mesma versão | A entrada fica. O limite de 2 ms no p95 vale para o rolar e para os quadros depois da montagem |
| P-22 | A rosca refaz a entrada ao sair de uma lista preguiçosa e voltar? | Confirmar com teste e proteger como os outros gráficos |
| P-23 | Camada de pintura por seção em `CntPageScaffold` com coluna lateral, com ganho medido abaixo do ruído | Aplicar, com teste de que rolar não repinta as seções |

## Como aplicar P-01

- **Tabela densa:** linha de `CntTable` e de `CntDataGrid`, e a Tabela de Meus ativos. Só cor.
- **Linha de lista:** linha clicável fora desses dois componentes (posição em Meus ativos, classe, pendência, resultado de busca quando não é tabela). Encolhe.
- **Não encolhem:** todo alvo que não é card nem linha (marca, conta, página, trilha, controle de série, ajuda, origem do dado, "Mais N colunas", ano).

Caso que não se encaixe em nenhum dos três vira pergunta, e não escolha do executor.

## Perguntas em aberto

O que aparecer durante a execução entra aqui, com a recomendação de quem achou.

- **Q-08 (onda 5). Os esmaecimentos que seguem lineares fora dos quatro de P-16.** São seis: a troca de tela do palco (`enterRising`, em `cnt_entrance.dart`), o conteúdo da aba da Travessia (`journey_content.dart`), o ponto de hoje da Linha (`cnt_journey_chart.dart`), os rótulos do fim da linha (`cnt_chart_frame.dart`), a máscara de valores (`cnt_mask.dart`) e a seta do hover (`cnt_table.dart`). **Recomendação:** `enter` nos seis, com teste, como em P-16.
- **Q-09 (onda 5). O tooltip dos botões internos do calendário.** As setas de mês e o botão de digitação são do Material e usam o tooltip dele: 150 ms na entrada e 75 na saída, sem ler a preferência do app. P-17 aceitou só os dois movimentos de 200 ms. **Recomendação:** aceitar junto e resolver no calendário próprio, se ele vier.
- **Q-10 (onda 5). O salto da barra lateral aos 200 px.** Visto no Chrome: ao recolher, os ícones pulam cerca de 65 px para a direita e 17 px para baixo num quadro só, e depois voltam deslizando para a esquerda. Ao abrir, o caminho inverso. **Recomendação:** durante o movimento, manter os ícones na margem esquerda, em vez de centrados na largura do momento, e deixar o botão de recolher no lugar dele até o fim.
