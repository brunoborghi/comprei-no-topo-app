---
name: testing-and-quality-gates
description: Pirâmide de testes obrigatória, cobertura de regras financeiras, bloc_test, verificação de contratos e gates de qualidade antes de concluir qualquer tarefa.
---

# Regra 05 — Testes e Gates de Qualidade

## 1. Pirâmide de Testes Obrigatória

Toda nova feature ou delta OpenSpec aplicado no Flutter deve incluir testes nas 3 camadas:

1. **Testes Unitários de Domínio (`test/features/<feature>/domain/`) — Prioridade Máxima:**
   - 100% das fórmulas financeiras devem ter casos determinísticos com tolerância de centavos (`closeTo(expected, 0.01)`):
     - Preço médio ponderado e lucro/prejuízo em BRL e USD.
     - Curvas customizadas (CDI, %CDI, IPCA+, Selic, Prefixado) em dias úteis (252).
     - Diagrama do Cerrado (0 a 15 pontos).
     - Regras de IR Brasil (isenção de vendas em ações até R$ 20.000/mês, 15% swing trade, 20% FIIs/day trade, compensação de prejuízo).
     - Motor de deduplicação do Importador (`new`, `duplicate`, `conflict`).
2. **Testes de BLoC (`test/features/<feature>/presentation/bloc/`) — `bloc_test` + `mocktail`:**
   - Testar estado inicial, caminho feliz, erro (`Err(Failure)`), estados de loading/refreshing e cancelamento/debounce.
   - Mockar exclusivamente interfaces de `domain/repositories/` ou `domain/usecases/`.
3. **Testes de Serialização de Contratos (`test/features/<feature>/data/`) — Paridade Web/Flutter:**
   - Testar `Model.fromFirestore` / `Model.toFirestore` e `Model.fromJson` contra payloads reais extraídos de `openspec/contracts/firestore-contract.json` e `openspec/contracts/openapi.yaml`.
   - Garantir tolerância a campos opcionais ausentes (documentos antigos criados no protótipo web).
4. **Testes de Widget (`test/features/<feature>/presentation/widgets/`):**
   - Validar modo privacidade (`PrivacyMaskText` mascarando valores).
   - Validar ausência de `RenderFlex overflow` em viewports simulados de `360x800` (Mobile), `834x1194` (Tablet) e `1440x900` (Desktop).
   - Toda tela é conferida em seis larguras (390, 768, 1200, 1440, 1920 e 2560) com `testCume`, de `test/support/cume_widths.dart`: sem estouro, conteúdo até a margem direita e nenhum aviso ou texto de apoio preso em 680, nos dois temas, com e sem valores ocultos, mais 1920 a 150% e 2560 a 200%.

5. **Contrato visual (`test/core/theme/`, `test/tool/` e `tool/design/`):**
   - `design_tokens_publication_test.dart` compara `design-tokens.json` com o tema. Para publicar uma mudança: `flutter test tool/design/publish_tokens.dart`.
   - `palette_check_test.dart` confere contraste e distância entre cores de dados nos quatro temas.
   - `literals_check.cjs` compara os valores escritos à mão com `literals-baseline.json`. O inventário só diminui: ao retirar um literal, rode com `--update`.
   - Teste de cor, tamanho ou espaço compara com o token, não com o número copiado.

## 2. Gates de Qualidade Antes de Concluir Qualquer Tarefa

Nenhuma onda ou mudança OpenSpec é considerada concluída até que todos os comandos abaixo passem com 0 erros:

```bash
flutter analyze
flutter test --exclude-tags integration
node tool/architecture/check.cjs
node tool/design/literals_check.cjs
node tool/docs/links_check.cjs
```

`tool/architecture/check.cjs` precisa de `js-yaml` no `NODE_PATH`. Ver `tool/contracts/README.md`.

### Antes do push

A CI de um PR com código leva minutos, e cada push seguido cancela a execução em curso e recomeça do zero. Em 02/01/2027, 39 de 200 execuções tinham sido canceladas assim.

- Rode antes do push o que falha rápido: os verificadores Node acima e o `flutter analyze`.
- Junte as correções de uma rodada num push só.
- Não desenhe imagem de referência no Windows nem no macOS: ela difere da do Linux e a CI falha. Rode o workflow `Update Reference Images` no ramo (`gh workflow run update-goldens.yml --ref <ramo>`), baixe o artefato `reference-images` e versione as imagens depois de conferir. Passo a passo em `docs/guias/esteira.md`.
- Na CI, os arquivos de teste de um grupo rodam no mesmo processo. Não deixe estado global para trás: limpe com `tearDown` ou `addTearDown` o que o teste registrar ou alterar fora dele.
- Ao mover ou renomear uma página de `docs/`, corrija quem a cita no mesmo PR: `links_check.cjs` falha com link relativo para arquivo ou seção que não existe. Onde cada tipo de página mora está em `docs/decisoes/0000-como-documentamos.md`.
- PR só de documentação (`docs/`, `openspec/changes/`, `openspec/specs/`, `.agents/`, Markdown da raiz) não roda testes nem builds. Como a CI decide está em `docs/guias/esteira.md`.

E para entregas de onda (Onda 0, 1, 2, 3), validar compilação multiplataforma:
```bash
flutter build web --release
flutter build apk --debug   # quando Android SDK estiver disponível no ambiente
```

## 3. Critério de Aceite OpenSpec

- Cada `#### Scenario:` (Given/When/Then) do arquivo `openspec/specs/<capability>/spec.md` (ou do delta em `openspec/changes/<id>/specs/`) deve estar coberto por pelo menos um teste automatizado ou checklist verificável no PR.
- Se um requisito da spec conflitar com uma limitação real de plataforma mobile/web, documente a decisão e abra uma proposta de atualização em `openspec/changes/` para manter Repo A e Repo B sempre alinhados.
