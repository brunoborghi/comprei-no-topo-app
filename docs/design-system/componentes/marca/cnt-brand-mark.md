# CntBrandMark

O símbolo do produto: a linha sobe, o alfinete marca a compra, o preço cai e a linha termina acima do topo antigo.

![CntBrandMark no tema claro: o símbolo em cinco tamanhos, do micro à vitrine](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-brand-mark-claro.png#only-light)
![CntBrandMark no tema escuro: o símbolo em cinco tamanhos, do micro à vitrine](https://brunoborghi.github.io/comprei-no-topo-app/img/marca/cnt-brand-mark-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fmarca%2Fcntbrandmark%2Festados)

## Anatomia

1. **Linha**, na cor da marca.
2. **Alfinete**, no ponto da compra.
3. **Topo antigo**, tracejado.
4. **Vale** hachurado, só no maior peso.

Não tem moldura, fundo, sombra nem gradiente.

## Variantes

O peso sai do tamanho (`size`):

| Peso | Tamanho | O que muda |
|---|---|---|
| Vitrine | 96 px ou mais | Tem o vale hachurado |
| Padrão | 28 a 95 px | Linha, alfinete e topo antigo |
| Pequeno | 22 a 27 px | Sem o topo antigo, com traço mais grosso |
| Micro | Menos de 22 px | O mesmo, com o traço mais grosso de todos |

`colors` recebe as cores de outra superfície. Sobre o painel grafite da entrada, passe `context.cnt.graphite`.

## Estados

| Estado | Quando usar |
|---|---|
| Parado (padrão) | Em todo lugar |
| `animate` | O símbolo se desenha uma vez, na abertura |
| `loop` | Ele se desenha de novo enquanto a moldura espera uma resposta |

Os dois movimentos não têm exemplo no catálogo.

## Quando usar e quando não usar

Use para:

- a barra lateral, a entrada, a abertura e o cartão de compartilhar, ao lado do nome.

Não use para:

- ilustrar um vazio ou uma falha: use [CntPinArt](cnt-pin-art.md);
- marcar uma compra: use [CntPin](cnt-pin.md);
- a espera de um conteúdo: use [CntPending](../retorno/cnt-pending.md);
- dentro de um quadrado colorido.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** o símbolo não tem nome próprio: quem fala é o "Comprei no Topo" ao lado. Sozinho, quem usa precisa dar o nome.
- **Movimento reduzido:** fica parado, mesmo com `animate` ou `loop`.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `pin` e `textTertiary`. [Movimento](../../fundamentos/_gerado/motion.md): `brandMark`. [Opacidade](../../fundamentos/_gerado/opacity.md): `hatch`.
- [Medidas](../../fundamentos/_gerado/size.md): `logoXs`, `logoSm`, `logoMd` e `logoLg`.

## Código

- Componente: [cnt_primitives.dart](../../../../lib/core/widgets/cnt_primitives.dart)
- História: [brand_stories.dart](../../../../lib/widgetbook/stories/brand_stories.dart)

```dart
const CntBrandMark(size: CntSize.logoMd)
```

## Relacionados

- [Logotipo Travessia](../../marca/README.md): a geometria, as assinaturas e os ícones fora do app.
- [CntStartupLoader](../retorno/cnt-startup-loader.md): a abertura.

Conferido em 2027-01-02.
