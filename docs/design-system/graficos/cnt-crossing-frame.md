# CntCrossingFrame

Conta uma travessia: a compra, a queda e, se houve, a volta ao preço pago.

![CntCrossingFrame no tema claro: em travessia rasa e funda, superado com ganho pequeno e grande, dois pontos, série plana, valores ocultos, estreita, com texto a 200% e larga](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-crossing-frame-claro.png#only-light)
![CntCrossingFrame no tema escuro: em travessia rasa e funda, superado com ganho pequeno e grande, dois pontos, série plana, valores ocultos, estreita, com texto a 200% e larga](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-crossing-frame-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntcrossingframe%2Festados)

**Pergunta que responde:** quanto tempo este ativo passou abaixo do que paguei, e já voltou?

## Anatomia

1. **Cabeçalho:** "Nº 01", o código do ativo e a variação em percentual.
2. **Nível tracejado:** o preço pago.
3. **Alfinete** na compra, em `pin`.
4. **Linha do preço**, da compra até hoje.
5. **Vale:** a área entre a linha e o nível, quando o preço está abaixo.
6. **Ganho:** a área acima do nível, depois que o preço o supera.
7. **Duração**, em letra grande, e a **frase**.
8. **Rodapé:** a data da compra e o preço pago.

`CntCrossingStatus` diz se a travessia segue (`crossing`) ou foi superada (`overcome`). A linha é `primary` só na superada.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Em travessia, rasa e funda | O vale pequeno e o grande |
| Superado, com ganho pequeno e grande | A área acima do nível |
| Dois pontos | O mínimo para haver linha |
| Série plana | A linha junto do nível |
| Valores ocultos, no tom descontraído | Some o preço pago. O percentual e a duração ficam |
| Estreita, também com texto a 200% | O texto quebra, sem encolher |
| Larga | O desenho se estende |

## Quando usar e quando não usar

Use para:

- as compras feitas perto do topo, na aba Topos da Travessia.

Não use para:

- o preço com leitura ponto a ponto: use [CntSummitChart](cnt-summit-chart.md) ou o [TradingView](tradingview.md);
- uma série com mais de 60 pontos. Reduza antes: o componente recusa.

## Conteúdo

- A frase fala do tempo e da espera, não do dinheiro. Ela funciona com os valores ocultos.
- Não comemore o ganho: a Travessia premia comportamento.
- Uma queda de centavos não parece funda. A escala tem uma altura mínima em relação ao preço.

## Acessibilidade

- **Teclado:** o card é um alvo só, e só se houver `onTap`.
- **Leitor de tela:** ouve uma frase única com o ativo, a duração, a variação e a compra.
- **Tabela:** não tem. São poucos dados, e a frase os diz.
- **Cor:** o nível tracejado e o texto dizem de que lado está o preço.
- **Movimento reduzido:** aparece pronto. Sem isso, `entrance` o desenha uma vez por visita.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `pin`, `textSecondary`, `textTertiary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `areaTop`, `surface`.
- [Medidas](../fundamentos/_gerado/size.md): `pin`.

## Código

- Componente: [cnt_crossing_frame.dart](../../../lib/core/widgets/charts/cnt_crossing_frame.dart)
- História: [crossing_stories.dart](../../../lib/widgetbook/stories/crossing_stories.dart)

```dart
CntCrossingFrame(
  order: 1, ticker: 'ALFA3',
  prices: prices, paid: paid, paidLabel: paidText,
  boughtOn: boughtOn, changePct: change,
  status: CntCrossingStatus.crossing,
  duration: duration, sentence: sentence,
  masked: masked,
)
```

## Relacionados

- [CntJourneyChart](cnt-journey-chart.md): a história da carteira inteira.

Conferido em 2027-01-02.
