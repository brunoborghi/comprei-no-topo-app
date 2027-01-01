# Proposta: Organizar telas (app)

Primeira etapa da hiperpersonalização do Comprei no Topo. Decisões do titular em 01/01/2027, registradas em `design.md`, seção "Decisões".

## Por quê

Cada investidor lê a carteira de um jeito. Quem vive de renda quer proventos no topo; quem acompanha preço quer rentabilidade e risco. Hoje o app oferece duas ordens prontas (as visões Técnica e Fundamentos) e a escolha de colunas da Tabela. Fora isso, a ordem das telas é a que o app decidiu.

Esta mudança deixa a pessoa organizar qualquer tela: mover blocos, ocultar os que não usa e mudar a largura deles, arrastando. O estudo está em `referencias.md`.

## O que muda

1. **Modo Organizar em todas as telas.** Ícone discreto "Organizar" na linha do título a partir de 768 px, comando na barra de comandos e, no celular, toque longo no título de um bloco. No modo, cada bloco ganha alça, menu e alça de largura. A tela mostra Desfazer, Restaurar padrão, Cancelar e Concluir.
2. **Mover, ocultar e mudar largura.** Larguras: terço, meia, dois terços e inteira, numa grade de 12 colunas. Terços só a partir de 1200 px. No celular todo bloco ocupa a largura toda.
3. **Além dos blocos:** ordem das abas, ordem dos indicadores da faixa de KPIs, ordem das colunas da Tabela de Meus ativos e a navegação (ordem dos itens e quais telas ficam na barra inferior do celular).
4. **Guardado na conta, por tamanho de tela.** Um arranjo para celular (menos de 768 px) e outro para tela larga. Fica no perfil do Firestore e acompanha a pessoa entre aparelhos.
5. **A visão é o ponto de partida.** Nas telas que mudam com a visão, cada visão tem o próprio arranjo. "Restaurar padrão" volta à ordem original daquela visão.
6. **A regra "a visão não esconde dado" passa a valer só para o app.** O app nunca oculta por conta própria. A pessoa pode ocultar, e o bloco oculto continua alcançável.

## O que não muda

- Quem nunca organiza vê o app de hoje, sem diferença de pixel. As imagens de referência das telas não mudam.
- Ficam fixos: avisos, frase de abertura e valor principal da tela, no topo. Os passos 1, 2 e 3 do Imposto de Renda e os itens de Pendências mantêm a sequência. A Administração fica fora.
- Rotas, aba na URL, máscara de valores, visões Técnica e Fundamentos (continuam no aparelho) e o conteúdo de cada bloco.
- Nenhum cálculo, nenhuma rota HTTP nova e nenhum pacote novo.
- Não entram: arranjos com nome, blocos novos para adicionar de uma galeria, altura livre de bloco, sugestão automática de arranjo e ocultar item da navegação. São candidatos à etapa seguinte.

## Dependências

- **API, mudança de mesmo nome (`organizar-telas` em `comprei-no-topo-api`):** as regras do Firestore recusam campo novo em `/users/{uid}` (`hasOnly`). A Onda 0 da API libera o campo `layout`, e a Onda 0 do app só vai para produção depois de as regras serem publicadas. O que o app precisa saber dela está em `api.md`.
- Mudanças ativas que mexem nas mesmas telas (`brapi-acompanhamento`, `brapi-fundamentos`, `patrimonio-diario`, `pendencias-da-carteira`, `recargas-e-configuracao`, `meses-estimados-do-ativo`): cada trilha da Onda 1 confere `origin/main` antes de começar e declara os blocos que existirem naquele dia.

## Medição

A regra `.agents/rules/10-product-analytics.md` entrou em 01/01/2027, com esta mudança já em andamento, e o código de medição só nasce na onda 1 de `medicao-de-produto`. Por isso nada é medido aqui.

- **Pergunta:** quantas pessoas organizam uma tela, em quais telas, e quantas voltam ao padrão?
- **A acrescentar ao catálogo de `medicao-de-produto`, que ainda não cita o modo Organizar:** abrir, concluir e descartar o modo, com a tela; restaurar na Conta; e a dica vista. Os nomes saem do catálogo. `ArrangeTipCubit`, `ArrangeCubit` e `LayoutCubit` entram em `coverage.json`.

## Riscos

| Risco | Como tratamos |
|---|---|
| Pouca gente usa (`referencias.md`, item 1) | O padrão não piora. O custo fica concentrado num componente de `core`; cada tela só declara os blocos |
| A pessoa esconde algo e esquece | Linha "N blocos ocultos" no fim da tela, busca e caminhos continuam achando o bloco, "Restaurar padrão" |
| Gráfico ilegível numa largura estreita | Cada bloco declara a menor largura. O que não cabe desce para a linha seguinte |
| Perda de estado ao mover (velas, metas em edição, conferência do IR) | Blocos com chave global, movidos sem remontar. Teste por tela |
| Queda de desempenho no arraste | Rascunho local, gravação só no Concluir, conteúdo do bloco não se reconstrói ao arrastar. Medição na Onda 2 |
| Arranjo de um titular aparecer para outro no mesmo aparelho | Cópia local por titular. Teste de troca de conta A → sair → conta B |
| Conferência visual de todos os blocos em quatro larguras | Feita por tela na Onda 1, com imagens de referência das larguras permitidas de cada bloco |
