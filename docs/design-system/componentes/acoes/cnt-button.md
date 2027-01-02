# CntButton

Botão com rótulo, que faz alguma coisa na tela: salva, abre, filtra ou apaga. A cor e o contorno dizem quanto a ação pesa.

![CntButton no tema claro: seis variantes, desabilitado, em espera, três tamanhos, com seta, ligado e na largura toda](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-button-claro.png#only-light)
![CntButton no tema escuro: seis variantes, desabilitado, em espera, três tamanhos, com seta, ligado e na largura toda](https://brunoborghi.github.io/comprei-no-topo-app/img/acoes/cnt-button-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntbutton%2Festados)

## Anatomia

1. **Fundo:** cheio, contornado ou ausente, conforme a variante.
2. **Ícone à esquerda**, opcional. `leading` troca o ícone por um desenho com cor própria, como a marca de um serviço de entrada.
3. **Rótulo**, sempre presente.
4. **Complemento**, opcional, depois do rótulo: uma contagem, por exemplo.
5. **Ícone à direita**, opcional: a seta de quem abre uma lista.

## Variantes

| Variante | Aparência | Quando escolher |
|---|---|---|
| `primary` | Fundo violeta cheio | A ação principal. No máximo uma por região visível |
| `secondary` | Contorno, sem fundo | A ação de uma seção, ou a segunda opção ao lado da principal |
| `ghost` | Só texto, em violeta | Ação leve dentro de uma seção |
| `quiet` | Só texto, em cinza | Recusar ou cancelar |
| `danger` | Fundo vermelho cheio | Confirmar que algo será apagado |
| `dangerGhost` | Só texto, em vermelho | Oferecer a remoção, antes da confirmação |

Cada variante, menos `dangerGhost`, tem um construtor com o nome dela, como `CntButton.secondary`. `primary` é o padrão.

**Tamanho.** `sm` tem 32 px de altura, `md` tem 40 e `lg` tem 48. Na densidade compacta, `md` tem 36. O padrão é `md`. Com `expand`, o botão ocupa a largura toda.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | O botão cheio troca de cor. Os demais recebem um véu |
| Pressionado | O mesmo, um passo mais forte. O botão não encolhe |
| Foco | Anel na cor `focus` |
| Ligado (`selected`) | Fundo violeta suave e texto violeta: filtro ligado ou painel aberto. Não vale para os botões cheios |
| Desabilitado (`onPressed` nulo) | O botão inteiro esmaece |
| Em espera (`loading`) | O arco de [CntSpinner](../../../../lib/core/widgets/cnt_button.dart) entra no lugar do ícone e o toque não faz nada. Com `loadingLabel`, o rótulo muda e a largura é sempre a do maior dos dois, para o botão não pular |

## Quando usar e quando não usar

Use para:

- uma ação na tela ou no painel em que a pessoa está;
- abrir um filtro ou uma lista, com `trailingIcon` ou `selected`.

Não use para:

- ação sem lugar para o rótulo: use `CntIconButton`;
- levar a outra tela ou painel no meio do conteúdo: use `CntActionLink`;
- o rodapé de formulário, painel ou diálogo: use `CntActionBar`, que põe os botões na ordem certa;
- duas ações principais lado a lado: uma delas é `secondary`.

## Conteúdo

- Comece com verbo e diga o que acontece: "Salvar metas", e não "OK".
- O texto de espera é o mesmo verbo em andamento, com reticências: "Salvando…".
- Se a ação apaga, o rótulo diz isso: "Excluir", "Remover".

## Acessibilidade

- **Teclado:** Tab chega ao botão; Enter e Espaço acionam. Em espera ele continua focável, para o foco não se perder. Desabilitado, sai da ordem do Tab.
- **Leitor de tela:** lê o rótulo. Ao entrar em espera, o rótulo novo é anunciado sem a pessoa voltar ao botão. O arco não é lido.
- **Alvo de toque:** ao menos 44 px, com margem invisível quando o desenho é menor.
- **Contraste:** em alto contraste, o botão ligado ganha contorno. Os pares de cor são conferidos por [palette_check.dart](../../../../tool/design/palette_check.dart).
- **Movimento reduzido:** o arco fica parado.
- **Vibração:** leve ao tocar, e forte em `danger`. Só no aparelho: na Web não há.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primaryButtonBg`, `primaryButtonHover`, `primaryButtonPressed`, `dangerButtonBg`, `dangerButtonHover`, `dangerButtonPressed`, `textOnPrimary`, `textPrimary`, `textSecondary`, `primary`, `primarySoft`, `negative`, `borderControl`, `hover`, `pressed`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong`, e `labelStrong` em `sm`.
- [Medidas](../../fundamentos/_gerado/size.md): `controlSm`, `controlMd`, `controlLg`, `touch`, `iconSm`.
- [Raio](../../fundamentos/_gerado/radius.md) `control`, [opacidade](../../fundamentos/_gerado/opacity.md) `disabled` e [movimento](../../fundamentos/_gerado/motion.md) `instant`.

## Código

- Componente: [cnt_button.dart](../../../../lib/core/widgets/cnt_button.dart). As cores e medidas de cada variante estão em [cnt_action_styles.dart](../../../../lib/core/theme/cnt_action_styles.dart).
- História: [action_stories.dart](../../../../lib/widgetbook/stories/action_stories.dart)

```dart
CntButton(
  label: 'Salvar metas',
  loadingLabel: 'Salvando…',
  loading: saving,
  onPressed: save,
)
```

## Relacionados

- `CntIconButton`: só o ícone, com o nome no balão de ajuda.
- `CntActionLink`: leva a outra tela, com uma seta.
- `CntActionBar`: o rodapé com as ações de um painel.

Conferido em 2027-01-02.
