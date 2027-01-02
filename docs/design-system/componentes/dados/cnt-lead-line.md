# CntLeadLine

A frase que abre a página, calculada pelos dados dela. Aparece sempre, mesmo com a leitura dos gráficos desligada.

![CntLeadLine no tema claro: frases de uma e de duas linhas, uma com rótulo acima e uma na largura do celular](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-lead-line-claro.png#only-light)
![CntLeadLine no tema escuro: frases de uma e de duas linhas, uma com rótulo acima e uma na largura do celular](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-lead-line-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntleadline%2Festados)

## Anatomia

1. **Rótulo**, opcional, acima: "Gerado por IA".
2. **Frase**, na fonte de destaque.

A quebra de linha não separa o número da unidade nem do que ele conta ("8 compras", "9 de 12 meses"), e evita deixar uma palavra sozinha na última linha.

## Variantes

| Uso | O que faz | Quando escolher |
|---|---|---|
| `CntLeadLine.optional` | Devolve nulo quando não há frase | Numa lista de seções, para não sobrar o intervalo de um item vazio |
| `CntLeadLine(readout)` | Sem frase, não ocupa espaço | Fora de uma lista com intervalo |
| `CntLeadLine.waiting()` | Uma barra na altura de uma linha | Enquanto a tela carrega |

## Estados

| Estado | O que aparece |
|---|---|
| Com frase | O texto, na largura da área |
| Carregando | A barra, para o conteúdo não descer quando a frase chega |
| Sem o que dizer | Nada |
| Valores ocultos | O componente mostra o texto que recebe. Quem calcula a frase deixa o dinheiro de fora |

## Quando usar e quando não usar

Use para:

- o primeiro item de `lead` em `CntPageScaffold`. Uma por página.

Não use para:

- a leitura de um gráfico: use [CntReadoutText](cnt-readout-text.md);
- título de seção ou texto fixo: a frase é calculada pelos dados.

## Conteúdo

- As frases estão em [cnt_leads.dart](../../../../lib/core/utils/cnt_leads.dart). Uma nova entra lá, com teste.
- Texto escrito pela IA leva o rótulo "Gerado por IA".

## Acessibilidade

- **Leitor de tela:** um cabeçalho só, com o rótulo e a frase. "p.p." é lido por extenso. Na espera, lê "Carregando a leitura".
- **Escala do texto:** a frase para em 130%. O rótulo acompanha o aparelho.
- **Teclado:** não recebe foco.
- **Movimento:** não há.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `lead` e `label`.
- [Espaço](../../fundamentos/_gerado/space.md): `x2` entre o rótulo e a frase.

## Código

- Componente: [cnt_lead_line.dart](../../../../lib/core/widgets/cnt_lead_line.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntPageScaffold(
  lead: [
    ?CntLeadLine.optional(readout),
    summary,
  ],
)
```

## Relacionados

- [CntReadoutText](cnt-readout-text.md): a frase de um gráfico, que a pessoa pode desligar.
- `CntPathList`: os caminhos para outras telas.

Conferido em 2027-01-02.
