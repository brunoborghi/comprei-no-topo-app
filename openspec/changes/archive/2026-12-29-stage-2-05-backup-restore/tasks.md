# Etapa 2 · 05 · P0 · Backup verificável, reset e restauração

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Manifesto](manifesto.md) · [Restauração](restauracao.md)

Aceite técnico local. Retenção de produção não aprovada e reset desativado por padrão. Homologação autenticada real pendente.

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/auth-and-sync/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md)
- [x] 1.2 Reproduzir com 401 registros, uma meta, um produto, um alerta e perda da resposta depois da primeira parte. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir matriz de preservar, restaurar, recalcular e excluir por coleção e campo. Separar reset de carteira, exclusão de conta e backup portátil. Manter frase de confirmação, revalidação do proprietário e prévia da revisão.
- [x] 2.2 Antes da primeira exclusão persistir backup privado recuperável em partes com manifesto, versão, contagens e checksum. Bloquear sem verificação integral, retenção aprovada e teste de restauração. Planejar alternativa de backup local verificado se armazenamento implicar custo novo.
- [x] 2.3 Implementar retomada com progresso por coleção, impedimento de escrita conflitante, expiração controlada e restauração em área isolada. Validar patrimônio, transações, produtos, overrides, metas, notas, preferências e alertas conforme matriz, sem importar permissões.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que há falha após o lote 400 de 850 documentos ou perda de resposta após conclusão. Conferir que uma consulta recupera o estado e o backup validado permite concluir ou restaurar sem apagar outra carteira.
- [x] 3.2 Automatizar o cenário em que o manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão. Conferir que nenhuma exclusão é iniciada e a interface explica o impedimento.
- [x] 3.3 Verificar também o caso de backup maior do que o limite de leitura. Quando existem 5001 movimentos e o manifesto registra apenas 5000, confirmar que o servidor rejeita o reset antes do primeiro delete e mantém alertas e perfil conforme o escopo acordado.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar manifesto de backup e relatório de restauração.
- [x] 3.5 Ensaiar a reversão. Desabilitar reset se backup ou recuperação estiver indisponível. Preservar a cópia até verificar restauração e aplicar a política de retenção.
- [x] 3.6 Rodar `openspec validate stage-2-05-backup-restore --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
