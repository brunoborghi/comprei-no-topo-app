# CntDelta

Variação, com seta e sinal. Os dois dizem o mesmo que a cor, que nunca é a única diferença.

![CntDelta no tema claro: subida, queda, zero, neutro e sem dado em texto, sobre fundo suave e em tabela, e as formas em pontos, dinheiro e com período](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-delta-claro.png#only-light)
![CntDelta no tema escuro: subida, queda, zero, neutro e sem dado em texto, sobre fundo suave e em tabela, e as formas em pontos, dinheiro e com período](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-delta-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntdelta%2Festados)

## Anatomia

1. **Seta** para cima ou para baixo.
2. **Sinal:** "+" ou "−".
3. **Número e unidade:** %, p.p. ou dinheiro. O símbolo da unidade é um pouco menor.
4. **Período**, opcional, em cinza: "hoje", "no mês", "em 12 meses".

## Variantes

**O que mede:**

| Construtor | Exemplo | Quando escolher |
|---|---|---|
| `CntDelta` | +2,14% | Variação percentual |
| `CntDelta.points` | +5,8 p.p. | Diferença entre dois percentuais. Uma casa |
| `CntDelta.money` | +R$ 1.240,00 · +2,14% | Variação em dinheiro, com o percentual opcional |

**Aparência** (`variant`):

| Variante | Quando escolher |
|---|---|
| `text` | O padrão |
| `pill` | Sobre fundo suave, para destacar numa linha de lista |
| `inline` | Tabela densa. Sem seta; o sinal continua |

`neutral` tira a cor, para quando subir não é bom nem ruim, como o peso de uma classe. `style` troca a tipografia; a cor continua sendo a da variação.

## Estados

| Estado | O que aparece |
|---|---|
| Zero | Sem seta, sem sinal, em cinza. Vale o número já arredondado: 0,001 é "0,00%" |
| Sem dado | Um travessão |
| Valores ocultos, só dinheiro | Cinco pontos |
| Valores ocultos, dinheiro e percentual | Cinco pontos no dinheiro. O percentual, a seta e a cor continuam |
| Valores ocultos, só percentual | Nada muda: percentual não é coberto |

`CntDelta.money` já nasce privado. Para variação de mercado, que é pública, passe `private: false`. Nos outros dois construtores, `private` não tem efeito.

## Quando usar e quando não usar

Use para:

- toda variação, no lugar de um percentual colorido à mão.

Não use para:

- valor que não é variação: use [CntAmount](cnt-amount.md);
- percentual sem direção, como um peso ou um rendimento: use texto;
- estado de um registro: use [CntBadge](cnt-badge.md).

## Conteúdo

- Falta de dado é nulo, e não zero.
- O período é curto e em minúsculas, porque continua a frase.

## Acessibilidade

- **Leitor de tela:** "Alta de 2,14 por cento hoje", "Queda de…" ou "Sem variação". Sem dado, lê "sem dado". Só dinheiro e oculto, lê "valor oculto".
- **Cor:** a seta ou o sinal diz o mesmo. `inline` mantém o sinal.
- **Teclado:** não recebe foco.
- **Escala do texto:** a seta cresce junto.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `positive`, `negative`, `positiveSoft`, `negativeSoft`, `hover`, `textSecondary`, `textTertiary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong` e, no período, `caption`.
- [Raio](../../fundamentos/_gerado/radius.md): `tag`, em `pill`.

## Código

- Componente: [cnt_numbers.dart](../../../../lib/core/widgets/cnt_numbers.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntDelta(change, period: 'hoje')

CntDelta.points(gap)

CntDelta.money(result, percent: resultPct)
```

## Relacionados

- [CntAmount](cnt-amount.md): o valor, sem comparação.
- [CntMetric](cnt-metric.md): recebe a variação em `change`.
- [CntPeriodReturns](cnt-period-returns.md): a mesma variação em várias janelas.

Conferido em 2027-01-02.
