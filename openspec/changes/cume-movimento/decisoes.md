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

## Como aplicar P-01

- **Tabela densa:** linha de `CntTable` e de `CntDataGrid`, e a Tabela de Meus ativos. Só cor.
- **Linha de lista:** linha clicável fora desses dois componentes (posição em Meus ativos, classe, pendência, resultado de busca quando não é tabela). Encolhe.
- **Não encolhem:** todo alvo que não é card nem linha (marca, conta, página, trilha, controle de série, ajuda, origem do dado, "Mais N colunas", ano).

Caso que não se encaixe em nenhum dos três vira pergunta, e não escolha do executor.

## Perguntas em aberto

O que aparecer durante a execução entra aqui, com a recomendação de quem achou.

| # | Onda | Pergunta | O que está no código | Recomendação |
|---|---|---|---|---|
| P-12 | 1 | Quatro mudanças aparecem sem o ponteiro: ajuda de 24 para 32 de largura; "Maior alta" e "Maior queda" no meio da altura do alvo; recuo de 12 na tabela de dados do gráfico; 4 px nas pontas da legenda que rola. Aceita? | As quatro no lugar. O responsável pediu para ver as imagens antes de responder | Aceitar. Sem elas o realce cola no texto ou é cortado pela rolagem |
| Q-05 | 1 | A especificação viva da Tabela diz "linhas de 32 px" (`shell-and-design-system`, Meus ativos). Com P-10 a linha tem 36. O texto muda? | 36: o logo de 20 com 8 acima e abaixo. O requisito não foi reescrito | Trocar 32 por 36 no requisito, nesta mudança. Cabem cerca de 11% menos linhas |
| Q-06 | 1 | A seta de `CntActionLink` anda 2 px no hover e para a 10 da borda. P-07 pede 12. Vale parada ou também no fim do passo? | O passo de 2 px é anterior a esta mudança e ficou. O teste de medida desconta 2 px só nesse componente | Aceitar. A seta parada está a 12, e o passo é o sinal do link |
