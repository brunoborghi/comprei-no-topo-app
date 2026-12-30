# Desenho

## 1. Fonte

Cada tarefa cita a linha de [auditoria.md](auditoria.md) que a originou, com arquivo e linha. As linhas são do commit `7be17361`: confira no código atual antes de mudar.

## 2. Movimento reduzido no que vem do Material

A preferência do app e a do sistema se juntam em `lib/app/app.dart` e chegam por `MediaQuery`. `CntMotion.of` lê dali. O Material não lê.

- **Página empilhada:** uma rota do sistema em `lib/core/widgets` (por exemplo `CntPageRoute`), que usa a transição da plataforma e, com movimento reduzido, duração zero. Os seis `MaterialPageRoute` passam a usá-la. `material_check.cjs` passa a recusar `MaterialPageRoute` fora dela.
- **Botões:** a duração da cor em `cnt_action_styles.dart` não tem contexto. A saída é o tema receber a preferência quando é montado (dois temas em cache por preferência) ou os botões do sistema lerem `CntMotion.of`. O executor escolhe a que não recria o tema a cada build e registra.
- **Tooltip, calendário, combobox:** ver seção 3.
- **Folha solta no meio e puxar para recarregar:** a volta da folha usa `CntMotion.of`. O indicador de recarregar é espera e fica.

## 3. Camadas que hoje são do Material

- **Tooltip:** `CntTooltip` passa a abrir como menu e popover: esmaece e cresce de 0,96 em `base`, sai em `fast`. A espera `tooltipWait` não muda.
- **`CntCombobox`:** a lista de sugestões usa o mesmo movimento.
- **Calendário:** abre por `showCntDialog`, com o conteúdo do calendário dentro. A passagem de mês respeita o movimento reduzido.
- **Importar/Exportar:** sai o `TabBarView`. O conteúdo troca direto, como nas outras abas, mantendo o estado de cada aba (o que hoje o `TabBarView` mantém). Registrar a perda do gesto em `flutter-overrides.md`.

## 4. Hover e pressionar

- **Hover:** `CntPressable`, `CntTapTarget`, `CntCardSurface` e itens de menu animam a cor em `instant`. Chips e campos passam de `fast` para `instant` no hover; a pressão e o foco deles não mudam.
- **Pressionar:** o padrão de `CntPressable` passa a ser sem escala. Quem é card ou linha de lista pede a escala. Isso inverte o padrão de hoje, então toda chamada é revista: a lista está em auditoria 2.1, e o executor faz um grep para as que a auditoria não citou.
- A cor da pressão continua na hora, e a escala continua em `fast`.

## 4.1 Respiro do realce e das setas

Fonte: [auditoria-respiro.md](auditoria-respiro.md), com arquivo e linha de cada ponto. As linhas são do commit `0adaa53c`.

- **Realce para fora (P-05):** `CntPressable` pinta o véu na caixa do filho. Ele ganha um parâmetro de sangria do realce, e o véu passa a ser pintado além da caixa, sem mudar o layout nem a área de toque mínima. `CntDataRow`, `CntDisclosure` e `CntLinkCard` plano usam `x3` nos lados; a ajuda do indicador, `CntProvenance.around` e `CntMetric` com toque usam `x2`. O anel de foco acompanha a mesma caixa do realce.
- **Corte na borda:** o realce não pode ser cortado pelo card nem invadir o vizinho. Onde o card tem preenchimento menor que a sangria, a sangria é o preenchimento disponível. Conferir no navegador (onda 5).
- **Seta do hover (P-06):** a seta de `CntDataRow` fica sempre montada, num lugar reservado com `x2` do conteúdo e `x3` da borda do realce, e muda só a opacidade (é a mesma correção de pintura de R-32). A linha que já traz seta própria declara isso e a do hover não é desenhada.
- **Cabeçalho:** o cabeçalho da tabela acompanha o lugar reservado, para as colunas continuarem alinhadas.
- **Regra (P-07):** `componentes.md` ganha a regra, e um teste percorre as histórias do catálogo com o ponteiro sobre cada alvo clicável e mede a distância entre a caixa do realce e a do conteúdo, e entre seta, texto e borda. Exceção só com registro.
- **Imagens:** dezenas de imagens de referência não mudam, porque o realce só aparece com o ponteiro. Mudam as que mostram a linha com lugar reservado para a seta.

