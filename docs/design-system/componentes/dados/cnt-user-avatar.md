# CntUserAvatar

Foto da conta da pessoa. Sem foto, mostra as iniciais; sem iniciais, um ícone.

![CntUserAvatar no tema claro: círculos com iniciais em três tamanhos e um sem iniciais, com o ícone de pessoa](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-user-avatar-claro.png#only-light)
![CntUserAvatar no tema escuro: círculos com iniciais em três tamanhos e um sem iniciais, com o ícone de pessoa](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-user-avatar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntuseravatar%2Festados)

## Anatomia

1. **Círculo**, com borda fina e fundo violeta suave.
2. **Foto, iniciais ou ícone.**

## Variantes

`size` muda o diâmetro. O padrão é `CntSize.avatarMd`, e as iniciais e o ícone acompanham.

## Estados

| Estado | O que aparece |
|---|---|
| Com foto (`photoUrl`) | A foto, cortada no círculo. Sem exemplo no catálogo, que não tem rede |
| Foto a caminho ou com erro | As iniciais |
| Endereço que não é `http` nem `https` | As iniciais |
| Sem iniciais | O ícone de pessoa |
| Alto contraste | Borda forte |

## Quando usar e quando não usar

Use para:

- a conta conectada, no menu e em Minha conta.

Não use para:

- marca de um ativo: use [CntAssetLogo](cnt-asset-logo.md);
- o logotipo do produto: use `CntBrandMark`.

## Conteúdo

- Passe uma ou duas letras.
- Não ponha foto nem nome de pessoa real em exemplo ou teste.

## Acessibilidade

- **Leitor de tela:** o componente não dá nome à imagem. Escreva o nome da pessoa ao lado ou no controle em volta.
- **Teclado e toque:** não é um controle. Para abrir um menu, ponha-o dentro de um botão.
- **Escala do texto:** o círculo não cresce, e as iniciais encolhem para caber.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primarySoft` sobre `card`, `focus`, `borderFaint`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `avatarMd`.

## Código

- Componente: [cnt_primitives.dart](../../../../lib/core/widgets/cnt_primitives.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntUserAvatar(
  initials: user.initials,
  photoUrl: user.photoUrl,
)
```

## Relacionados

- [CntAssetLogo](cnt-asset-logo.md): a marca de um ativo.

Conferido em 2027-01-02.
