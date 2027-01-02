# CntAssetLogo

Logotipo do ativo, ou as iniciais dele quando não há imagem. No catálogo não há rede, e por isso só aparecem as iniciais.

![CntAssetLogo no tema claro: iniciais em três tamanhos, com a cor de uma classe e de um título de renda fixa](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-asset-logo-claro.png#only-light)
![CntAssetLogo no tema escuro: iniciais em três tamanhos, com a cor de uma classe e de um título de renda fixa](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-asset-logo-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntassetlogo%2Festados)

## Anatomia

1. **Quadro** de cantos arredondados, com borda.
2. **Imagem**, sobre fundo branco nos dois temas: muitos logotipos são escuros e transparentes.
3. **Iniciais**, quando não há imagem: até quatro letras na cor da classe, sobre a mesma cor bem suave.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `size` | O lado do quadro. Padrão: `CntSize.logoMd` | Use os tokens de logotipo, e não um número |
| `accentColor` | A cor das iniciais. Padrão: violeta | A cor da classe do ativo |
| `brandCode` | As iniciais, no lugar do código | Ativo sem código de bolsa |

## Estados

| Estado | O que aparece |
|---|---|
| À espera da imagem | As iniciais |
| Imagem chegou da rede | Entra com esmaecimento. Se já estava guardada, aparece direto |
| Imagem com erro | Volta às iniciais |
| Renda fixa, Tesouro e previdência | Sempre as iniciais: a imagem não é pedida |
| Sem código nem iniciais | Um ícone |

## Quando usar e quando não usar

Use para:

- a marca de um ativo ao lado do código.

Não use para:

- logotipo, código e nome: use [CntAssetCell](cnt-asset-cell.md);
- foto da pessoa: use [CntUserAvatar](cnt-user-avatar.md);
- o logotipo do produto: use `CntBrandMark`.

## Conteúdo

- O código do ativo precisa estar escrito ao lado: as iniciais podem estar cortadas.
- As imagens vêm da API, com a sessão da pessoa, pelo `AssetLogoScope` da moldura do app. Não carregue a imagem de outro lugar.

## Acessibilidade

- **Leitor de tela:** não é lido, porque o código ao lado já diz o ativo.
- **Contraste:** se a cor da classe não chega a 4,5:1 sobre o fundo, as iniciais usam a cor do texto. Em alto contraste, sempre.
- **Escala do texto:** o quadro não cresce, e as iniciais encolhem para caber.
- **Movimento reduzido:** a imagem aparece direto.

## Tokens

- [Medidas](../../fundamentos/_gerado/size.md): `logoXs`, `logoSm`, `logoMd`, `logoLg`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `elevated`, `borderFaint`, `borderSubtle`, `borderStrong`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `monogramFill`. [Raio](../../fundamentos/_gerado/radius.md): `control`. [Movimento](../../fundamentos/_gerado/motion.md): `fast`.

## Código

- Componente: [cnt_asset_logo.dart](../../../../lib/core/widgets/cnt_asset_logo.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntAssetLogo(
  ticker: asset.ticker,
  size: CntSize.logoSm,
  accentColor: context.cnt.assetClassColor(asset.assetClass),
)
```

## Relacionados

- [CntAssetCell](cnt-asset-cell.md): com código e nome.
- [CntUserAvatar](cnt-user-avatar.md): a foto da conta.

Conferido em 2027-01-02.
