# Fase 3 · Primeiro acesso e Meus Ativos

## O que foi validado

A conta autenticada já tinha posições. O guia de ajuda em Meus Ativos usa o mesmo componente e as mesmas ações do primeiro acesso, com título de ajuda e botão de fechar. A condição de entrada automática foi verificada com estados sintéticos autenticados. Nenhuma posição foi removida para produzir a tela vazia.

| Cenário | 390 × 844 claro | 390 × 844 escuro | 1440 × 900 claro | 1440 × 900 escuro |
| --- | --- | --- | --- | --- |
| Meus Ativos com custódia | Sim | Sim | Sim | Sim |
| Guia da carteira no ícone de informação | Sim | Sim | Sim | Sim |
| Importação pronta para selecionar arquivo | Sim | Sim | Sim | Sim |

No mobile claro, o lançamento pelo guia abriu o formulário geral. Na lista, a busca limitou o resultado a uma posição. O retorno do Raio-X manteve texto e modo. O botão de adição da linha abriu o formulário com o ticker e a classe corretos. As duas aberturas foram canceladas.

No desktop escuro, combinar o ticker de um fundo com a classe de ações produziu zero resultados. Mostrar todas as posições recuperou a carteira e manteve a lista. Explorar abriu o buscador de mercado. A ocultação de valores foi inspecionada no desktop claro e no mobile escuro. Tema, privacidade e dimensões do navegador foram restaurados.

## Critérios de decisão

| Situação | Comportamento esperado |
| --- | --- |
| Resposta pendente, sem dados | Reservar a geometria do conteúdo. Pulso limitado a 4,8 segundos e desenho estável até a resposta. |
| Falha sem dados | Mostrar recuperação com nova tentativa. Não induzir o cadastro de uma segunda posição. |
| Carteira nova confirmada | Lançar uma operação, importar com revisão ou conhecer o mercado. Sem filtros vazios. |
| Carteira encerrada com histórico | Consultar o extrato. Nenhum convite de primeiro acesso. |
| Pesquisa sem correspondência | Oferecer limpeza da busca ou de todos os critérios. Preservar o modo de agrupamento. |
| Posições visíveis | Exibir contagem sobre o total e soma dos saldos filtrados. O peso continua relativo à carteira inteira. |
| Apenas parte de uma classe | Recalcular a classe com a seleção. O agregado recebido para a classe completa só participa quando todas as posições da classe estão presentes. |
| Atualização em segundo plano | Preservar as posições e sinalizar o andamento ou a falha. |

O antigo filtro de margem não calculava preço justo. O rótulo agora descreve o limite existente de resultado sobre custo até +12%. Ativos sem custo positivo ficam fora desse critério. No modo privado, ocultar valores, percentuais pessoais, cor de desempenho e barras de peso. Os nomes e tickers continuam identificáveis.

## Carregamento e regressões

A Visão Geral usa quatro indicadores em uma, duas ou quatro colunas, seguidos de evolução patrimonial e saúde. Em telas largas os dois últimos blocos ficam lado a lado. O Widgetbook permite pausar e alternar entre a espera e um exemplo fictício em 07 Feedback → Skeletons → Visão Geral. O componente antigo de blocos estáticos de lista foi removido. As seções auxiliares usam a variante compacta quando ainda não possuem uma composição própria.

- empty_wallet_actions_test.dart verifica atraso, falha, histórico e conta nova nas duas páginas.
- portfolio_assets_dividends_depth_test.dart verifica recuperação, atualização, pesquisa e retorno do detalhe.
- skeleton_preview_test.dart verifica a animação, a pausa, a opção de movimento reduzido e a altura do exemplo em 320, 390 e 1200 px nos dois temas.

## Limites

Validação web responsiva em navegador. Não houve envio de arquivo, criação de transação ou validação de persistência em uma conta real recém-criada. A revisão posterior está em [arquivos](lancamentos-arquivos.md) e [primeiro registro e busca](primeiro-registro-e-busca.md). A homologação com usuários continua aberta.

## Verificação final

Inspeção adicional do guia em 360 × 800 nos dois temas. Suíte Flutter com limites de largura aprovada em 1.259 testes e análise sem ocorrências. A [galeria local](http://127.0.0.1:51937/revisao/index.html#34) reúne 40 exemplos e 160 capturas. O registro ausente de ImportPresetRegistry foi adicionado ao módulo e à configuração. O gerador não preservou os registros de dividendos administrativos, que foram repostos no arquivo gerado. Conferir esses registros ao regenerar a configuração.
