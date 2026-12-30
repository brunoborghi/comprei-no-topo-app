# Achados, Onda 12 (Imposto de Renda)

As tarefas 12.1 a 12.7 estão feitas. Abaixo, o que faltou no sistema, as escolhas a conferir e o que ficou de fora.

## Para um PR de fundamentos

- **`CntNotice` não limita a prosa.** O texto do aviso vai até a largura da área e passa de 680 em telas grandes ou com texto ampliado. Aqui os avisos da página entraram em `CntReadingWidth`. O limite caberia no próprio componente.
- **`CntPreferenceSwitch` não tem erro.** O erro da residência fiscal e de "Incluir este informe" é um `CntNotice` pequeno logo abaixo da chave.
- **`CntDateField` e `CntSelectField` não aceitam `focusNode`.** O foco no campo inválido usa um `Focus` em volta, que acha o controle de dentro.
- **Opção de seleção sem ícone de estado (EX-50).** O "✓" continua escrito no rótulo dos informes.

## Escolhas a conferir

- **Larguras mínimas (D7).** Nenhuma medida nova. Modalidades: 320, o mínimo da coluna lateral. Cascatas: 720, onde `CntChartTheme` chega à maior altura. Texto e lista do resumo: 680 cada. Meses: 136, que a tela já usava, agora com até 12 colunas.
- **Uma só cascata no mês.** Em área larga ela divide a linha com avisos e modalidades, na mesma ordem de leitura.
- **Durante a atualização do mesmo ano**, o relatório anterior serve só para ler. Editar, simular, copiar e gerar arquivo esperam a resposta, para nada sair de uma base que está mudando.
- **Falha na atualização do mesmo ano** continua tirando o relatório anterior da tela. Os testes do bloc já exigiam isso na conferência, e a especificação só pede o relatório enquanto a consulta anda.
- **Falha da primeira consulta** não mostra o seletor: o app ainda não sabe quais anos existem.
- **Valores ocultos.** O detalhe de cada registro e os avisos do mês são texto livre da API e podem citar valores. Ficam ocultos, com a contagem de avisos à vista.
- **Hora (D9).** A máscara aceita segundos, que a regra já aceitava.
- **Mensagens de campo** foram escritas aqui. As regras de validação são as mesmas.

## Fora desta onda

- EX-49 (`CntFileDrop`), EX-51 (ajuda de importação em português), EX-58 ("Desfazer" ao remover direito ou crédito) e EX-59 (anunciar "Copiado"). Não estão nas tarefas 12.x.
- Linha de registro em 2560: o nome e o valor ficam em pontas opostas. As vendas de cada registro já estão em colunas.
- Os painéis não têm história própria: abrem pelos botões da história da página.
- Conferência em aparelho e com leitor de tela.
