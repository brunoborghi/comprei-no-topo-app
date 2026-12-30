# Achados, Onda 7 (Risco e metas), 29/12/2026

## Tarefas abertas

- **7.5, metade.** O nome "Desvio da meta" está em toda a área e em `AllocationGaps`. A frase da Correlação ainda não respeita `CntReadings`: ela é montada em `lib/core/widgets/cnt_correlation_matrix.dart` (`_board`), e `lib/core` é da onda de fundamentos. Pedido (RI-12): sem célula em foco, a frase só aparece com `CntReadings.of(context)`, sem altura reservada. Com foco, continua.
- **7.6, metade.** O medidor em destaque abre a aba Risco, e o patrimônio saiu da faixa de abas (D1). A soma das metas continua no fim do card (D4): falta o rodapé preso opcional em `CntPageScaffold` (RI-27). O mesmo rodapé serve às notas. Por enquanto a soma é uma região viva.

## Pedidos aos fundamentos

- `CntDriftChart`: o título padrão diz "Distância da meta por classe", e a tabela dele, "Diferença". V-02 pede "Desvio". A área já passa o título. A coluna só muda no componente.
- `CntDriftChart` ainda escreve "N/D" (V-09).
- `CntCorrelationMatrix`: a largura da grade inteira (nome, 136, e 66 por coluna) é privada. A tela repete a conta para decidir as três colunas. Uma função pública no componente evita a cópia.

## Fora dos arquivos da onda

- "Metas de alocação salvas." (D7) vem de `lib/features/portfolio/presentation/bloc/portfolio_commands.dart`. A recomendação é "Metas salvas". O aviso repetido dentro do card já saiu, e fica só o flutuante.
- RI-18, "Cancelar" e "Salvar notas" num rodapé: o cenário "Edição de notas no mobile" da especificação ainda põe as ações no cabeçalho. Depende de um `MODIFIED` e do rodapé preso. As ações ficaram no cabeçalho.

## Escolhas a conferir

- **Legenda das metas.** O inventário sugeria 5 + 7. Em 2560 a coluna de 5 teria cerca de 900 px, com o valor longe do nome, o que a especificação desta mudança proíbe. A barra e a legenda param em 392, o máximo da coluna lateral, e a tabela fica com a sobra. Onde a tabela não chega a 860 (1440, por exemplo), a legenda fica em cima, com o aporte ao lado, e sobra espaço à direita.
- **Correlação.** Em duas colunas, a grade basta caber com o número na célula. Em três, precisa caber inteira. Com nove classes e a barra lateral aberta: par com as amostras em 1440 e 1920, três blocos na linha em 2560. O limite entre lista e grade passou a contar uma coluna a menos, porque a grade é um triângulo.
- **Amostras.** Ao lado da correlação elas vêm abertas e em páginas. Sozinhas na linha continuam fechadas e, abertas, viram tabela a partir de 860.
- **Leituras ao lado do medidor.** Quando o card do medidor é estreito e alto, Volatilidade e Retorno se empilham.
- **Falha das notas.** O estado não separa falha de leitura e de gravação. O título serve às duas: "Não foi possível confirmar as notas da conta".

Além das tarefas, entraram as lacunas do inventário que ficam só nos arquivos da onda: RI-05, 06, 07, 09, 10, 11, 14, 15, 17, 19, 20, 21, 22, 24, 28, 29, 33 e 34.
