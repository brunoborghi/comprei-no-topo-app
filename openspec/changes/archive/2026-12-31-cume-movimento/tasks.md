# Tarefas

Cinco ondas. A 1 roda sozinha. A 2, a 3 e a 4 rodam em paralelo, cada uma num ramo e num PR próprios, depois que a 1 estiver na `main`. A 5 roda por último. Os arquivos de cada onda estão em [design.md](design.md), seção 6.

**Toda onda termina com** `flutter analyze`, `flutter test`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs` e `openspec validate cume-movimento --strict`, tudo verde. Imagens de referência vêm do CI Linux.

**Regras:** nenhum valor de `CntMotion` nem curva muda. Número novo vira pergunta em [decisoes.md](decisoes.md). Overrides de Categoria A são preservados, salvo o que P-04 autoriza. Todo widget `Cnt` público novo tem história e imagens clara e escura. O inventário de literais não aumenta.

## Onda 1. Hover, pressionar, respiro e tema

- [x] 1.1 Hover em `instant` em `CntPressable`, `CntTapTarget`, `CntCardSurface` e itens de menu. Chips e campos passam o hover de `fast` para `instant` (auditoria 2, linha 1; P-02).
- [x] 1.2 `CntPressable` sem escala por padrão. Cards e linhas de lista pedem a escala; linha de `CntTable` e `CntDataGrid` e os alvos de auditoria 2.1 ficam só com a cor (P-01). Grep de toda chamada, com a lista do que mudou nos achados.
- [x] 1.3 A cor dos botões respeita o movimento reduzido do app (auditoria 4; design 2).
- [x] 1.4 Testes: duração do hover; escala presente em card e em linha de lista, ausente em linha de tabela e em botão; cor dos botões imediata com movimento reduzido.
- [x] 1.5 `componentes.md` e `padroes.md` 5.2 com a regra de P-01 escrita.
- [x] 1.6 `CntPressable`: sangria do realce, sem mudar layout nem área de toque; o anel de foco usa a mesma caixa (P-05; design 4.1).
- [x] 1.7 `CntDataRow`, `CntDisclosure` e `CntLinkCard` plano com sangria `x3`; ajuda do indicador, `CntProvenance.around` e `CntMetric` com toque com `x2` (auditoria-respiro, correções 1, 3, 4 e 5).
- [x] 1.8 Seta do hover de `CntDataRow`: sempre montada, em lugar reservado (`x2` do conteúdo, `x3` da borda), só a opacidade muda; não desenhada em linha com seta própria; cabeçalho alinhado (P-06; R-32 de `cume-todas-as-telas`). Medir os quadros da Visão geral antes e depois.
- [x] 1.9 `CntSortHeading`, `CntContribution`, `CntDriftChart` e "Mais N colunas" com respiro `x2` (correções 6, 7 e 8).
- [x] 1.10 Casos de tela: Tesouro, manchete, Próximos passos, compras não avaliadas, maior alta e queda, nome em Explorar e marca (correções 9 e 10).
- [x] 1.11 Os sete casos de 4 a 6 px sobem para `x2`: indicador com link, cabeçalho que ordena, trilha e os demais da auditoria (P-07; correção 11).
- [x] 1.12 Regra em `componentes.md` e teste de medida sobre as histórias do catálogo, com o ponteiro em cada alvo (P-07; correção 12).
- [x] 1.13 Refazer as 27 imagens de `auditoria-respiro` depois da correção e olhar cada uma.

## Onda 2. Camadas e rotas

- [x] 2.1 Rota empilhada do sistema, com duração zero no movimento reduzido. Os seis `MaterialPageRoute` passam a usá-la, e `material_check.cjs` recusa novos (auditoria 4).
- [x] 2.2 `CntTooltip` com o movimento de menu e popover (auditoria 2, linha 5).
- [x] 2.3 Lista do `CntCombobox` com o mesmo movimento.
- [x] 2.4 Calendário aberto por `showCntDialog`; passagem de mês imediata com movimento reduzido (auditoria 2, linha 8).
- [x] 2.5 Importar/Exportar troca o conteúdo direto, mantendo o estado de cada aba. Registrar em `flutter-overrides.md` (P-04).
- [x] 2.6 Volta da folha solta no meio por `CntMotion.of`. Véu do painel com a curva `enter` (auditoria 2, linhas 6 e 7).
- [x] 2.7 Testes de cada item, com duração e com movimento reduzido.

## Onda 3. Gráficos

- [x] 3.1 Projeção da Independência não reanima ao trocar o prazo. Histórico do Focus não reanima ao trocar o ano. Teste de cada um (auditoria 2.2).
- [x] 3.2 Medir os quadros na Web em 2560 da Visão geral, de Risco e metas e do Raio-X, antes de 3.3.
- [x] 3.3 Revelação única em `CntTreemap`, `CntWaterfall` e `CntDriftChart` (P-03; design 5). História, imagens e teste com movimento reduzido. `CntTreemap` se revela da esquerda para a direita (P-20). As imagens das três histórias vêm do CI Linux.
- [x] 3.4 Medir de novo. Se o p95 piorar mais de 2 ms numa tela, retirar a entrada daquele gráfico e registrar a pergunta. O limite vale para o rolar e para os quadros depois da montagem (P-21). Neles a piora não passou de 2 ms, menos numa série da Visão geral que não se confirmou ao repetir ([onda-3](achados/onda-3.md)). O quadro que monta a Independência foi de 223,6 para 228,1 ms, com variação de até 86 ms entre rodadas da mesma versão, e a cascata ficou.
- [x] 3.5 Conferir a reentrada ao rolar para longe e voltar; proteger `CntChartFrame` se for o caso. A rosca também refazia, e foi protegida (P-22).
- [x] 3.6 `graficos.md`: lista dos gráficos com entrada e dos que aparecem prontos, incluindo `CntSparkline`.
- [x] 3.7 `CntPageScaffold` com coluna lateral: medir se falta camada de pintura por seção nas telas com `aside`; se o ganho se confirmar, uma camada por seção, com teste de que rolar não repinta (R-32). Medido: o ganho ficou abaixo do ruído. Aplicado por escolha do responsável (P-23), com o teste ([onda-3](achados/onda-3.md)).

## Onda 4. Telas e detalhes

- [x] 4.1 Raio-X: troca de visão com `CntLensFade`; trocar de ativo não anima (AT-27).
- [x] 4.2 Volta ao alto no Mercado em `slow` no lugar de `deliberate` (auditoria 3, princípio 2).
- [x] 4.3 Realce do número em `deliberate`, como `componentes.md` pede (auditoria 2, linha 13).
- [x] 4.4 Curva declarada nos esmaecimentos hoje lineares: logo do ativo, `CntLensFade` e marcas do alfinete (auditoria 4). Usar as curvas do tema; se nenhuma servir, pergunta.
- [x] 4.5 Testes de 4.1 a 4.3.

## Onda 5. Cobertura e fechamento

- [x] 5.1 Testes das situações sem cobertura: menu, popover, painel lateral, folha, diálogo, aviso flutuante, rosca e página empilhada, com duração, saída mais rápida que a entrada onde a tabela pede, e movimento reduzido (auditoria 6).
- [x] 5.2 `padroes.md` 5.1: exceções da Travessia escritas (dois laços, conteúdo da aba que sobe, alfinetes em sequência), com a referência à mudança que as aprovou (P-04).
- [x] 5.3 `tokens.md` e o comentário de `cnt_tokens.dart`: diálogo em `base`.
- [x] 5.4 Conferência no Chrome com o build de produção: os três pontos de design 7, e o realce com sangria: não cortado pelo card nem sobre o vizinho. Achados registrados.
- [x] 5.5 `pendencias.md` atualizado. `auditoria.md` com o estado final das 18 situações.
- [x] 5.6 Arquivamento, em 31/12/2026. **O responsável autorizou em 30/12/2026 seguir até o fim sem a conferência final; a revisão dele fica para depois, com as decisões P-24 e P-25 e a linha do vizinho na regra de respiro marcadas a rever.**
- [x] 5.7 Curva do tema nos quatro esmaecimentos lineares: opacidade de `dropIn`, divisor do cabeçalho do painel, fundo do realce de `CntRollingNumber` e onda de `CntEndDot`, com teste de cada um (P-16).
- [x] 5.8 `CntIconButton` com `CntTooltip` no lugar do tooltip do Material, com o mesmo texto para leitor de tela (P-18).
- [x] 5.9 Volta por arrasto da borda no iPhone com movimento reduzido: conferida com teste e corrigida em `CntPageRoute`, com o gesto mantido (P-19).
- [x] 5.10 Quadros da Visão geral e da Independência na Web em 2560, `main` contra a base anterior à mudança, com poucos processos ao lado. Só registro ([onda-5](achados/onda-5.md)).
- [x] 5.11 Barra lateral sem salto ao recolher e abrir, com teste quadro a quadro nos dois sentidos, conferência no Chrome e registro em `flutter-overrides.md` (P-26).
- [x] 5.12 `enter` e `exit` nos seis esmaecimentos que ainda eram lineares, com teste de cada um (P-24).
- [x] 5.13 Realce do nome de coluna e da ajuda depois de um rótulo a `x2` do texto vizinho, no componente, com a medida em `respiro_test.dart`. O cabeçalho com ajuda fica em `pendencias.md`.
