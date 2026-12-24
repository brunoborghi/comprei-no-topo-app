# Fase 3 · primeiro registro e busca transversal

## Escopo da evidência

Flutter Web 1.0.0+1 em sessão autenticada, com carteira de teste já populada. A primeira inclusão da conta vazia foi reproduzida em widgets com estado autenticado e PortfolioBloc simulado. Na sessão persistente foi validado o primeiro registro de **cada posição nova**. Não houve reset, exclusão, reimportação ou envio de ordem a corretora. A carteira permaneceu com os quatro registros sintéticos identificáveis pela observação iniciada por TESTE-UX-F3-. Exemplos de terceiros e dados das posições anteriores não foram arquivados.

## 3.2 · primeira inclusão

Antes, o formulário fechava sem apresentar o resultado. Agora há três verificações antes de abrir o detalhe.

1. Na submissão, conferir se a compra ou aporte está abrindo uma posição, comparando o ticker normalizado, a classe e a quantidade anterior.
2. Enquanto a gravação aguarda resposta, desabilitar o envio. Considerar apenas a tentativa correspondente à conta de origem. Um cancelamento, uma rejeição ou uma resposta incerta não cria um detalhe fictício.
3. Na confirmação, procurar a posição positiva no estado atualizado. Com falha de leitura, não inferir saldo. Abrir o Raio-X no painel lateral a partir de 768 dp ou em página móvel abaixo desse limite. Fechar retorna à origem, inclusive quando a compra foi iniciada no catálogo.

### Matriz autenticada

| Navegador e tema | Inclusão | Resultado observado |
| --- | --- | --- |
| 1200 × 900 · Papel quente | Primeira posição A, uma unidade | Estado Registrando, painel automático, retorno ao catálogo com um resultado e nova leitura da carteira. |
| 390 × 844 · Papel quente | Primeira posição B, uma unidade | Formulário rolável, total recalculado e detalhe móvel com uma compra identificada. Retorno preservou o filtro local. |
| 1200 × 900 · Grafite sóbrio | Primeira posição C, uma unidade | Leitura desatualizada bloqueou o envio. Atualizar extrato para conferência preservou os campos e permitiu uma submissão. Painel aberto com um registro. |
| 390 × 844 · Grafite sóbrio | Primeira posição D, uma unidade | Formulário contextual, confirmação e retorno ao detalhe móvel. O filtro local conservou a contagem anterior. |

A alteração manual da quantidade mantinha um atalho antigo destacado. A correção atualiza o destaque com o número digitado e recalcula o total. O teste compara a cor do atalho de dez unidades antes da edição, após digitar uma e após restaurar dez.

## 3.4 · ida e volta entre carteira e mercado

1. Abrir Meus Ativos em Lista, digitar 11 e rolar até uma linha intermediária. Manter nove resultados locais. Buscar globalmente um ticker que está na carteira e fora dessa seleção.
2. Em Minha carteira, abrir Minha posição e conferir Proventos & Extrato. Fechar o painel ou voltar da página. A lista mantém consulta, modo e linha de referência.
3. Repetir a consulta, escolher Buscar no mercado e conferir o código preenchido no Buscador. O catálogo filtra suas próprias respostas. Nenhum resultado local é transformado em cotação ou posição de mercado. Voltar à origem preserva a lista anterior.
4. Repetir com código ausente. O comando de mercado permanece disponível. A confirmação de que existe um ativo é feita pelo próprio catálogo.
5. No celular grafite, abrir e cancelar o formulário pelo resultado de mercado. O catálogo manteve a consulta e o histórico continuou com apenas uma movimentação para a posição de controle.

As duas rotas foram exercitadas em 390 × 844 e 1200 × 900, nos dois temas. Também foi usada altura de 700 px em 1200 para verificar rolagem de lista curta no desktop. A linha de referência e o filtro permaneceram após as duas rotas. O teste é de retorno na pilha de navegação. Não implica restaurar filtros depois de encerrar o aplicativo. A conferência por competência e base está em [Proventos e Extrato](proventos-extrato.md). Bruto, líquido e reconciliação permanecem na [etapa 2](etapa-2-api-proventos.md).

## Regressão reproduzível

Executar `flutter test --no-pub test/features/portfolio_assets_dividends_depth_test.dart --plain-name "Primeiro registro"`. Em cada combinação o teste inicia sem posições, preenche preço e quantidade, simula espera e confirmação, valida o detalhe, pesquisa com espaços e minúsculas, verifica os dois destinos e confirma que o catálogo recebe uma única consulta normalizada. A revisão e o cancelamento de arquivos sintéticos são cobertos na [matriz de lançamentos](lancamentos-arquivos.md).

## Verificação final

Após uma nova abertura da aplicação, a quantidade de posições aumentou em quatro. A busca localizou os quatro códigos como posições e cada detalhe exibiu uma movimentação com o respectivo identificador de teste. A abertura de um formulário adicional, seguida de edição da quantidade e cancelamento, preservou a contagem. Na versão final, a edição de dez para uma unidade removeu o destaque de dez no celular. O comando Voltar à origem retornou à lista. Tema, máscara e dimensões foram restaurados.

A suíte completa com PHASE2_LIMITS=true aprovou 1.373 testes, incluindo a matriz de Widgetbook e as quatro novas combinações. Flutter analyze sem ocorrências e compilação web concluída. Limite da evidência — o primeiro registro absoluto de uma conta recém-criada não foi gravado no servidor, pois a conta autorizada já continha posições. A criação de posição e sua persistência foram comprovadas na conta existente e o estado inicial vazio foi exercitado em teste isolado.
