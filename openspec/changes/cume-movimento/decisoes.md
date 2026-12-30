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

## Como aplicar P-01

- **Tabela densa:** linha de `CntTable` e de `CntDataGrid`, e a Tabela de Meus ativos. Só cor.
- **Linha de lista:** linha clicável fora desses dois componentes (posição em Meus ativos, classe, pendência, resultado de busca quando não é tabela). Encolhe.
- **Não encolhem:** todo alvo que não é card nem linha (marca, conta, página, trilha, controle de série, ajuda, origem do dado, "Mais N colunas", ano).

Caso que não se encaixe em nenhum dos três vira pergunta, e não escolha do executor.

## Perguntas em aberto

O que aparecer durante a execução entra aqui, com a recomendação de quem achou.

| # | Onda | Pergunta | O que está no código | Recomendação |
|---|---|---|---|---|
| Q-01 | 1 | O lugar reservado da seta tira 22 px de toda linha clicável. As manchetes da Visão geral quebram antes, e a página cresce 86 px em 1440, 29 em 2560 e 72 em 390. No toque a seta nunca aparece. Fica assim? | Reservado em toda largura, como P-06 | Manter no ponteiro. Tirar a seta das manchetes, em que o texto vale mais que o sinal |
| Q-02 | 1 | Os 8 px de respiro valem também acima e abaixo? P-07 não diz | Só dos lados. Na vertical, a altura do alvo, sem encobrir o vizinho | Manter. A altura vem de `CntSize` e da densidade; 8 px a mais entrariam na linha vizinha |
| Q-03 | 1 | A faixa de aviso clicável do celular (`CntBanner`) não é card nem linha. Encolhe? | Encolhe, como antes | Não encolher: P-01 deixa a escala só para card e linha de lista |
| Q-04 | 1 | Item de menu e opção do `CntCombobox` são linhas de lista? | Não encolhem, como antes | Manter. São controles, e a camada já se move ao abrir |
