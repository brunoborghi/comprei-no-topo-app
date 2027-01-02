# CntIconButton

Botão só com o ícone, para uma ação conhecida onde o rótulo não cabe. O nome da ação aparece no balão de ajuda.

![CntIconButton no tema claro: quatro variantes, ligado, desabilitados e três tamanhos](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-icon-button-claro.png#only-light)
![CntIconButton no tema escuro: quatro variantes, ligado, desabilitados e três tamanhos](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-icon-button-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcnticonbutton%2Festados)

## Anatomia

1. **Fundo:** ausente, contornado ou cheio, conforme a variante.
2. **Ícone**, no centro de um quadrado.
3. **Contagem** (`badge`), opcional, no canto: um número ou só um ponto.
4. **Balão de ajuda** (`tooltip`), obrigatório.

## Variantes

| Variante | Aparência | Quando escolher |
|---|---|---|
| `ghost` | Só o ícone, em cinza | O caso comum. É o padrão |
| `outlined` | Contorno | O ícone está solto e precisa parecer um controle |
| `filled` | Fundo cinza | Sobre um fundo em que o contorno pesaria |
| `primary` | Fundo violeta | A ação principal, onde o rótulo não cabe, como no cabeçalho do celular |

**Tamanho.** `sm` tem 32 px com ícone de 16, `md` tem 40 com ícone de 18, e `lg` tem 44 com ícone de 20. Na densidade compacta, `md` tem 36. O padrão é `md`.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | Véu cinza. Em `primary`, o violeta muda |
| Pressionado | O mesmo, um passo mais forte |
| Foco | Anel na cor `focus` e balão aberto |
| Ligado (`selected`) | Fundo violeta suave e ícone violeta: favorito marcado, valores ocultos. Não vale para `primary` |
| Desabilitado (`onPressed` nulo) | Esmaece |

## Quando usar e quando não usar

Use para:

- ação que a pessoa reconhece pelo desenho: fechar, buscar, atualizar, favoritar;
- ação repetida em cada linha de uma lista.

Não use para:

- ação que só se entende lendo a ajuda: use [CntButton](cnt-button.md);
- várias ações do mesmo item: use [CntActionMenu](cnt-action-menu.md);
- ligar e desligar uma preferência: use [CntSwitch](../entrada/cnt-switch.md).

## Conteúdo

- O balão diz a ação, com verbo: "Atualizar cotações".
- Se o botão liga e desliga, o texto diz o que o próximo toque faz: "Remover dos favoritos".
- A contagem não é lida. Ponha o que ela conta no balão: "Avisos, 2 não lidos".

## Acessibilidade

- **Teclado:** Tab chega ao botão; Enter e Espaço acionam. Desabilitado, sai da ordem do Tab.
- **Leitor de tela:** lê o texto de `tooltip`, junto do papel de botão.
- **Alvo de toque:** ao menos 44 px, com margem invisível. `tight` tira a margem e só serve dentro de um campo, que já é um alvo.
- **Contraste:** em alto contraste, o botão ligado ganha contorno.
- **Vibração:** leve ao tocar. Só no aparelho.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, `textOnPrimary`, `primary`, `primarySoft`, `primaryButtonBg`, `primaryButtonHover`, `primaryButtonPressed`, `elevated`, `borderControl`, `hover`, `pressed`, `focus`.
- [Medidas](../../fundamentos/_gerado/size.md): `controlSm`, `controlMd`, `touch`, `iconSm`, `iconMd`, `iconLg`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.

## Código

- Componente: [cnt_button.dart](../../../../lib/core/widgets/cnt_button.dart). As cores e medidas estão em [cnt_action_styles.dart](../../../../lib/core/theme/cnt_action_styles.dart).
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntIconButton(
  icon: LucideIcons.refreshCw,
  tooltip: 'Atualizar cotações',
  onPressed: refresh,
)
```

## Relacionados

- [CntButton](cnt-button.md): com o rótulo à vista.
- [CntActionMenu](cnt-action-menu.md): várias ações atrás de um ícone.
- `CntCount`: a contagem que vai em `badge`.

Conferido em 2027-01-02.
