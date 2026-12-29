# Etapa 2 · 19 · P1 · Cobertura das notícias e agenda de eventos

## Why

MarketCalendarService, MarketFeedPaging e NewsAndLogoService participam das consultas. A janela padrão da agenda cobre um mês anterior e três posteriores com cache de seis horas. O cliente recorta 35 códigos, 40 páginas de notícias e 10 da agenda.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/noticias-calendario.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Formalizar intervalo solicitado e efetivo, fuso, símbolos aceitos e ignorados, fontes bem-sucedidas e indisponíveis. Garantir que cache público por fonte e intervalo não reutilize resposta personalizada de outra conta.
- Dar ID estável e URL canônica às notícias quando disponíveis, idioma, veículo e horários separados. Para calendário indicar categoria, fonte, confirmação, data de direito, ex e pagamento sem preencher datas incertas por dedução. Reutilizar identidade da 11 quando disponível.
- Testar 34/35/36 símbolos, carteira vazia, duplicata entre páginas, notícia sem link ou horário, evento sem data, janela incompleta e indisponibilidade total. Validar filtros, link direto, retorno à mesma notícia e limpeza com resposta tardia.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- live-market-and-news-focus — [Critérios específicos](specs/live-market-and-news-focus/spec.md).

## Impact

Pré-requisitos de integração — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Entregáveis — contrato de janela e cenários de continuidade. Origem nas fases 2,3,4. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
