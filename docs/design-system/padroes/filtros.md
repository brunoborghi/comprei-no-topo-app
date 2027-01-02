# Filtros

Para quem põe busca ou filtro numa lista. Ao fim, você sabe o que aplica na hora, o que espera confirmação e como mostrar o que está filtrado.

![Extrato no computador: busca e filtros acima da lista](https://brunoborghi.github.io/comprei-no-topo-app/img/telas/extrato-1440.png)

## Como funciona

[CntFilterBar](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fentrada%2Fcntfilterbar%2Festados) reúne as peças:

1. **Busca.** Aplica sozinha enquanto a pessoa digita.
2. **Botão "Filtros"**, com a contagem dos que estão aplicados.
3. **Painel de filtros.** As escolhas são um rascunho até "Aplicar filtros". "Cancelar" volta ao que estava, e "Redefinir" limpa o rascunho.
4. **Etiquetas dos filtros aplicados**, cada uma com um botão de remover, e "Limpar filtros" no fim.

A etiqueta existe porque o painel esconde o que foi escolhido. Sem ela, uma lista curta parece uma lista incompleta.

Escolha única e frequente, como a ordem ou a classe, não precisa do painel: use `CntFilterMenu`. É o caso do Extrato, na imagem. Quando o valor sozinho não diz o que é, o nome vem antes: "Ordenar: Saldo".

## Regras

- **Filtro aplicado está sempre à vista.**
- **A contagem é a do filtro.** "12 movimentações neste filtro", e não o total.
- **Nenhum resultado não é carteira vazia.** Use o [vazio `filtered`](estados.md#vazio), com "Limpar filtros".
- **Filtrar não joga a pessoa para o topo.** `CntSearchRegion` mantém a posição.
- **Trocar de aba guarda a busca.**
- **Filtro que vem de outra tela também vira etiqueta.** Quem toca um mês em Proventos chega ao Extrato com o mês marcado e removível.
- **Total só quando soma coisas iguais.** Um filtro que mistura compras e proventos não tem total.

## Largura

A busca divide a linha com os filtros e para de crescer em cerca de 460 px. Em área estreita, a busca fica em cima, e os filtros, embaixo.

Conferido em 2027-01-02.
