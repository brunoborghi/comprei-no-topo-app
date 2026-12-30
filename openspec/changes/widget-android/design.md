# Design: Widget Android (app)

## Decisões do responsável

Respondidas em conversa, em 30/12/2026.

| # | Pergunta | Resposta |
|---|---|---|
| P-01 | Plataforma | Android. Uso pessoal por enquanto |
| P-02 | O que aparece primeiro | A variação do dia |
| P-03 | Um widget ou vários | Um só, que muda com o dia e o horário |
| P-04 | Depois do fechamento | Proventos a receber. Fato relevante depois, em outra mudança |
| P-05 | Direção visual | "Número e linha" (direção A do estudo) |
| P-06 | Cor do número principal | Colorido pelo sinal: `positive`, `negative`, e `textPrimary` no zero |

## D0. Prova em aparelho

Antes de tudo, um widget mínimo num aparelho Android real, com três perguntas:

1. O Flutter consegue desenhar o widget como imagem com `Bricolage Grotesque` e `IBM Plex Sans`, nítido na densidade do aparelho?
2. Isso funciona na tarefa em segundo plano, com o app fechado?
3. O token do Firebase renova nessa tarefa, e a chamada a `/api/auth/me` e à rota de retrato passa?

O resultado vai para `prova.md` nesta pasta. Um "não" em 1 ou 2 abre Q-01.

## D1. Anatomia (4 × 2)

Medidas do estudo, em px lógicos, todas da escala do Cume.

| Parte | Regra |
|---|---|
| Superfície | `canvas`, borda `borderSubtle` de 1, raio `CntRadius.overlay` (24), preenchimento `x4` (16) |
| Cabeçalho | `CntBrandMark` no peso micro (18), rótulo do momento em `overline` (`textSecondary`), hora do dado em `caption` (`textTertiary`) |
| Número | Variação em `hero` de celular (36), `wdth` 96, cor por P-06. Sempre com sinal; menos tipográfico |
| Apoio | Valor em reais em `label`, `textSecondary` |
| Linha | 148 × 72. Série de 30 dias em `primary` com 2 px, nível do topo tracejado (`topLevel`) com o rótulo "TOPO" em `axis`, ponto de chegada (`CntSize.endDot`). Sem área, sem gradiente |
| Faixa | Divisor `borderFaint`, depois uma linha em `caption` com dois dados nas pontas |

O widget é um componente do núcleo, desenhado só com `context.cnt`, `context.cntText` e os tokens. Nenhum literal novo entra no inventário de `tool/design/literals_check.cjs`.

A linha reaproveita o desenho de `CntPinChart`. Se ele não aceitar o tamanho, a tarefa 2.3 para e pergunta antes de criar outro desenho.

## D2. Momentos

O retrato da API traz `cards`, cada um com janela e prioridade. O widget mostra o cartão válido de maior prioridade no relógio do aparelho.

| Cartão | Rótulo | Hora | Número | Faixa |
|---|---|---|---|---|
| `agenda` | Ontem | Fechado | Variação do último pregão | Pagamento de hoje · data-com de hoje |
| `movers` | Hoje | Hora do dado | Variação do dia | Maior alta · maior queda, com ícone |
| `income` | Hoje | Fechado | Variação do dia, fechada | A receber · próximo crédito |
| `week` | Semana | Dia do último pregão | Variação da semana | Do topo · proventos da semana |
| `peak` | o do momento | o do momento | o do momento | Novo topo, com o valor · data do topo anterior |

Tocar na faixa passa para o próximo cartão da lista e volta ao automático na próxima troca de janela. A troca de janela é agendada no aparelho e não espera a atualização de rede.

## D3. Estados

| Estado | O que aparece |
|---|---|
| Dado antigo (`asOf` de outro dia, ou mais de uma hora no pregão) | A hora vira "Dado de 29 dez, 17:55" em `warning`. O número continua |
| Sem dado (primeiro uso, sessão expirada, falha sem retrato guardado) | Rótulo "Sem dado", travessão no número, "Abra o app para atualizar" na faixa. Sem linha |
| Zero | Número em `textPrimary`, sem cor de ganho nem de perda |
| Variação parcial (`day.partial`) | O número leva a marca de estimativa do sistema |
| Valores ocultos | Some o dinheiro do apoio e da faixa. Percentual, ticker, data e linha ficam. Nada muda de tamanho |
| Tema | Segue o tema escolhido no app. Alto contraste usa as cores de alto contraste |

## D4. Dados e atualização

- Camadas: `features/home_widget/` com `domain` (retrato, cartões, escolha do cartão pelo relógio), `data` (leitura da rota, retrato guardado no aparelho) e `presentation` (o componente e a ponte com o Android).
- A escolha do cartão é função pura de (retrato, agora), com teste.
- Atualiza ao abrir o app, ao voltar para o primeiro plano e na tarefa periódica. Envia o `ETag` e aceita `304`.
- O retrato guardado fica no armazenamento privado do app, por titular, e é apagado ao sair da conta. O widget volta para "Sem dado".
- Toque no número: rota da Visão geral.

## D5. Acessibilidade

A imagem leva como descrição a frase de leitura do momento, montada dos mesmos dados (por exemplo: "Hoje, carteira em alta de 1,24%, às 14:32. Maior alta WEGE3, maior queda PETR4."). Com valores ocultos, a frase não diz dinheiro. Alvos de toque: o widget inteiro tem duas áreas, ambas acima de 44.

## Perguntas em aberto

- **Q-01. Se a imagem não puder ser desenhada em segundo plano.** Opções: (a) texto nativo com a fonte do sistema, perdendo a tipografia do Cume; (b) imagem só quando o app abre, e texto nativo entre uma abertura e outra; (c) esperar. **Recomendação:** decidir com o resultado de D0 na mão.
- **Q-02. Canto.** O estudo usa 24 (`CntRadius.overlay`). O Android pode impor o arredondamento do lançador, de até 28. **Recomendação:** aceitar o do sistema onde ele se impõe e manter 24 onde não.
- **Q-03. Escala de texto.** A imagem não cresce com a escala do sistema. O estudo mostra o caso a 130% cabendo com a linha menor. **Recomendação:** redesenhar a imagem com a escala do sistema, com teto de 130%.
- **Q-04. Valores ocultos próprios.** Hoje a proposta segue a preferência do app. Um interruptor só do widget pede uma tela de configuração. **Recomendação:** seguir o app nesta mudança.
- **Q-05. Alfinete.** Depende de Q-01 da API. Sem resposta, a primeira versão sai sem alfinete.
