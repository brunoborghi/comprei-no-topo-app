# Achados da onda 5: Registro e Produtos

## Pedem um PR de fundamentos

- **AT-34, superfície do diálogo.** O registro continua em `Dialog`. `CntDialog` tem largura fixa por tamanho e rola o conteúdo inteiro. O registro precisa de cabeçalho e ações presos e de largura que muda com o resumo ao lado. A altura de 780 ganhou nome (`_dialogMaxHeight`), sem mudar o número.
- **AT-35, "Usar preço atual" dentro do campo.** `CntNumberField` só aceita texto em `suffix`, sem lugar para uma ação. O botão continua abaixo do campo.
- **Foco na data.** `CntDateField` não recebe `focusNode`. O registro o envolve num `Focus` e acha o campo de dentro. Com o parâmetro, o contorno sai.

## Fora da área, para decidir

- **Salvar produto pode ficar preso em "Salvando…".** `_onCustomProductSaved`, em `portfolio_commands.dart`, não limpa `errorMessage` ao começar. Se a segunda tentativa falha com a mesma mensagem, o estado é igual ao anterior, o bloc não emite nada e o painel não sabe que terminou. Já era assim. "Tentar de novo" na lista limpa a mensagem e evita o caso. Visto na leitura do código, sem teste.
- **Salvar produto com a lista sem ler.** O registro bloqueia enquanto a leitura falhou, e Produtos sem código não. Nesse caso a conferência de código repetido usa uma lista vazia. Não foi conferido se o servidor recusa a repetição. Bloquear seria regra nova, então não mudou.
- **Taxas fixas no texto.** "CDI (13,15%) e IPCA (4,50%)", em Produtos sem código, podem estar vencidas. É conteúdo, e ficou como estava.

## Escolhas desta onda

- **O teste não usa `testCume`.** Registro e Produtos são camadas, e `testCume` mede a margem direita da página. `cume_registro_test.dart` percorre os mesmos 32 casos de `cumeCases` com a camada aberta como no app: folha de lado a lado, diálogo no centro e painel até 960.
- **Validação ao sair do campo.** O campo deixado vazio só é cobrado ao enviar. Quem abre o registro e troca de tipo não recebe um erro.
- **Pares.** Continuam lado a lado quantidade e preço, e curva e taxa. Data e taxas, tipo e classe, código e categoria passaram a uma coluna.
- **"Concluído" envia.** No último campo, Enter registra a compra ou abre a revisão da venda, como pede `padroes.md` 3.
- **Ação de Produtos sem código** fica no fim do formulário, e não presa ao rodapé: o painel também tem a lista.
- **Nomes.** "Curva anualizada" virou "Curva de juros" e "Taxa anual" virou "Taxa", iguais nos dois formulários. As categorias mudam só no que se lê, e o valor gravado é o mesmo.
- **Sem conexão e valores ocultos.** As camadas não ganham aviso próprio de conexão, que é da página. Não há saldo nem quantidade da carteira nelas para mascarar.
