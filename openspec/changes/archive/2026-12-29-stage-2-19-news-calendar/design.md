# Etapa 2 · 19 · P1 · Cobertura das notícias e agenda de eventos

## Context

MarketCalendarService, MarketFeedPaging e NewsAndLogoService participam das consultas. A janela padrão da agenda cobre um mês anterior e três posteriores com cache de seis horas. O cliente recorta 35 códigos, 40 páginas de notícias e 10 da agenda.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/live-market-and-news-focus/spec.md)

## Goals / Non-Goals

O feed e o calendário deve identificar cobertura por fonte e manter publicação, data do evento e coleta independentes.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Formalizar intervalo solicitado e efetivo, fuso, símbolos aceitos e ignorados, fontes bem-sucedidas e indisponíveis. Garantir que cache público por fonte e intervalo não reutilize resposta personalizada de outra conta.

Dar ID estável e URL canônica às notícias quando disponíveis, idioma, veículo e horários separados. Para calendário indicar categoria, fonte, confirmação, data de direito, ex e pagamento sem preencher datas incertas por dedução. Reutilizar identidade da 11 quando disponível.

### Exemplo de aceitação

Preparar massa independente com 36 símbolos com notícia repetida, manchete sem URL, evento sem data e provedor indisponível. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma notícia se repete em dois lotes ou um evento aparece sem data | há um item por identidade, ausência explícita e acesso ao detalhe sem perder o filtro |
| todas as fontes de uma janela falham | a API informa indisponibilidade e a tela oferece recuperação em vez de afirmar que não há eventos |

## Risks / Trade-offs

Testar 34/35/36 símbolos, carteira vazia, duplicata entre páginas, notícia sem link ou horário, evento sem data, janela incompleta e indisponibilidade total. Validar filtros, link direto, retorno à mesma notícia e limpeza com resposta tardia.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)

Conservar rota anterior e habilitar paginação nova por consumidor. Não compartilhar a seleção da carteira entre perfis.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
