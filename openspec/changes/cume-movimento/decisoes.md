# Decisões

Respondidas pelo responsável em 30/12/2026, por questionário.

| # | Pergunta | Resposta |
|---|---|---|
| P-01 | Quem encolhe ao pressionar | Só cards e linhas de lista. Linha de tabela densa só muda de cor. Botões pequenos param de encolher |
| P-02 | Hover | 90 ms (`instant`) em todo alvo, como o documento já diz |
| P-03 | Entrada dos 17 desenhos próprios e do `CntSparkline` | Animar os principais: treemap, cascata e desvio, com medição de quadros. Os demais ficam registrados como "aparecem prontos" |
| P-04 | Exceções sem registro | Os laços e demais exceções da Travessia ficam, escritos em `padroes.md`. Importar/Exportar troca direto e perde o gesto de arrastar entre abas |

## Como aplicar P-01

- **Tabela densa:** linha de `CntTable` e de `CntDataGrid`, e a Tabela de Meus ativos. Só cor.
- **Linha de lista:** linha clicável fora desses dois componentes (posição em Meus ativos, classe, pendência, resultado de busca quando não é tabela). Encolhe.
- **Não encolhem:** todo alvo que não é card nem linha (marca, conta, página, trilha, controle de série, ajuda, origem do dado, "Mais N colunas", ano).

Caso que não se encaixe em nenhum dos três vira pergunta, e não escolha do executor.

## Perguntas em aberto

Nenhuma. O que aparecer durante a execução entra aqui, com a recomendação de quem achou.
