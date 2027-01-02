# Tabela que vira lista

Para quem mostra vários registros iguais. Ao fim, você sabe quando usar tabela, quando ela vira lista e o que não pode sumir na troca.

![Meus ativos no computador: tabela com colunas](https://brunoborghi.github.io/comprei-no-topo-app/img/telas/meus-ativos-1440.png)

![Meus ativos no celular: cada ativo é uma linha de lista](https://brunoborghi.github.io/comprei-no-topo-app/img/telas/meus-ativos-390.png)

## Quando trocar

Quem decide é a **largura da área**, multiplicada pelo tamanho do texto. Não é a janela: com um painel aberto ao lado, a área encolhe, e a tabela vira lista na mesma janela. Com o texto ampliado, acontece o mesmo.

Cada tabela tem o próprio limite: a largura em que as colunas dela deixam de caber. Não copie o de outra tela. Some a largura mínima das suas colunas.

## O que se usa

| Forma | Componentes |
|---|---|
| Tabela | [CntTableHeader](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcnttableheader%2Festados), `CntSortHeading` e [CntDataRow](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntdatarow%2Festados) |
| Lista | [CntRecord](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntrecord%2Festados) |
| Conjunto longo | [CntPagedList](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntpagedlist%2Festados): páginas a partir de 768 px e, abaixo, lotes que crescem |
| Tabela densa, com teclado | [CntDataGrid](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntdatagrid%2Festados), a partir de 1200 px |

## O que se mantém na troca

- **Os mesmos registros, na mesma ordem.** Filtro, ordenação e seleção continuam.
- **O nome e o valor principal** à vista. O resto vira segunda linha ou vai para o detalhe.
- **O rótulo.** Sem cabeçalho de coluna, um número solto não diz o que é: a lista escreve o nome junto.
- **A ordenação.** Na tabela, pelo título da coluna. Na lista, por um menu.
- **O detalhe.** A linha que abre na tabela também abre na lista.

## Colunas

- Texto à esquerda, número à direita.
- Nome ao lado do valor que o explica. Nada de metade da linha vazia entre os dois.
- Célula sem dado traz o travessão. Coluna sem dado nenhum pode sair, como no Explorar.
- O título que ordena diz a direção ao leitor de tela.
- Linha de total só com itens que se somam: P/L não tem total.

Em [CntRecord](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntrecord%2Festados), o valor desce para baixo do nome quando a linha fica estreita. O nome não é cortado para caber o valor.

## Teclado

Na lista e na tabela comuns, cada linha que abre é uma parada do Tab. Na tabela densa, o corpo inteiro é uma parada só: as setas andam pelas linhas, e Enter abre. Assim quem usa teclado não passa por cem linhas para chegar ao que vem depois.

Conferido em 2027-01-02.
