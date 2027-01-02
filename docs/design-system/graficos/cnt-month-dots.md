# CntMonthDots

Mostra doze meses como pontos: cheios os que contam, vazados os demais.

![CntMonthDots no tema claro: seis meses, ano em curso até setembro, últimos doze meses até novembro e nenhum](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-month-dots-claro.png#only-light)
![CntMonthDots no tema escuro: seis meses, ano em curso até setembro, últimos doze meses até novembro e nenhum](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-month-dots-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntmonthdots%2Festados)

**Pergunta que responde:** em quantos meses isto aconteceu?

## Anatomia

1. **Doze pontos**, com a inicial do mês.
2. **Ponto cheio**, em `primary`: o mês que conta.
3. **Ponto vazado:** o mês que não conta.
4. **Contorno fraco:** o mês que ainda não chegou ou que está sem dado.

Com `through`, o ano para no mês informado. Com `endsAt`, são os últimos doze meses, e o último ganha destaque.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Seis meses | Seis pontos cheios |
| Ano em curso, até setembro | Os três meses que faltam, apagados |
| Últimos doze meses, até novembro | A ordem começa em dezembro. Um mês está sem dado |
| Nenhum | Todos vazados |
| Valores ocultos | Nada some: não há valor |

## Quando usar e quando não usar

Use para:

- uma contagem de meses no fechamento do mês e na retrospectiva da Travessia.

Não use para:

- a leitura de cada mês: use [CntMonthStrip](cnt-month-strip.md);
- vários anos: use [CntYearRings](cnt-year-rings.md).

## Conteúdo

- `label` traz a leitura inteira: "Aporte em janeiro, março e abril".
- Mês em `unknown` não conta como falha.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** ouve só `label`, uma vez.
- **Cor:** cheio e vazado se distinguem sem a cor.
- **Movimento reduzido:** os pontos aparecem prontos.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `borderControl`, `borderFaint`, `textPrimary`, `textSecondary`.
- [Medidas](../fundamentos/_gerado/size.md): `controlSm`.

## Código

- Componente: [cnt_month_dots.dart](../../../lib/core/widgets/charts/cnt_month_dots.dart)
- História: [journey_stories.dart](../../../lib/widgetbook/stories/journey_stories.dart)

```dart
CntMonthDots(
  months: const {1, 2, 4, 5, 7, 8},
  through: 9,
  label: 'Aporte em janeiro, fevereiro, abril, maio, julho e agosto',
)
```

## Relacionados

- [CntMiniBars](cnt-mini-bars.md): os mesmos doze meses, com tamanho.

Conferido em 2027-01-02.
