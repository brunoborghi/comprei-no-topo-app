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
| P-24 | Os seis esmaecimentos ainda lineares: palco (`enterRising`), conteúdo da aba da Travessia, ponto de hoje da Linha, rótulos do fim da linha, valor revelado e seta do hover (era Q-08) | A regra de P-16: `enter` no que aparece e `exit` no que some, com teste de cada um. *Decidido por quem coordena, com autorização do responsável de 30/12/2026, a rever por ele.* |
| P-25 | O tooltip dos botões internos do calendário, que é do Material (era Q-09) | Aceito, junto com P-17, e registrado em `padroes.md`. Resolve-se com o calendário próprio, que é proposta separada. *Decidido por quem coordena, com autorização do responsável de 30/12/2026, a rever por ele.* |
| P-26 | Salto da barra lateral ao recolher e expandir (era Q-10) | Corrigir, autorizado pelo responsável em 30/12/2026 (override de Categoria A) |

## Como aplicar P-01

- **Tabela densa:** linha de `CntTable` e de `CntDataGrid`, e a Tabela de Meus ativos. Só cor.
- **Linha de lista:** linha clicável fora desses dois componentes (posição em Meus ativos, classe, pendência, resultado de busca quando não é tabela). Encolhe.
- **Não encolhem:** todo alvo que não é card nem linha (marca, conta, página, trilha, controle de série, ajuda, origem do dado, "Mais N colunas", ano).

Caso que não se encaixe em nenhum dos três vira pergunta, e não escolha do executor.

## Perguntas em aberto

O que aparecer durante a execução entra aqui, com a recomendação de quem achou.

Nenhuma.
