## Resumo

<!-- Descreva o que muda e por quê. -->

## Change OpenSpec / Contratos
- [ ] Referencia uma change OpenSpec (se aplicável): `openspec/changes/<id>`
- [ ] Impacto em `openapi.yaml`, `firestore-contract.json` ou `design-tokens.json` revisado (ou N/A)

## Medição

<!-- Obrigatório. Regra: .agents/rules/10-product-analytics.md -->
- [ ] A proposta tem a seção "Medição" e os eventos estão em `analytics-events.json` (ou: sem medição nova, com o motivo no resumo)
- [ ] Tela, camada e Bloc novos têm nome de tela, `surface` e entrada em `coverage.json`
- [ ] Cada evento novo tem teste, e nenhum carrega valor, quantidade, texto digitado ou mensagem de erro

## Checklist de Validação
- [ ] `flutter analyze` com 0 erros/warnings
- [ ] `flutter test` 100% verde
- [ ] Responsividade verificada (`<768px`, `768px–1199px`, `>=1200px`) nos temas Dark/Light (quando houver mudança de UI)
- [ ] Nenhuma keystore, `key.properties` ou segredo versionado

## Arquitetura e design

- [ ] Apliquei [as diretrizes de arquitetura e design](../docs/arquitetura-e-design.md) e validei as dependências.
- [ ] Registrei eventos, concorrência, cancelamento e isolamento A → B quando há sessão.
- [ ] Validei a captura compartilhada, as unidades financeiras e os estados de erro.
- [ ] Registrei custo e pausa de consultas automáticas ou indiquei que não mudaram.
- [ ] Para UI, anexei evidência de teclado, privacidade, escala de texto, temas e larguras afetadas.
