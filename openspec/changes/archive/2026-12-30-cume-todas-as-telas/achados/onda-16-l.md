# Achados da onda 16, frente L (ajustes finais)

30/12/2026. Aplica as respostas R-28 a R-33.

## R-28: "Renda passiva" e "Risco" lado a lado só inteiros

Menor card, com texto em 1,0, que mostra os nomes completos numa linha só e a ação na linha do título:

| Visão | "Renda passiva" | "Risco" | Mínimo usado |
| :--- | :--- | :--- | :--- |
| Fundamentos | 840 (três indicadores) | 840 | 840 |
| Técnica | 1.066 (quatro indicadores) | 840 | 1.072 |

O par se forma a partir destas janelas:

| Visão | Barra lateral aberta | Barra recolhida |
| :--- | :--- | :--- |
| Fundamentos | 2.028 | 1.852 |
| Técnica | 2.492 | 2.316 |

Em 1920, os dois empilham com a barra aberta. Com ela recolhida, ficam lado a lado em Fundamentos e empilham em Técnica.

- Os números são `threeWide` e `fourWide`, em `OverviewBlock`. O teste mede os cards de novo e falha se o mínimo deixar de ser a medida.
- Os pares de gráficos não mudaram.
- As janelas com a barra aberta foram conferidas em teste. As da barra recolhida são conta, com os 76 px dela.

**Escolhas sem decisão escrita**

- **Um mínimo por visão.** Na Técnica, "Renda passiva" tem um indicador a mais. Um número só, 1.072, empilharia Fundamentos em janelas onde os dois cabem inteiros.
- **A ação dos dois cards segue `minInlineWidth`**, com os mesmos 840. A regra padrão do card desce a ação com texto acima de cerca de 128%, em qualquer largura. Com 130% em 2560 o par se formaria com a ação embaixo do título. O efeito colateral: com texto maior, a ação também fica na linha do título quando o card empilhado tem largura para isso.

## R-29: Proventos

A tela voltou ao arranjo anterior à frente I, em toda largura: código, teste e requisito. A sobra de cerca de 270 px em "Proventos por classe" está aberta em `pendencias.md`. O resto da frente I ficou.

## R-30: falhas

Extrato e Risco e metas usam o título de página, testados nas seis larguras. Proventos segue com o título de seção, também testado.

## R-31: redundâncias

- Saiu a legenda "A receber" do indicador "Proventos a receber". O leitor de tela continua a dizer o nome e o valor.
- Saiu `CntStatus.announced`. Nenhuma tela usava. A história lista os estados sozinha, e a tabela de `componentes.md` já trazia "A receber" uma vez só.
- A imagem de referência da história `CntBadge` muda. Não foi gravada.

## R-32 e R-33

Só registro, em `pendencias.md`. Os dois desperdícios de pintura ficam para `cume-movimento`, tarefas 3.7 e 3.8. As escolhas da edição das notas estão marcadas como aceitas.

## Não conferido

Navegador, aparelho real e quadros por segundo. A legenda removida só aparece quando a API devolve apenas proventos anunciados. O catálogo não tem esse caso: ele foi visto em teste, não em captura.

## O que sobra

Em 1920, com os dois empilhados, os indicadores param no limite de 392 e restam cerca de 400 px à direita em cada card. É o preço da R-28.
