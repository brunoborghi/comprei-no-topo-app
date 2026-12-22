# Tasks: Experiência mapeada na inspeção do Comprei no Topo

## 1. Honestidade dos números

- [x] 1.1 Tirar preço, DY, LPA, VPA, P/L, P/VP, ROE, margem, Graham, Bazin e DRE inventados do Raio-X e mostrar `—` quando o dado faltar; verificar com widget test de `BBAS3` sem fallback `5,5`, `9,2` ou `1,38`.
- [x] 1.2 Renomear o 4º KPI para `Score Fundamentalista` e calcular saúde da home com o mesmo serviço de `Risco e Metas`; verificar com widget test do rótulo e com teste de domínio de volatilidade, Sharpe e beta iguais nas duas telas.
- [x] 1.3 Remover retorno e curva de vitrine do login; verificar com widget test de que o gate não mostra `+24,8%` nem outro `12M` ilustrativo.

## 2. Privacidade, pt_BR e leitura

- [x] 2.1 Mascarar pesos, `Rent.`, YoY de renda, percentual FIRE, heatmap, custo de Bens e Direitos, sliders FIRE e aporte de Risco, mantendo preço, DY público, P/L, P/VP e variação do dia; verificar com widget test de privacidade ligada nessas superfícies.
- [x] 2.2 Formatar peso, DY, alocação, FIRE e OHLCV em `pt_BR` e datas do Raio-X em `dd/MM/yyyy`; verificar com widget test de `31,3%` e `40,75`.
- [x] 2.3 Impedir truncamento de moeda nos KPIs mobile e alinhar sparkline, notícias e pager; verificar com widget test de KPI sem ellipsis, sparkline à direita, manchete na borda esquerda e botão de página compacto.

## 3. Primeiro minuto

- [x] 3.1 Colocar o Google no primeiro viewport, split do login a partir de `768px` e viewport web ativo; verificar com widget test mobile e desktop de que o CTA aparece sem rolagem.
- [x] 3.2 Trocar a barra mobile para `Início`, `Ativos`, `Proventos`, `Mercado` e mover `Explorar` para `Mais`; verificar com widget test em `390px`.
- [x] 3.3 Trocar empty states de carteira e ativos por ações de importar, lançar ou explorar; verificar com widget test de conta sem posição.
- [x] 3.4 Abrir Mercado no maior peso listado, ou num índice sem carteira, e subir o gráfico no mobile; verificar com widget test dos dois estados e do candlestick visível em `< 768px`.

## 4. Telas de mercado, explorar e planejamento

- [x] 4.1 Mostrar carregamento real em Explorar e ligar filtros de P/L, ROE e colunas de FII da spec com slider editorial; verificar com widget test de carga sem empty de filtro e de ROE mínimo.
- [x] 4.2 Unificar nome e percentual FIRE entre Visão Geral, Proventos e Simulador; verificar com widget test do mesmo `35,5%` nas três telas.
- [x] 4.3 Colocar manchetes antes do briefing, usar Selic do snapshot em Risco e abrir drawer do Raio-X em `460px`; verificar com widget tests dessas três telas.
- [x] 4.4 Dar a Risco, FIRE e IR um caminho de volta para Visão Geral, Ativos ou Proventos, e aplicar `cntText` no IR; verificar com widget test de navegação e de tipo da página de IR.

## 5. Identidade, acesso e catálogo

- [x] 5.1 Remover `Modo Visitante`, `Obsidian Dark` e `Editorial Light` da conta, da command bar e do login, e exigir sessão antes da carteira; verificar com widget test de login gate e de conta autenticada.
- [x] 5.2 Subir alvos do header e do fechar de `Mais` para `44x44dp`, tirar `11px` de texto de UI e dar um único nome semântico à busca; verificar com widget test de tamanho e de semantics.
- [x] 5.3 Fazer o Widgetbook das 9 seções usar estados vazio, populado e privacidade da própria seção; verificar abrindo o catálogo e conferindo que Meus Ativos não reutiliza a faixa da Visão Geral.
- [x] 5.4 Atualizar `openspec/antigravity/VISUAL_BLUEPRINT.md` para a identidade grafite/papel; verificar que o arquivo não descreve mais Obsidian Violet como identidade vigente.

## 6. Integração

- [x] 6.1 Rodar `flutter analyze --no-pub` e `flutter test --no-pub` com 0 issues e 100% verde.
- [x] 6.2 Validar `openspec validate align-assets-news-and-pager --strict` sem erro.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Keep the Investidor10 proof of class `Rent.` on `portfolio-profitability-twr-engine`.
