# Etapa 2 · 20 · P1 · Metas, notas, alertas e estado de sincronização

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências técnicas](evidencias.md) · [Precisão e histórico por campo](precisao.md)

Validação local concluída. A homologação autenticada e as medições de infraestrutura ficam na change 23.

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/auth-and-sync/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md), [09](../2026-12-29-stage-2-09-market-identity/tasks.md)
- [x] 1.2 Reproduzir com duas edições sobre revisão 7, classe desconhecida, nota antiga e dispositivo sem conexão. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Homologar unidade inteira de precisão, arredondamento, tolerância e distribuição de resíduo. Validar valores finitos e não negativos, chaves aceitas e soma após arredondar. Retornar mapa confirmado com versão e exigir precondição em edição simultânea.
- [x] 2.2 Sincronizar notas por conta e instrumento com migração explícita do legado. Definir fonte por campo para alertas, preferências e metas, inclusive meta FIRE. Distinguir restaurar notas de restaurar metas e impedir que salvar escala reverta o tema.
- [x] 2.3 Expor versão do livro e projeção, último recálculo, estado de preferências e pendências por serviço. Testar 99,94/99,95/100/100,05/100,06, sobrescrita concorrente, troca de conta, modo offline, falha parcial e login em segundo dispositivo simulado.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que duas sessões editam o mesmo mapa e uma salva com revisão antiga. Conferir que a segunda recebe conflito com versão atual sem perda silenciosa e a soma inválida não é persistida.
- [x] 3.2 Automatizar o cenário em que há login válido e o serviço de preferências falha. Conferir que a interface distingue acesso, leitura da carteira e última sincronização sem expor nota de outro proprietário.
- [x] 3.3 Verificar também o caso de arredondamento e confirmação. Quando uma alocação passa antes de arredondar mas falha com a precisão homologada, confirmar que servidor e cliente rejeitam o mesmo caso e preservam o mapa confirmado anterior.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar tabela de precisão e histórico de versões por campo.
- [x] 3.5 Ensaiar a reversão. Manter cache local segmentado por usuário e leitura do legado até provar migração. Nunca substituir notas remotas por cache vazio.
- [x] 3.6 Rodar `openspec validate stage-2-20-account-targets --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
