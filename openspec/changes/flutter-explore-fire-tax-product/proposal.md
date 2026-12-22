# Proposal: Explorar, FIRE e Imposto de Renda como produto

## Why

Explorar ainda mistura catálogo sintético com a API paginada: FIIs e o comparador nascem de uma lista fixa, e o comparador abre com `ITUB4`/`BBAS3`. O Número Mágico some quando o DY está ausente, mesmo com histórico de proventos. Imposto de Renda mostra chips de ano que não filtram a apuração e despeja a tabela sem leitura de produto.

## What Changes

- Fazer Screener, FIIs e Comparador lerem o catálogo real, com paginação de plataforma.
- Deixar o comparador vazio até o usuário escolher ativos.
- Incluir no Número Mágico ativos com histórico de proventos, sem o corte rígido `DY > 2`.
- Fazer Imposto de Renda filtrar pelo ano escolhido, mostrar premissas visíveis, paginar DARF/Bens e Direitos e ocupar a largura útil.
- Declarar que o IR é cálculo/simulação com premissas, não aconselhamento fiscal.

## Capabilities

### New Capabilities

*(Nenhuma.)*

### Modified Capabilities

- `explore-fire-and-tax`: Explorar MUST usar o catálogo autenticado e paginado; o comparador MUST iniciar vazio; o Número Mágico MUST usar histórico real; IR MUST filtrar ano, expor premissas e paginar.

## Impact

- **`comprei-no-topo-app`:** `explore_page.dart`, `explore_cubit.dart`, `explore_catalog_service.dart`, `fire_simulator_page.dart`, `tax_report_page.dart`, `tax_report_cubit.dart`, testes.
- **API:** reutilizar `GET /api/market/catalog` (já paginado). Sem novo motor de origem de dados.
- **Dependências:** `flutter-ux-foundation-pagination-charts-live-quotes`; hidratação de ativo novo em `flutter-portfolio-assets-dividends-depth` melhora DY/histórico usados pelo FIRE.
- **Paralelo:** múltiplos e DY podem oscilar enquanto a frente de dados redefine fontes; a UI MUST usar o dado disponível e empty state honesto.
