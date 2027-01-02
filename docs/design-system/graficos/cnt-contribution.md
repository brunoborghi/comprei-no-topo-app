# CntContribution

Mostra quanto cada classe ou ativo somou ou tirou do resultado, em reais.

![CntContribution no tema claro: só ganhos, ganhos e perdas por ativo, celular, sem resultado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-contribution-claro.png#only-light)
![CntContribution no tema escuro: só ganhos, ganhos e perdas por ativo, celular, sem resultado e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-contribution-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntcontribution%2Festados)

**Pergunta que responde:** de onde veio o resultado?

## Anatomia

1. **Nome** da classe ou do ativo.
2. **Barra a partir do zero:** ganho para a direita, perda para a esquerda.
3. **Valor**, com sinal.
4. **Parte do total**, em percentual.
5. **"Outros (N)":** as menores, quando há mais de oito. Abre a tabela.
6. **Nota**, quando há ganhos e perdas juntos ou posição sem preço.

A ordem vai do maior ganho à maior perda, e "Outros" fica no fim. O que entra em "Outros" é escolhido pelo tamanho, sem o sinal: uma perda grande nunca some ali.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Só ganhos | A parte é sobre o resultado |
| Ganhos e perdas, por ativo | A parte é sobre a soma dos ganhos, e a nota diz isso |
| Celular | O nome acima da barra |
| Sem resultado | A frase "Sem resultado no período." |
| Carregando | O esqueleto das linhas |
| Valores ocultos | Some o dinheiro. A barra e a parte ficam. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- a atribuição do resultado por classe ou por ativo.

Não use para:

- chegar a um total passo a passo: use [CntWaterfall](cnt-waterfall.md);
- a rentabilidade em percentual de cada ativo: o gráfico fala da parte no resultado.

## Conteúdo

- `heading` nomeia a primeira coluna: "Classe" ou "Ativo".
- A frase: "Ações BR responderam por 46% do resultado."

## Acessibilidade

- **Teclado:** as setas trocam de linha; Enter abre, se há `onOpen`; Esc solta.
- **Leitor de tela:** ouve nome, valor e parte.
- **Tabela:** todas as linhas, também as de "Outros".
- **Cor:** o lado da barra e o sinal dizem o mesmo que a cor.
- **Toque:** a linha inteira é o alvo.
- **Movimento:** não tem entrada.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `positive`, `negative`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `zeroLine`.
- [Medidas](../fundamentos/_gerado/size.md): `touch`.

## Código

- Componente: [cnt_contribution.dart](../../../lib/core/widgets/cnt_contribution.dart)
- História: [lens_a_stories.dart](../../../lib/widgetbook/stories/lens_a_stories.dart)

```dart
CntContribution(
  parts: const [
    CntContributionPart('Ações BR', 900),
    CntContributionPart('FIIs', -120),
  ],
  heading: 'Classe',
  onOpen: open,
)
```

## Relacionados

- [CntDriftChart](cnt-drift-chart.md): a mesma forma, para o desvio da meta.

Conferido em 2027-01-02.
