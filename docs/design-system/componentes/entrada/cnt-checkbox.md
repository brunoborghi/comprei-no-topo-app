# CntCheckbox

Caixa que marca um item, com efeito ao gravar. Vários itens podem ficar marcados.

![CntCheckbox no tema claro: desmarcada, marcada, em parte, com erro, desabilitada e sem rótulo à vista](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-checkbox-claro.png#only-light)
![CntCheckbox no tema escuro: desmarcada, marcada, em parte, com erro, desabilitada e sem rótulo à vista](https://brunoborghi.github.io/comprei-no-topo-app/img/entrada/cnt-checkbox-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntcheckbox%2Festados)

## Anatomia

1. **Caixa**, com o tique ou um traço.
2. **Rótulo**, à direita.

## Variantes

Uma forma só. Com `labelVisible` falso, o rótulo sai da tela e continua no leitor: é para a coluna de seleção de uma tabela.

## Estados

| Estado | O que muda |
|---|---|
| Desmarcada | Só o contorno |
| Marcada | Fundo violeta e tique |
| Em parte (`value` nulo) | Traço: só alguns dos itens abaixo estão marcados. O toque marca todos |
| Cursor em cima | Contorno mais forte |
| Erro | Contorno vermelho. A mensagem é de quem usa |
| Desabilitada (`onChanged` nulo) | Esmaece |

## Quando usar e quando não usar

Use para:

- escolher vários itens de uma lista;
- confirmar algo antes de gravar.

Não use para:

- preferência que muda na hora: use [CntPreferenceSwitch](cnt-preference-switch.md);
- escolha única: use [CntRadioGroup](cnt-radio-group.md);
- filtro de uma lista: use [CntFilterChip](cnt-filter-chip.md) com `multi`.

## Conteúdo

- O rótulo diz o que fica marcado: "FIIs", "Selecionar LUME3".

## Acessibilidade

- **Teclado:** Tab chega à caixa; Enter e Espaço trocam.
- **Leitor de tela:** lê o rótulo e se está marcada, desmarcada ou em parte.
- **Alvo de toque:** a caixa e o rótulo, com ao menos 44 px de altura.
- **Erro:** só o contorno muda. Escreva a mensagem ao lado, porque a cor sozinha não basta.
- **Movimento reduzido:** o tique aparece sem ser desenhado aos poucos.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primaryButtonBg`, `textOnPrimary`, `borderControl`, `textSecondary`, `negative`, `focus`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconMd` na caixa e `touch` no alvo.
- [Raio](../../fundamentos/_gerado/radius.md): `tag`.
- [Movimento](../../fundamentos/_gerado/motion.md): `fast`.

## Código

- Componente: [cnt_choice.dart](../../../../lib/core/widgets/cnt_choice.dart)
- História: [input_stories.dart](../../../../lib/widgetbook/stories/input_stories.dart)

```dart
CntCheckbox(
  label: 'FIIs',
  value: selected.contains('FIIs'),
  onChanged: (on) => toggle('FIIs', on),
)
```

## Relacionados

- [CntRadioGroup](cnt-radio-group.md): um item só.
- [CntPreferenceSwitch](cnt-preference-switch.md): efeito imediato.

Conferido em 2027-01-02.
