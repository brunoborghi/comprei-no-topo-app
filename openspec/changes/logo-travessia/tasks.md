# Tarefas

## 1. Símbolo
- [x] 1.1 `CntBrandMark` desenha o Travessia na grade de 64, com quatro pesos por tamanho e `colors` opcional.
- [x] 1.2 Linha do tempo de 36 quadros na ordem da história; parado com movimento reduzido.
- [x] 1.3 `CntColors.brandPinOnLight`; saem `brandGradStart`, `brandGradEnd` e `brandPeakDot`.
- [x] 1.4 Entrada passa as cores do painel grafite.

## 2. Abertura e ícones
- [x] 2.1 `web/index.html`: SVG novo e a mesma linha do tempo em CSS, nos dois temas.
- [x] 2.2 `favicon.svg` (em `assets/branding` e `web`), `favicon.png`, `Icon-192`, `Icon-512` e mascaráveis.
- [x] 2.3 Android: primeiro plano, fundo, monocromático, abertura e `mipmap-*`.
- [x] 2.4 iOS: os quinze arquivos de `AppIcon.appiconset`, sem canal alfa.

## 3. Catálogo e documentos
- [x] 3.1 Página `CntBrandMark`: quatro pesos, sobre grafite e com o nome.
- [x] 3.2 Fundamentos, Marca: regra do logotipo e os pesos por tamanho.
- [x] 3.3 `docs/design-system/marca/README.md` e os SVG de origem.
- [x] 3.4 `componentes.md`, `tokens.md`, `pendencias.md`, `AGENTS.md`, `.agents/rules/03` e `08`.

## 4. Especificações
- [x] 4.1 Deltas em `specs/`: `MODIFIED "Android Adaptive Launcher Icon"`, `MODIFIED "Entrada com a linguagem Cume"`, `MODIFIED "Elementos de assinatura"`, e os requisitos novos "Logotipo Travessia" e "Ícones da marca no iOS e na Web".
- [ ] 4.2 `openspec validate logo-travessia --strict`.

## 5. Verificação
- [x] 5.1 `node tool/architecture/check.cjs`, `literals_check.cjs`, `catalog_check.cjs` e `material_check.cjs`.
- [ ] 5.2 `flutter analyze`.
- [ ] 5.3 `flutter test --exclude-tags integration --exclude-tags golden`.
- [ ] 5.4 Imagens de referência do artefato `golden-diff`.
- [ ] 5.5 Ícone adaptativo e monocromático num Android real; conjunto do iOS num iPhone.

## Desvios

- **Sem Flutter no ambiente de escrita.** As tarefas 4.2 e 5.2 a 5.4 ficam para o CI do PR. O código Dart foi escrito sem analisador.
- **Rosa do alfinete.** O estudo usa `#FC7182`; a marca usa `pin`, `#FF7686`. Motivo em `design.md` 3.
- **Limites de peso.** O estudo dá "32 a 120" para o padrão e desenha o padrão a 30 px na barra lateral. O limite ficou em 30.
- **`favicon.png` com fundo.** O estudo mostra a aba sem fundo. O PNG não troca de cor com o tema do navegador, e por isso leva o ícone noite.
- **`.agents/rules/08`.** A seção do favicon citava `#120E20` como cor do tema, que a especificação já proíbe. Corrigido para `#0E0E12`.
