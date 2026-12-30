# Onda 16, frente G: três comportamentos que não cumpriam decisões

30/12/2026.

## 1. Preço longo na lista da carteira (ME-09)

`CntQuoteTile.row` dividia a linha em 3 + 2, e o preço encolhia nos 2/5 dele. Agora o preço mede o que precisa, e o nome fica com o resto. O cenário "Preço na lista da carteira" não mudou de texto e passou a ser cumprido.

- O preço ainda pode encolher num caso extremo: quando não sobram 64 px para o código. Um número cortado enganaria. Nenhum preço testado chega a isso, de 320 a 392 px.
- Em 390 a lista não existe: a tela usa as fichas, que não têm preço. O teste do componente cobre a largura de uma lista nessa janela (358).
- `CntQuoteTile` (cartão) continua a reduzir o preço que não cabe. É usado em índices, "Brasil no exterior" e Visão geral. ME-09 trata só da lista.

## 2. Histórico de rentabilidade em Pendências com valores ocultos

O componente é `ManagementReturnsTable`, e não `CntReturnsTable`. Ele não tem coluna em dinheiro nem em quantidade: não havia o que mascarar. O estado "Rentabilidade oculta" saiu, com o parâmetro `masked` da tabela e de `IssuesView`.

Conferido antes de mostrar:

- **Rentabilidade, Dietz e acumulado** são percentuais sem base em reais. Nenhum leva a um valor em dinheiro, nem a diferença entre os dois métodos. Não há caso como o do Magic Number.
- **Detalhes do cálculo** trazem contagens de ocorrências e de pagamentos e datas sem CDI. Não são quantidade de papéis nem valor. Ficaram visíveis, como as contagens do resto da tela.

## 3. Ações das notas (RI-18)

"Cancelar edição" e "Salvar notas" foram para `CntPageScaffold.footer`. "Redefinir notas para 5" e "Salvo" continuam no cabeçalho do card: o pedido cita só as duas primeiras.

**Metas e notas podem estar em edição ao mesmo tempo.** O editor de metas fica montado fora da vista, e as notas em edição ficam no bloc. As abas nunca aparecem juntas, então o caso só surge ao trocar de aba com uma edição aberta.

- O rodapé abre na aba em edição, como já era nas metas. Se a outra edição também está aberta, aparecem as duas ações, uma embaixo da outra, e a da aba vem primeiro.
- Os dois botões "Cancelar edição" têm o mesmo texto. Cada grupo leva o nome da aba, "Metas" ou "Notas por ativo".
- Na aba Metas, a falha ao salvar as notas aparece no rodapé, porque o aviso dela fica na outra aba. A falha das metas já chega no aviso do app.
- Durante o envio, "Cancelar edição" fica desabilitado enquanto nenhuma outra nota mudar. Antes, sumia.
- Esc não cancelava a edição das notas e continua sem cancelar.
