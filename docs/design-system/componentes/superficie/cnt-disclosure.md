# CntDisclosure

Uma linha que abre e fecha o conteúdo abaixo dela. Serve ao que nem todo mundo precisa ler.

![CntDisclosure no tema claro: uma linha fechada e uma aberta, um grupo com uma aberta por vez e uma linha com ação própria](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-disclosure-claro.png#only-light)
![CntDisclosure no tema escuro: uma linha fechada e uma aberta, um grupo com uma aberta por vez e uma linha com ação própria](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-disclosure-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntdisclosure%2Festados)

## Anatomia

1. **Seta** (`CntDisclosureArrow`): gira um quarto de volta ao abrir.
2. **Peça à esquerda** (`leading`), opcional, com o toque dela.
3. **Título**, **subtítulo** e **contagem**.
4. **Resumo** (`summary`), opcional, à direita. Continua à vista com a linha fechada, e desce quando não cabe.
5. **Ação** (`action`), opcional, fora do botão que abre.
6. **Conteúdo** (`CntDisclosureBody`).

`CntDisclosureGroup` junta várias, com um divisor entre elas.

## Variantes

| Variante | O que muda | Quando escolher |
|---|---|---|
| Padrão | Título no peso de texto | Detalhe dentro de uma seção |
| `heading` | Título de seção, lido como cabeçalho | A linha é o título do assunto |
| `CntDisclosureGroup` | Divisores entre as linhas | Uma lista de perguntas ou de passos |
| Grupo com `single` | Abrir uma fecha as outras | As respostas são longas |

## Estados

| Estado | O que muda |
|---|---|
| Fechada | O conteúdo não é montado |
| Abrindo | A altura e a opacidade crescem juntas |
| Fechando | O conteúdo já não recebe toque, foco nem leitura |

A linha guarda o próprio estado a partir de `initiallyExpanded`. Com `expanded` e `onChanged`, quem manda é a tela. `rememberAs` guarda a escolha enquanto a página existir.

## Quando usar e quando não usar

Use para:

- explicação, método de cálculo ou lista longa que poucos abrem;
- filtros e linhas de tabela que se expandem, só com `CntDisclosureBody`.

Não use para:

- informação necessária para decidir: deixe à vista;
- um card inteiro que recolhe: use [CntSectionCard](cnt-section-card.md) com `collapsible`;
- alternar entre conteúdos do mesmo nível: use abas.

## Conteúdo

- O título diz o que há dentro: "Como o cálculo é feito", e não "Ver mais".
- O resumo traz o dado que dispensa abrir.

## Acessibilidade

- **Teclado:** Tab chega à linha, e Enter e Espaço abrem e fecham. A peça à esquerda e a ação têm foco próprio.
- **Leitor de tela:** a linha é um botão, e diz se está aberta ou fechada.
- **Alvo de toque:** o cabeçalho tem ao menos 44 px de altura.
- **Movimento reduzido:** troca direta, sem animação.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong`, `sectionTitle`, `caption` e `label`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`. [Raio](../../fundamentos/_gerado/radius.md): `control`.
- [Espaço](../../fundamentos/_gerado/space.md): `x0_5`, `x1`, `x2` e `x3`. [Movimento](../../fundamentos/_gerado/motion.md): `base` e `standard`.

## Código

- Componente: [cnt_disclosure.dart](../../../../lib/core/widgets/cnt_disclosure.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntDisclosure(
  title: 'Como o cálculo é feito',
  child: Text(explanation),
)
```

## Relacionados

- [CntSectionCard](cnt-section-card.md): o card que recolhe.
- [CntDivider](cnt-divider.md): a linha entre os itens do grupo.

Conferido em 2027-01-02.
