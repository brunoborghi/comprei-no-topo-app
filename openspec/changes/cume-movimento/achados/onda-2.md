# Achados, Onda 2 (camadas e rotas)

30/12/2026. Tarefas 2.1 a 2.7.

## Conferir

- **O tooltip dos botões de ícone continua com o movimento do Material.** `CntIconButton` (`lib/core/widgets/cnt_button.dart`) passa o texto a `IconButton(tooltip:)`, que monta o `Tooltip` do Material: esmaece em 150 e 75 ms, sem crescer, e não lê o movimento reduzido do app. É o tooltip mais comum das telas. A auditoria citou só `CntTooltip`, e o arquivo não é desta onda nem de outra. Correção: `CntIconButton` envolve o `IconButton`, sem `tooltip:`, num `CntTooltip`. O cenário "Calendário, tooltip e botão com movimento reduzido" da especificação só se cumpre inteiro com ela.
- **Resto do Material dentro do calendário**, com 200 ms fixos e fora do alcance do app:

| O que | Quando aparece |
|---|---|
| A altura do diálogo | Ao trocar entre calendário e digitação. O calendário do Extrato não tem essa troca |
| A seta do título gira | Ao abrir a lista de anos |

  Os botões de ícone do calendário também têm o tooltip do Material. Ver a pergunta em [decisoes.md](../decisoes.md).
- **Voltar arrastando da borda, no iPhone.** Quem solta a página no meio ainda a vê terminar o caminho, também com movimento reduzido. Tirar isso exigiria tirar o gesto.

## Por tarefa

| Tarefa | O que mudou |
|---|---|
| 2.1 | `CntPageRoute` herda da rota do Material e zera a duração com movimento reduzido. A preferência é lida ao entrar e de novo ao sair. `material_check.cjs` conta `MaterialPageRoute` em todo o `lib`. O inventário tem cinco, todos do catálogo e das prévias em `lib/widgetbook`; nas telas, na moldura e no núcleo, zero |
| 2.2 | `CntTooltip` usa `RawTooltip`, do Flutter, com as medidas de `TooltipTheme`. O foco por teclado, o Esc, o toque longo e a espera de 380 ms continuam. Cresce a partir do ponto mais perto do gatilho |
| 2.3 | A lista fecha em `fast` com o conteúdo que tinha. Sem isso, a escolha esvaziava as sugestões e "Nada encontrado" piscava na saída. `onOpenChanged` avisa no começo da saída, e não no fim |
| 2.4 | `showCntCalendar` monta o `DatePickerDialog` dentro de `showCntDialog`. A passagem de mês vira salto por uma física de rolagem com tolerância infinita na horizontal, porque a duração é fixa no Material |
| 2.5 | `IndexedStack`, com a aba de Exportar montada só na primeira visita |
| 2.6 | A volta da folha usa `slow` e `enter`, na proporção do que falta. O véu usa `enter` |

`ledger_date_range.dart` não mudou: já abria por `showCntCalendar`.

## Escolhas sem decisão escrita

- **`slow` na volta da folha.** O desenho pede `CntMotion.of` e não diz a duração. É a de "Abrir folha inferior", a mesma viagem.
- **Folha puxada até o fim com movimento reduzido.** O Material a lançaria para baixo. Ela fica no lugar até a rota fechar, ou até a pergunta de descarte.
- **O véu com `enter` vale também para o diálogo,** porque a rota é uma só.
- **Mês arrastado e solto devagar** encaixa na hora com movimento reduzido. Com impulso, segue o impulso do dedo.
- **`AutomaticKeepAliveClientMixin`** ficou em `smart_import_tab.dart` e `transfer_export_tab.dart`. Não faz mais efeito e pode sair. Os dois arquivos não eram desta onda.

## Não conferido

- O app no navegador, no Android e no iOS. Tudo foi visto por teste de widget.
- O gesto de voltar do iPhone descrito acima: conclusão da leitura do código do Flutter.

## Imagens de referência

Nenhuma muda. As imagens foram geradas no Windows, numa cópia à parte, com a base e com o ramo, e comparadas byte a byte: todas iguais.
