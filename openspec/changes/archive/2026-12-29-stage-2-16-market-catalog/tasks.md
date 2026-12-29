# Etapa 2 · 16 · P1 · Catálogo de FIIs, busca e paginação estável

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências, catálogo sintético e sequência de páginas](evidencias.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/list-pagination/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [09](../2026-12-29-stage-2-09-market-identity/tasks.md)
- [x] 1.2 Reproduzir com FII repetido, fundo não elegível, página vazia, atualização da ordenação e um FII sem preço. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir elegibilidade de FII, ETF e demais classes sem depender somente de sufixo ou preço. Separar total bruto, elegível e desconhecido. Usar catálogo compartilhado por revisão com ordenação secundária pelo ID do instrumento e cursor vinculado aos filtros.
- [x] 2.2 Comparar leitura direta paginada e índice materializado, com custo por atualização, busca, setor e ordenação. Evitar varrer todo o universo na abertura da tela. Invalidar cursor quando a revisão expirar. Manter alias de página numérica durante transição.
- [x] 2.3 Reproduzir 703 registros brutos em 12 páginas e universo acima de 25 páginas. Intercalar páginas vazias, repetidas, fora de ordem, preço ausente e origem indisponível. Validar contagem de únicos, recuperação, troca de aba e distinção posição versus mercado.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma página intermediária só contém ETFs e existe um FII elegível na página seguinte. Conferir que a continuação é explícita e o FII aparece uma vez no total elegível.
- [x] 3.2 Automatizar o cenário em que a origem repete a página ou deixa de responder. Conferir que a consulta informa interrupção sem declarar fim ou executar laço infinito.
- [x] 3.3 Verificar também o caso de corte por limite local. Quando o último FII elegível está na página 26 da origem, confirmar que o consumidor consegue continuar ou recebe recorte explícito, sem informar total completo indevido.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar instantâneo de catálogo e sequência de páginas esperadas.
- [x] 3.5 Ensaiar a reversão. Reativar o leitor anterior com aviso de total parcial e conservar última geração íntegra do catálogo.
- [x] 3.6 Rodar `openspec validate stage-2-16-market-catalog --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
