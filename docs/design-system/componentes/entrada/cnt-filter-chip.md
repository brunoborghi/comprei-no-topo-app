# CntFilterChip

Chip que liga um filtro, ou que mostra um filtro aplicado e o remove.

![CntFilterChip no tema claro: escolha única, múltipla com ícone e cor de classe, aplicado com remoção, com contagem e desabilitados](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-filter-chip-claro.png#only-light)
![CntFilterChip no tema escuro: escolha única, múltipla com ícone e cor de classe, aplicado com remoção, com contagem e desabilitados](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-filter-chip-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfilterchip%2Festados)

## Anatomia

1. **Marca**, opcional: ícone, cor da classe ou, em múltipla escolha, o tique.
2. **Rótulo**.
3. **Contagem** (`count`), opcional.
4. **X**, quando o chip remove.

## Variantes

| Variante | Como se liga | Quando escolher |
|---|---|---|
| Escolha única | `selected` | Um filtro exclui os outros |
| Múltipla (`multi`) | `selected`, com tique | Mais de um pode ficar ligado |
| Aplicado | `removeTooltip` | O chip inteiro remove o filtro |
| Aplicado, com X próprio | `removeTooltip` e `onRemove` | O chip faz uma coisa, e o X remove |

`dotColor` recebe a cor da classe do ativo, que vem do tema.

## Estados

| Estado | O que muda |
|---|---|
| Ligado | Fundo violeta suave, sem contorno |
| Cursor em cima e pressionado | Véu cinza |
| Foco | Anel. No X próprio, o anel fica só nele |
| Desabilitado (`enabled` falso) | Esmaece |

## Quando usar e quando não usar

Use para:

- filtros curtos, à vista, acima de uma lista;
- mostrar o que está filtrando a lista.

Não use para:

- uma escolha de formulário: use [CntChoiceChips](cnt-choice-chips.md);
- muitas opções no mesmo filtro: use [CntFilterMenu](cnt-filter-menu.md);
- informar sem clique: use `CntBadge`.

## Conteúdo

- O filtro aplicado diz a regra inteira: "DY acima de 6%".
- `removeTooltip` repete o filtro: "Remover DY acima de 6%".

## Acessibilidade

- **Teclado:** Tab chega ao chip; Enter e Espaço acionam. O X próprio é outra parada.
- **Leitor de tela:** lê o rótulo, a contagem e se está escolhido. O chip que remove lê também o balão.
- **Alvo de toque:** ao menos 44 px. O desenho é menor, com mínimo de 32 de altura.
- **Contraste:** em alto contraste, o chip ligado ganha contorno.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primarySoft`, `borderSubtle`, `textSecondary`, `hover`, `pressed`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`, e `caption` na contagem.
- [Medidas](../../fundamentos/_gerado/size.md): `controlSm`, `touch`, `iconXs`, `dot`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.
- [Movimento](../../fundamentos/_gerado/motion.md): `instant` no cursor e `fast` na escolha.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.

## Código

- Componente: [cnt_chips.dart](../../../../lib/core/widgets/cnt_chips.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntFilterChip(
  label: 'FIIs',
  dotColor: context.cnt.assetClassColor('FIIs'),
  multi: true,
  selected: filters.contains('FIIs'),
  onTap: () => toggle('FIIs'),
)
```

## Relacionados

- [CntChoiceChips](cnt-choice-chips.md): um grupo de chips com escolha única.
- [CntFilterBar](cnt-filter-bar.md): busca, painel e filtros aplicados.

Conferido em 2027-01-02.
