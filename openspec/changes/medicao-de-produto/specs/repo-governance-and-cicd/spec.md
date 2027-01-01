# Delta: repo-governance-and-cicd

## ADDED Requirements

### Requirement: Medição obrigatória em toda entrega
Toda mudança em `openspec/changes/` MUST trazer em `proposal.md` a seção "Medição", com a pergunta de produto que a entrega quer responder e os eventos, telas e propriedades que acrescenta ou altera, ou com a frase "Sem medição nova:" seguida do motivo. Os eventos MUST entrar no catálogo na mesma mudança, e o código que os envia e os testes dele MUST entrar no mesmo PR da funcionalidade.

#### Scenario: Proposta sem a seção
- **GIVEN** uma mudança nova sem "Medição" na proposta
- **WHEN** o verificador roda
- **THEN** ele falha e cita a pasta da mudança

#### Scenario: Entrega sem nada a medir
- **GIVEN** uma mudança só de contrato, com "Sem medição nova: nenhuma tela ou ação muda"
- **WHEN** o verificador roda
- **THEN** ele passa

### Requirement: Verificador de medição no CI
O CI de Pull Request MUST rodar o gerador de eventos em modo de comparação e o verificador de medição, e MUST falhar quando houver rota sem tela no catálogo, camada sem identificador, Bloc ou Cubit sem decisão de medição, evento ativo sem uso ou sem teste, parâmetro proibido, limite do GA4 estourado ou arquivo gerado desatualizado. O workflow de PR MUST NOT compilar com a medição ligada.

#### Scenario: Rota nova sem tela
- **GIVEN** um PR que acrescenta uma rota ao roteador sem entrada no catálogo
- **WHEN** o CI roda
- **THEN** o passo de contratos falha e cita a rota

#### Scenario: Evento sem teste
- **GIVEN** um evento ativo usado em `lib/` e ausente de `test/`
- **WHEN** o CI roda
- **THEN** o passo de contratos falha e cita o evento
