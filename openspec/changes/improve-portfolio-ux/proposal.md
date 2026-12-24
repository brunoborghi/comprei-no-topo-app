# Experiência da carteira no Comprei no Topo

## Why

O fluxo de lançamento confirma uma operação antes do resultado. A visão geral pode apresentar falha como primeiro acesso. Em IR, uma ação que promete simulação abre o registro de venda. Estes três pontos comprometem a capacidade de saber o que mudou na carteira.

## What Changes

- Primeiro, tornar explícitos o estado da carteira e o efeito das ações.
- Depois, orientar o primeiro registro e facilitar a leitura de patrimônio, retorno e proventos.
- Por fim, validar descoberta das ferramentas, linguagem e acessibilidade em diferentes telas.

## Capabilities

### New Capabilities

- `portfolio-user-experience` — critérios transversais de interação entre navegação, carteira, lançamento e análises.

### Modified Capabilities

- `shell-and-design-system` — contratos compartilhados, privacidade, seleção e catálogo. Ver [análise dos componentes](design-system.md) e [prévia interativa](componentes.html).

## Impact

Flutter Android, iOS e web responsiva. Preservar rotas, permissões, cálculos, identidade, contratos e controles de privacidade. O [piloto de Explorar Ativos](pilot.md) implementa a primeira etapa no Flutter e no Widgetbook. O React serve de referência secundária.

Leia a [auditoria e as propostas de interface](design.md), os [cenários de aceite](specs/portfolio-user-experience/spec.md) e o [plano de execução](tasks.md).
Veja também a [auditoria autenticada](design.md#inspeção-visual-autenticada) e o [comparativo visual offline](comparativo.html).

## Extensão da auditoria

A [matriz visual](auditoria-responsiva.md) cobre os dez destinos principais, telas auxiliares, web móvel e tema grafite. Acrescenta recuperação da importação, consistência dos indicadores, foco, visibilidade de escopo administrativo e critérios de homologação. Mantém intactas permissões e regras de negócio. O comparativo tem 15 jornadas com tema e largura selecionáveis.
