# CntActionLink

Texto violeta com uma seta, que leva a outra tela ou abre um painel. A seta avisa que a pessoa vai sair dali.

![CntActionLink no tema claro: o link com seta, para fora do app, desabilitado e com texto longo no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-link-claro.png#only-light)
![CntActionLink no tema escuro: o link com seta, para fora do app, desabilitado e com texto longo no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-action-link-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntactionlink%2Festados)

## Anatomia

1. **Texto**, com o destino.
2. **Seta** à direita. Anda 2 px quando o cursor está em cima.

## Variantes

| Variante | Ícone | Quando escolher |
|---|---|---|
| Normal | Seta | O destino é dentro do app |
| `external` | Seta saindo de um quadro | O destino abre fora do app, como o site da Receita |

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | Véu cinza, e a seta anda. Em `external`, o ícone fica parado |
| Pressionado | Véu mais forte |
| Foco | Anel na cor `focus` |
| Desabilitado (`onTap` nulo) | Esmaece |

O texto longo quebra de linha, sem reticências.

## Quando usar e quando não usar

Use para:

- o detalhe de um bloco: "Ver extrato";
- uma fonte fora do app, com `external`.

Não use para:

- gravar, confirmar ou apagar: use [CntButton](cnt-button.md);
- os caminhos calculados de uma tela: use [CntPathList](../navegacao/cnt-path-list.md);
- um card inteiro que abre um detalhe: use `CntLinkCard`.

## Conteúdo

- Diga para onde vai: "Ver extrato", e não "Saiba mais".
- Não escreva a seta no texto.

## Acessibilidade

- **Teclado:** Tab chega ao link; Enter e Espaço abrem.
- **Leitor de tela:** lê o texto e o papel de link. Em `external`, acrescenta "Abre em outra janela".
- **Alvo de toque:** ao menos 44 px, com margem invisível.
- **Movimento reduzido:** a seta muda de lugar sem animação.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `hover`, `pressed`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`.
- [Movimento](../../fundamentos/_gerado/motion.md): `instant`.

## Código

- Componente: [cnt_actions.dart](../../../../lib/core/widgets/cnt_actions.dart). Por dentro é um `CntButton.ghost` em `sm`.
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntActionLink(label: 'Ver extrato', onTap: openStatement)
```

## Relacionados

- [CntButton](cnt-button.md): faz alguma coisa na tela em que está.
- [CntPathList](../navegacao/cnt-path-list.md): até três caminhos, um por linha.

Conferido em 2027-01-02.
