# CntProgress

Barra de andamento até uma meta, ou do peso de um item na lista. A mesma barra serve para os dois.

![CntProgress no tema claro: barra com meta e detalhe, acima de 100%, nos seis tons, pesos relativos ao maior, em tabela e sem saber quanto falta](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-progress-claro.png#only-light)
![CntProgress no tema escuro: barra com meta e detalhe, acima de 100%, nos seis tons, pesos relativos ao maior, em tabela e sem saber quanto falta](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-progress-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntprogress%2Festados)

## Anatomia

1. **Nome**, acima, à esquerda. Só aparece com `detail`.
2. **Detalhe**, acima, à direita: o valor, a meta e o percentual.
3. **Trilho**, com contorno.
4. **Preenchimento**, na cor do tom ou da classe.
5. **Marca de meta**, opcional: um traço vertical.

## Variantes

| Variante | O que mede | Quando escolher |
|---|---|---|
| `CntProgress` | De 0 a 1 | Andamento até um objetivo ou limite |
| `CntProgress.weight` | O item sobre o maior da lista, em `max` | Comparar linhas de uma lista |

| Opção | O que faz |
|---|---|
| `tone` | Violeta por padrão. `warning` e `negative` para limite perto ou passado |
| `color` | A cor de uma classe, no lugar do tom |
| `target` | A marca de meta, de 0 a 1 |
| `mini` | Barra mais fina, para dentro de uma tabela |

## Estados

| Estado | O que muda |
|---|---|
| Primeira exibição | O preenchimento cresce do zero, devagar |
| Atualização | Anda até o valor novo, mais rápido |
| Acima de 100% | A barra para cheia. O número real vai em `detail` |
| Não se sabe quanto falta (`value` nulo) | Um trecho percorre o trilho |
| Valores ocultos | A barra continua, nas duas variantes: é percentual. Dinheiro em `detail` vai em [CntMaskedValue](cnt-masked-value.md) |

A exceção aos valores ocultos é a barra que revelaria uma quantidade. Nesse caso quem usa a retira, como faz [CntMagicNumber](cnt-magic-number.md).

## Quando usar e quando não usar

Use para:

- meta, limite de vendas ou envio de arquivo;
- peso de cada classe ou ativo numa lista.

Não use para:

- um todo dividido em partes: use [CntSplitBar](cnt-split-bar.md);
- progresso em destaque, numa grade: use [CntProgressRing](cnt-progress-ring.md);
- carga da página: use `CntTopProgress`;
- posição numa escala com faixas: use `CntMeter`.

## Conteúdo

- `text`, na variante de peso, é a frase lida: "12,4% da carteira". Ela não aparece na tela: escreva o número ao lado da barra.

## Acessibilidade

- **Leitor de tela:** o andamento é lido como barra de progresso, com o nome e o percentual, que para em 100%. O peso é lido como texto. Sem valor, só o nome.
- **Teclado e toque:** não é um controle.
- **Contraste:** o contorno do trilho mostra onde a barra termina, mesmo com uma cor clara.
- **Movimento reduzido:** o preenchimento aparece direto, e o trecho que anda fica parado no centro.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): a cor do tom, `elevated`, `borderControl`, e `textPrimary` na marca.
- [Medidas](../../fundamentos/_gerado/size.md): `progress`. [Raio](../../fundamentos/_gerado/radius.md): `pill`.
- [Movimento](../../fundamentos/_gerado/motion.md): `deliberate` na primeira vez, `base` depois, `skeleton` sem valor.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label` e `labelStrong`.

## Código

- Componente: [cnt_progress.dart](../../../../lib/core/widgets/cnt_progress.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntProgress(
  balance / goal,
  label: 'Meta de patrimônio',
  detail: CntMaskedValue('$shownBalance de $shownGoal'),
)
```

## Relacionados

- [CntProgressRing](cnt-progress-ring.md): o mesmo andamento, em anel.
- [CntSplitBar](cnt-split-bar.md): partes de um todo.

Conferido em 2027-01-02.
