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

## Como aplicar P-01

- **Tabela densa:** linha de `CntTable` e de `CntDataGrid`, e a Tabela de Meus ativos. Só cor.
- **Linha de lista:** linha clicável fora desses dois componentes (posição em Meus ativos, classe, pendência, resultado de busca quando não é tabela). Encolhe.
- **Não encolhem:** todo alvo que não é card nem linha (marca, conta, página, trilha, controle de série, ajuda, origem do dado, "Mais N colunas", ano).

Caso que não se encaixe em nenhum dos três vira pergunta, e não escolha do executor.

## Perguntas em aberto

O que aparecer durante a execução entra aqui, com a recomendação de quem achou.

- **Q-3.1, entrada do mapa de posições (`CntTreemap`).** As barras crescem de uma base. O mapa não tem base: cada retângulo nasce no lugar, e crescer mudaria a área, que é o dado. Por isso ele continua aparecendo pronto. Opções: (a) revelar da esquerda para a direita, como as linhas, com o recorte que `CntMonthDots` e `CntMiniBars` já usam, em `deliberate`; (b) esmaecer; (c) ficar pronto. **Recomendação: (a)**, porque não cria movimento novo. Medida em [onda-3](achados/onda-3.md).
- **Q-07 (onda 2). O que sobra do Material no calendário com movimento reduzido.** A altura do diálogo ao trocar entre calendário e digitação e a seta do título, ao abrir a lista de anos, levam 200 ms fixos. **Recomendação:** aceitar e registrar em `padroes.md`. O caminho para zerar é um calendário próprio, que é trabalho de outro tamanho.
