# Marca Travessia: o logotipo passa a ser a linha e o alfinete

## Por quê

O logotipo era o único lugar do produto fora da gramática da marca: um quadrado com gradiente e uma linha que terminava em queda. A ilustração de entrada (`CntPinChart`) já conta a história certa: a linha sobe, o alfinete marca a compra no topo, a linha cai e termina acima do topo antigo. O logotipo passa a ser essa mesma história em quatro pontos.

## O que muda

1. **Desenho**: `CntBrandMark` desenha a Travessia em grade de 64, com inclinação 3:2. A linha termina acima do topo antigo o mesmo tanto que o vale tem de fundo.
2. **Sem moldura**: sai o quadrado com gradiente. A marca fica direto sobre o fundo e usa as cores do tema: `primary` na linha, `pin` no alfinete e na hachura, `textTertiary` no nível tracejado.
3. **Quatro pesos ópticos**, escolhidos pelo tamanho: micro (abaixo de 22), pequeno (abaixo de 28, sem o nível), padrão e vitrine (a partir de 96, com o vale hachurado).
4. **Painel grafite**: quem desenha a marca sobre o painel da entrada passa `colors: context.cnt.graphite`.
5. **Movimento**: a mesma duração (`CntMotion.brandMark`, 36 quadros a 30 fps). A linha sobe, espera a compra, cai, espera no vale e passa do topo. Só o alfinete passa do ponto antes de assentar. `web/index.html` repete a mesma linha do tempo.
6. **Ícones**: `web/favicon.svg`, `web/favicon.png`, `web/icons`, `android/**/ic_launcher.png` e `ios/**/AppIcon.appiconset` com a marca nova sobre `#0E0E12`.

## O que não muda

A API de `CntBrandMark` (`size`, `animate`, `loop`) e a duração do desenho. Nenhum token novo. O movimento reduzido continua mostrando a marca pronta. O nome ao lado da marca continua sendo texto do tema.

## Impacto

`lib/core/widgets/cnt_primitives.dart`, `auth_login_gate.dart`, a história `CntBrandMark` do catálogo, `web/index.html`, os ícones das três plataformas e os testes `boot_identity_test.dart` e `loading_host_test.dart`. As imagens de referência em `test/golden` que mostram a marca precisam ser regeradas. `AGENTS.md` deixa de dizer que o gradiente fica restrito ao logotipo.