## 5. Gráficos

- **Sem reentrada:** a chave que recria o gráfico sai da projeção da Independência e do histórico do Focus (ao trocar o ano; trocar de indicador é outro gráfico e pode recriar). Teste: trocar o período não reinicia a entrada.
- **Entrada nova:** `CntTreemap`, `CntWaterfall` e `CntDriftChart` ganham a revelação única em `deliberate`, pelo mesmo caminho de `CntChartFrame` ou `CntEntrance`, com `RepaintBoundary`, sem reanimar quando o dado muda, e nada com movimento reduzido. A forma da revelação (crescer, esmaecer) segue a que o gráfico de barras já usa; se nenhuma servir, vira pergunta. O mapa não tem base de onde crescer e se revela da esquerda para a direita (P-20).
- **Medição:** quadros na Web em 2560 nas telas que ganham entrada (Visão geral, Risco e metas, Raio-X), antes e depois, com o roteiro da tarefa 16.5 de `cume-todas-as-telas`. Se o p95 piorar mais de 2 ms, a entrada daquele gráfico não entra e vira pergunta. O limite vale para o rolar e para os quadros depois da montagem. Não vale para o quadro que monta a tela, que varia mais que isso entre rodadas da mesma versão: na Independência, de 163 a 249 ms, com mediana de 223,6 antes da cascata e 228,1 depois (P-21).
- **Volta à tela:** conferir se `CntChartFrame` refaz a entrada quando o gráfico sai de uma lista preguiçosa e volta. Se refaz, usar a proteção de `CntEntrance`. A rosca refazia e ganhou a mesma proteção (P-22).
- **Registro:** `graficos.md` ganha a lista de quais gráficos têm entrada e quais aparecem prontos.

## 6. Ondas e paralelo

A onda 1 roda sozinha, porque inverte o padrão de `CntPressable` e mexe no tema. As ondas 2, 3 e 4 rodam em paralelo depois dela, cada uma num ramo e num PR próprios, com Opus, sem arquivo em comum. A onda 5 roda por último.

| Onda | Arquivos |
|---|---|
| 1 | `lib/core/theme/**`, `cnt_primitives.dart`, `cnt_table.dart`, `cnt_disclosure.dart`, `cnt_term_help.dart`, `cnt_provenance.dart`, os pontos de tela de auditoria-respiro, `cnt_card.dart`, `cnt_chips.dart`, `cnt_fields.dart`, `cnt_menu.dart`, e toda chamada de `CntPressable` com escala |
| 2 | `cnt_popover.dart`, `cnt_combobox.dart`, `cnt_calendar.dart`, `cnt_dates.dart`, `cnt_layers.dart`, a rota nova, os seis lugares de página empilhada, `smart_import_export_sheet.dart`, `ledger_date_range.dart` |
| 3 | `cnt_page_scaffold.dart`, `cnt_chart_frame.dart`, `cnt_treemap.dart`, `cnt_waterfall.dart`, `cnt_drift_chart.dart`, `fire_simulator_page_projection.dart`, `focus_charts.dart`, `graficos.md` |
| 4 | `security_raiox_pane_body.dart`, `live_market_page_layout.dart`, `cnt_numbers.dart`, `cnt_asset_logo.dart`, `cnt_pin_marks.dart`, `cnt_lens_switch.dart` |
| 5 | testes, `padroes.md`, `tokens.md`, `componentes.md`, `pendencias.md` |

Os nomes de arquivo dos gráficos são os da auditoria; confira o caminho real.

## 7. O que só se vê na tela

A auditoria não responde, e a onda 5 confere no Chrome, com o build de produção:

- se o navegador repassa ao Flutter o pedido de movimento reduzido do sistema;
- se a barra lateral dá um salto ao trocar de arranjo aos 200 px;
- se a escala de 0,985 e o hover de 90 ms se notam.

O que for visto vira achado, e não correção sem decisão.

## 8. Como reverter

`git revert` do merge de cada PR. As ondas 2 a 4 dependem da 1: para reverter a 1, reverta antes as outras.
