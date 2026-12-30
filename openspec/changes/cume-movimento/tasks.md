# Tarefas

Cinco ondas. A 1 roda sozinha. A 2, a 3 e a 4 rodam em paralelo, cada uma num ramo e num PR próprios, depois que a 1 estiver na `main`. A 5 roda por último. Os arquivos de cada onda estão em [design.md](design.md), seção 6.

**Toda onda termina com** `flutter analyze`, `flutter test`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs` e `openspec validate cume-movimento --strict`, tudo verde. Imagens de referência vêm do CI Linux.

**Regras:** nenhum valor de `CntMotion` nem curva muda. Número novo vira pergunta em [decisoes.md](decisoes.md). Overrides de Categoria A são preservados, salvo o que P-04 autoriza. Todo widget `Cnt` público novo tem história e imagens clara e escura. O inventário de literais não aumenta.

## Onda 1. Hover, pressionar e tema

- [ ] 1.1 Hover em `instant` em `CntPressable`, `CntTapTarget`, `CntCardSurface` e itens de menu. Chips e campos passam o hover de `fast` para `instant` (auditoria 2, linha 1; P-02).
- [ ] 1.2 `CntPressable` sem escala por padrão. Cards e linhas de lista pedem a escala; linha de `CntTable` e `CntDataGrid` e os alvos de auditoria 2.1 ficam só com a cor (P-01). Grep de toda chamada, com a lista do que mudou nos achados.
- [ ] 1.3 A cor dos botões respeita o movimento reduzido do app (auditoria 4; design 2).
- [ ] 1.4 Testes: duração do hover; escala presente em card e em linha de lista, ausente em linha de tabela e em botão; cor dos botões imediata com movimento reduzido.
- [ ] 1.5 `componentes.md` e `padroes.md` 5.2 com a regra de P-01 escrita.

## Onda 2. Camadas e rotas

- [ ] 2.1 Rota empilhada do sistema, com duração zero no movimento reduzido. Os seis `MaterialPageRoute` passam a usá-la, e `material_check.cjs` recusa novos (auditoria 4).
- [ ] 2.2 `CntTooltip` com o movimento de menu e popover (auditoria 2, linha 5).
- [ ] 2.3 Lista do `CntCombobox` com o mesmo movimento.
- [ ] 2.4 Calendário aberto por `showCntDialog`; passagem de mês imediata com movimento reduzido (auditoria 2, linha 8).
- [ ] 2.5 Importar/Exportar troca o conteúdo direto, mantendo o estado de cada aba. Registrar em `flutter-overrides.md` (P-04).
- [ ] 2.6 Volta da folha solta no meio por `CntMotion.of`. Véu do painel com a curva `enter` (auditoria 2, linhas 6 e 7).
- [ ] 2.7 Testes de cada item, com duração e com movimento reduzido.

## Onda 3. Gráficos

- [ ] 3.1 Projeção da Independência não reanima ao trocar o prazo. Histórico do Focus não reanima ao trocar o ano. Teste de cada um (auditoria 2.2).
- [ ] 3.2 Medir os quadros na Web em 2560 da Visão geral, de Risco e metas e do Raio-X, antes de 3.3.
- [ ] 3.3 Revelação única em `CntTreemap`, `CntWaterfall` e `CntDriftChart` (P-03; design 5). História, imagens e teste com movimento reduzido.
- [ ] 3.4 Medir de novo. Se o p95 piorar mais de 2 ms numa tela, retirar a entrada daquele gráfico e registrar a pergunta.
- [ ] 3.5 Conferir a reentrada ao rolar para longe e voltar; proteger `CntChartFrame` se for o caso.
- [ ] 3.6 `graficos.md`: lista dos gráficos com entrada e dos que aparecem prontos, incluindo `CntSparkline`.
- [ ] 3.7 `CntDataRow`: a seta do realce fica montada e muda só a opacidade, para o realce não refazer o layout. Medir antes e depois (achado da onda 16-e de `cume-todas-as-telas`, R-32).
- [ ] 3.8 `CntPageScaffold` com coluna lateral: medir se falta camada de pintura por seção nas telas com `aside`; se o ganho se confirmar, uma camada por seção, com teste de que rolar não repinta (R-32).

## Onda 4. Telas e detalhes

- [ ] 4.1 Raio-X: troca de visão com `CntLensFade`; trocar de ativo não anima (AT-27).
- [ ] 4.2 Volta ao alto no Mercado em `slow` no lugar de `deliberate` (auditoria 3, princípio 2).
- [ ] 4.3 Realce do número em `deliberate`, como `componentes.md` pede (auditoria 2, linha 13).
- [ ] 4.4 Curva declarada nos esmaecimentos hoje lineares: logo do ativo, `CntLensFade` e marcas do alfinete (auditoria 4). Usar as curvas do tema; se nenhuma servir, pergunta.
- [ ] 4.5 Testes de 4.1 a 4.3.

## Onda 5. Cobertura e fechamento

- [ ] 5.1 Testes das situações sem cobertura: menu, popover, painel lateral, folha, diálogo, aviso flutuante, rosca e página empilhada, com duração, saída mais rápida que a entrada onde a tabela pede, e movimento reduzido (auditoria 6).
- [ ] 5.2 `padroes.md` 5.1: exceções da Travessia escritas (dois laços, conteúdo da aba que sobe, alfinetes em sequência), com a referência à mudança que as aprovou (P-04).
- [ ] 5.3 `tokens.md` e o comentário de `cnt_tokens.dart`: diálogo em `base`.
- [ ] 5.4 Conferência no Chrome com o build de produção: os três pontos de design 7. Achados registrados.
- [ ] 5.5 `pendencias.md` atualizado. `auditoria.md` com o estado final das 18 situações.
- [ ] 5.6 Conferência do responsável e arquivamento.
