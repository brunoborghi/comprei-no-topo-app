## Resumo

<!-- Descreva o que muda e por quê. -->

## Change OpenSpec / Contratos
- [ ] Referencia uma change OpenSpec (se aplicável): `openspec/changes/<id>`
- [ ] Impacto em `openapi.yaml`, `firestore-contract.json` ou `design-tokens.json` revisado (ou N/A)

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

## Evidências para revisão

Seguir [o padrão de entrega](../CONTRIBUTING.md). Omitir dados sensíveis e justificar o que não se aplica.

- Cenário, teste de regressão e resultado por ambiente e revisão
- Risco, acesso negado e dados que podem chegar aos logs
- Tempo de CI, custo da operação e reversão
- Pendências, bloqueios e vínculo da mudança irmã, quando houver
