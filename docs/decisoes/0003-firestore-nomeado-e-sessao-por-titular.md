# 0003. Firestore nomeado e sessão por titular

Para quem lê ou grava dado da pessoa. Ao fim, você sabe por que há dois bancos e por que toda operação confere o titular. A API tem um ADR com o mesmo número, do ponto de vista dela.

- **Estado:** em vigor
- **Data:** 2026-12-29

## Contexto e problema

O banco criado pelo Google AI Studio é um Firestore com nome, não o padrão do projeto. Usar a instância padrão do SDK aponta para outro banco, sem erro visível na hora.

Por um tempo, o app gravava produtos pelo SDK enquanto a API cuidava do livro. Dois donos do mesmo dado causaram produto ausente e disputa de revisão.

## Opções

Para o banco:

- **Ficar no Firestore nomeado.** Escolhida.
- Migrar para PostgreSQL no Cloud SQL. Ficou fora, por decisão fechada, na proposta da API.

Para o livro financeiro:

- **Só a API grava e lê.** Escolhida, na E05.
- App e API dividirem a escrita. Era o arranjo anterior, com os problemas acima.

## Decisão

- O SDK do app usa sempre o banco nomeado, para perfil, preferências, alertas, avisos e modo rua.
- Lançamentos, posições, produtos, ajustes e metas ficam no banco da API e só passam por rota.
- Cada entrada abre uma geração de sessão. Operação privada confere titular e geração antes e depois.

## Consequências

- O verificador de arquitetura recusa a instância padrão e qualquer coleção do livro no app.
- As regras do banco nomeado ficam no repositório da API. Campo novo no perfil exige publicar a regra antes do app.
- Resposta atrasada da conta anterior é descartada, e o recibo pendente só é recuperado pelo próprio titular.
- Há dois bancos para cuidar. A persistência da API passou para o banco do projeto dela em 20/12/2026, para isolar o livro financeiro do acesso do app: só a API lê e grava nele. Motivo informado pelo titular em 02/01/2027; não havia registro anterior.

## De onde veio

- [AGENTS.md](../../AGENTS.md), seção 4, invariante 1.
- [Contrato do Firestore](../../openspec/contracts/firestore-contract.json), nota do banco e `financialAuthority`.
- [E05, autoridade](../../openspec/changes/archive/2026-12-29-e05-autoridade/design.md).
- [auth-and-security](../../openspec/specs/auth-and-security/spec.md), requisito "Session ownership".

Conferido em 2027-01-02.
