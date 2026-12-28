# Tarefas

## 1. Vocabulário
- [ ] 1.1 Aplicar a tabela de `design.md` 1 a `CntTerm`, conferindo cada termo contra o cálculo; nome leigo antigo em `technical`; ajuda mostra "Também chamado de".
- [ ] 1.2 Trocar os rótulos escritos fora de `CntTerm` (bancada, Raio-X, Visão geral, Risco e metas, Proventos, Explorar, Independência, Imposto de Renda, Mercado).
- [ ] 1.3 Busca global continua achando o indicador pelo nome leigo antigo e pelo novo (teste).

## 2. Títulos
- [ ] 2.1 Aplicar `design.md` 2 e varrer as nove áreas por títulos em forma de pergunta ou frase.

## 3. Frase de leitura
- [ ] 3.1 Preferência "Mostrar leitura dos gráficos" (aparelho, padrão desligado), em Conta.
- [ ] 3.2 Peças de gráfico escondem a frase visível sem a preferência, mantendo-a no `Semantics` (teste por peça representativa e teste de que a altura não é reservada).
- [ ] 3.3 Retirar textos de apoio redundantes, listando cada um.

## 4. Lentes, tabela e tom
- [ ] 4.1 Rótulos "Técnica", "Fundamentalista", "Visão"; valores gravados intactos (teste de leitura de preferência antiga).
- [ ] 4.2 "Bancada" → "Tabela" na interface.
- [ ] 4.3 Tom descontraído desligado por padrão; quem já escolheu mantém a escolha (teste).

## 5. Especificações e documentos
- [ ] 5.1 Deltas em `specs/` desta mudança: `MODIFIED "Resposta em frase"` (frase no leitor de tela e opcional na tela), requisito novo "Termos de mercado nos rótulos", e os requisitos vigentes que citam "Preço"/"Negócio", "bancada" ou o tom padrão. `openspec validate termos-de-mercado --strict` válido.
- [ ] 5.2 Em `ux-experiencia-clara`, ajustar "Vocabulário único de indicadores" para não contradizer esta mudança.
- [ ] 5.3 Atualizar `AGENTS.md` (item das lentes), `.agents/rules/` e `docs/design-system/` onde citam os nomes antigos.

## 6. Verificação
- [ ] 6.1 `flutter analyze`, verificadores de `tool/design`, catálogo, arquitetura, `flutter test --exclude-tags integration --exclude-tags golden`.
- [ ] 6.2 Imagens conforme `design.md` 5.
- [ ] 6.3 Capturas por teste, antes e depois, de Visão geral, Raio-X e Meus ativos (tabela) em 390 e 1440 px, em `evidencias/`.

## Desvios
