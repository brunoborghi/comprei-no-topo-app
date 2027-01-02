# CntSwitch

Chave que liga e desliga, sem texto próprio. O efeito é imediato.

![CntSwitch no tema claro: desligado, ligado e os dois desabilitados](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-switch-claro.png#only-light)
![CntSwitch no tema escuro: desligado, ligado e os dois desabilitados](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-switch-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntswitch%2Festados)

## Anatomia

1. **Trilho**, de 36 por 20 px.
2. **Polegar**, de 16 px, que desliza.

## Variantes

Uma forma só. O rótulo (`label`) existe apenas para o leitor de tela.

## Estados

| Estado | O que muda |
|---|---|
| Ligada | Trilho violeta, com o polegar à direita |
| Desligada | Trilho vazio com contorno, e o polegar à esquerda |
| Cursor em cima | O trilho ou o contorno muda um tom |
| Foco | Anel em volta do trilho |
| Desabilitada (`onChanged` nulo) | Esmaece |

## Quando usar e quando não usar

Use para:

- uma chave numa linha que já tem o nome escrito, como a de uma tabela.

Não use para:

- preferência com título e explicação: use [CntPreferenceSwitch](cnt-preference-switch.md);
- escolha que só vale ao gravar: use [CntCheckbox](cnt-checkbox.md).

Hoje nenhuma tela o usa direto. A chave que aparece no app é a de [CntPreferenceSwitch](cnt-preference-switch.md).

## Acessibilidade

- **Teclado:** Tab chega à chave; Enter e Espaço trocam.
- **Leitor de tela:** lê `label` e se está ligada. O nome deve ser o que está escrito ao lado.
- **Alvo de toque:** ao menos 44 px, com margem invisível.
- **Estado:** não depende só da cor, porque o polegar muda de lado.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primaryButtonBg`, `primaryButtonHover`, `textOnPrimary`, `fieldWell`, `borderControl`, `textSecondary`, `focus`.
- [Medidas](../../fundamentos/_gerado/size.md): `avatarMd`, `iconLg`, `iconSm`, `touch`.
- [Movimento](../../fundamentos/_gerado/motion.md): `fast`.

## Código

- Componente: [cnt_choice.dart](../../../../lib/core/widgets/cnt_choice.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntSwitch(label: 'Avisos', value: enabled, onChanged: setEnabled)
```

## Relacionados

- [CntPreferenceSwitch](cnt-preference-switch.md): a mesma chave, com título e apoio.

Conferido em 2027-01-02.
