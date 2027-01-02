# CntPreferenceSwitch

Linha que liga ou desliga uma preferência, com título e explicação. O efeito é imediato.

![CntPreferenceSwitch no tema claro: desligado com apoio e ícone, ligado e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-preference-switch-claro.png#only-light)
![CntPreferenceSwitch no tema escuro: desligado com apoio e ícone, ligado e desabilitado](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-preference-switch-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntpreferenceswitch%2Festados)

## Anatomia

1. **Ícone**, opcional.
2. **Título** e **apoio**, este opcional.
3. **Chave**, à direita, igual à de [CntSwitch](cnt-switch.md).

## Variantes

Uma forma só. O apoio e o ícone entram quando o título sozinho não basta.

## Estados

| Estado | O que muda |
|---|---|
| Ligado | Trilho violeta, com o polegar à direita |
| Desligado | Trilho vazio com contorno, e o polegar à esquerda |
| Cursor em cima | A chave muda um tom |
| Foco | Anel em volta da chave |
| Desabilitado (`onChanged` nulo) | Esmaece. O apoio deve dizer o motivo |

## Quando usar e quando não usar

Use para:

- preferência da conta ou do aparelho: avisos, densidade, leitura dos gráficos.

Não use para:

- escolha que só vale ao gravar: use [CntCheckbox](cnt-checkbox.md);
- escolha entre duas formas com nome próprio: use [CntSegmentedTabs](../navegacao/cnt-segmented-tabs.md);
- ligar um filtro: use [CntFilterChip](cnt-filter-chip.md).

## Conteúdo

- O título nomeia a coisa, sem verbo: "Avisos de pagamento".
- O apoio diz o que muda com a chave ligada: "Mostra os proventos da semana."

## Acessibilidade

- **Teclado:** Tab chega à linha, uma parada só. Enter e Espaço trocam.
- **Leitor de tela:** lê o título, o apoio e se está ligado, num anúncio só.
- **Alvo de toque:** a linha inteira, com ao menos 44 px.
- **Movimento reduzido:** o polegar troca de lado sem deslizar.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primaryButtonBg`, `primaryButtonHover`, `textOnPrimary`, `fieldWell`, `borderControl`, `textSecondary`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong` no título e `label` no apoio.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`, `avatarMd`, `iconLg`, `iconMd`, `iconSm`.
- [Movimento](../../fundamentos/_gerado/motion.md): `fast`.

## Código

- Componente: [cnt_choice.dart](../../../../lib/core/widgets/cnt_choice.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntPreferenceSwitch(
  title: 'Avisos de pagamento',
  subtitle: 'Mostra os proventos da semana.',
  icon: LucideIcons.bell,
  value: enabled,
  onChanged: setEnabled,
)
```

## Relacionados

- [CntSwitch](cnt-switch.md): só a chave.
- [CntCheckbox](cnt-checkbox.md): marca um item, com efeito ao gravar.

Conferido em 2027-01-02.
