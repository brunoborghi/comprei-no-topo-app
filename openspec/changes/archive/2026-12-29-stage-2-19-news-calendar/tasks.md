# Etapa 2 · 19 · P1 · Cobertura das notícias e agenda de eventos

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências locais](evidencias.md) · [Contrato de janela e continuidade](janela.md)

Aceite integrado no item 3.4 reservado para a [change 23](../2026-12-29-stage-2-23-acceptance/tasks.md). Pendências 14 a 18 preservadas.

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/live-market-and-news-focus/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)
- [x] 1.2 Reproduzir com 36 símbolos com notícia repetida, manchete sem URL, evento sem data e provedor indisponível. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Formalizar intervalo solicitado e efetivo, fuso, símbolos aceitos e ignorados, fontes bem-sucedidas e indisponíveis. Garantir que cache público por fonte e intervalo não reutilize resposta personalizada de outra conta.
- [x] 2.2 Dar ID estável e URL canônica às notícias quando disponíveis, idioma, veículo e horários separados. Para calendário indicar categoria, fonte, confirmação, data de direito, ex e pagamento sem preencher datas incertas por dedução. Reutilizar identidade da 11 quando disponível.
- [x] 2.3 Testar 34/35/36 símbolos, carteira vazia, duplicata entre páginas, notícia sem link ou horário, evento sem data, janela incompleta e indisponibilidade total. Validar filtros, link direto, retorno à mesma notícia e limpeza com resposta tardia.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma notícia se repete em dois lotes ou um evento aparece sem data. Conferir que há um item por identidade, ausência explícita e acesso ao detalhe sem perder o filtro.
- [x] 3.2 Automatizar o cenário em que todas as fontes de uma janela falham. Conferir que a API informa indisponibilidade e a tela oferece recuperação em vez de afirmar que não há eventos.
- [x] 3.3 Verificar também o caso de separação de horários. Quando a manchete foi coletada hoje sem data editorial nem URL de origem, confirmar que o horário de coleta não é exibido como publicação e não é oferecido link vazio.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar contrato de janela e cenários de continuidade.
- [x] 3.5 Ensaiar a reversão. Conservar rota anterior e habilitar paginação nova por consumidor. Não compartilhar a seleção da carteira entre perfis.
- [x] 3.6 Rodar `openspec validate stage-2-19-news-calendar --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
