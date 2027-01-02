# Roteiro de acessibilidade por tela

Tarefa 9.5, a partir de [padroes.md](padroes.md) 6. Os testes automáticos dizem o que o código entrega à árvore de leitura e ao teclado. Eles não dizem o que o TalkBack, o VoiceOver ou o NVDA falam. As colunas de resultado só se preenchem com a execução, e nenhuma foi executada.

**Situação em 28/12/2026:** nenhum leitor de tela real foi usado. No Chrome sem janela, com o app compilado, foram vistos: teclado na Tabela, valores ocultos nas principais telas e 390 px de largura. Alto contraste, 200% e 320 px só têm teste.

## Como executar

1. Rodar a simulação de `tool/ux_sim/README.md`, com a carteira fictícia, ou o app no aparelho com uma conta de teste.
2. Fazer cada tela duas vezes: tema escuro e tema claro.
3. Em cada tela, repetir as oito passadas abaixo e depois a parte própria dela.
4. Anotar sistema, leitor, versão e resultado. Uma falha vira uma linha na tabela do fim.

| # | Passada | O que conferir | Coberto por teste | Precisa de pessoa |
|---|---|---|---|---|
| 1 | Só teclado | Tab segue a ordem da leitura, o anel de foco está sempre à vista, Esc fecha a camada e devolve o foco | Sim, por componente | Ordem na tela inteira |
| 2 | TalkBack (Android) | Nome, valor e estado de cada controle, uma vez cada | Não | Sim |
| 3 | VoiceOver (iOS) | O mesmo | Não | Sim |
| 4 | Alto contraste | Texto, borda e foco mais fortes, sem perder informação | Contraste dos pares e renderização das histórias | Leitura da tela inteira |
| 5 | Texto a 200% | Nada cortado nem sobreposto, com rolagem só na vertical | Renderização das histórias e de parte das telas | As telas sem teste próprio |
| 6 | Movimento reduzido | Nada desliza nem cresce, e nenhuma função some | Sim, por componente | Velas do Mercado |
| 7 | Valores ocultos | Nenhum valor em dinheiro nem quantidade é visto ou lido. Percentuais continuam | Sim | Ouvir com leitor |
| 8 | 320 px de largura | Uma coluna, sem rolagem horizontal da página | Componentes, moldura e parte das telas | As telas sem teste próprio |

Testes que cobrem as passadas em qualquer tela:

| Regra | Teste |
|---|---|
| Contraste de texto e de marca nos quatro temas | `test/tool/palette_check_test.dart` |
| Histórias em alto contraste, densidade compacta, valores ocultos e 200% | `test/widgetbook/story_boards_test.dart` |
| Foco preso e devolvido, Esc, pergunta ao fechar com alteração | `test/core/widgets/cnt_layers_test.dart` |
| Busca global e atalho da barra de comandos | `test/core/widgets/shell_command_keyboard_test.dart` |
| Nomes, foco e alvos da moldura, com 200% | `test/core/widgets/navigation_phase4_test.dart`, `shell_semantics_test.dart` |
| Maior escala entre a do sistema e a do app | `test/core/widgets/a11y_text_scale_floor_test.dart` |
| Gráfico por teclado e por toque, sem prender a rolagem | `test/core/widgets/cnt_chart_interaction_test.dart` |
| Dinheiro e quantidade cobertos, percentual à vista | `test/features/privacy/personal_figures_mask_test.dart` |
| Ajuda de termo com teclado, e um só botão para o leitor | `test/core/widgets/term_help_a11y_test.dart` |

## Falha conhecida

**Velas com o leitor de tela ligado, na Web.** Com a árvore de leitura do Flutter ativa, a camada dela fica por cima do quadro das velas, e o ponteiro não chega ao gráfico: o cursor e as etiquetas dos alfinetes não respondem ao mouse. Visto no Chrome, no Raio-X. Falta decidir a correção ([pendências](pendencias.md)). As compras continuam na aba Movimentações.

## Por tela

Resultado: `ok`, `falha` ou vazio quando não executado.

### Visão geral

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Percorrer o topo | Patrimônio lido uma vez, por extenso, e depois os indicadores | Componente (`cnt_numbers_test`) | Sim | |
| Trocar a visão | Anuncia a opção escolhida. A rolagem e o foco não se perdem | Rolagem e estado (`overview_lens_test`) | Sim | |
| Entrar no gráfico do topo | Resumo em uma frase. Setas percorrem os meses. "Ver como tabela" abre a tabela | Componente | Sim | |
| Chegar com novo topo | O aviso é lido uma vez e não rouba o foco | Execução única | Sim | |
| Fechar a nota sobre as cores | O foco segue para o próximo item | Não | Sim | |
| Ocultar valores | A frase do topo perde o valor em reais e mantém o percentual | Sim (`overview_lens_test`) | Sim | |

### Pendências

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Percorrer as pendências | Título, frase e ação de cada uma, com a contagem no começo | Conteúdo (`portfolio_issues_test`) | Sim | |
| Abrir "Como conferir" | Anuncia aberto ou fechado, e os passos em ordem | Componente (`cnt_disclosure_test`) | Sim | |

### Meus ativos e Tabela

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Ordenar por uma coluna | Diz "Crescente" ou "Decrescente" | Estado do título | Sim: a mudança é ouvida? | |
| Abrir o detalhe de uma linha | Anuncia aberto. O botão de registrar tem nome próprio | Componente (`cnt_table_test`) | Sim | |
| Tabela: uma parada de Tab para o corpo e setas para as linhas | Cada linha é lida como uma frase | Teclas (`assets_bench_test`) | Sim: uma letra solta pode ser tomada pelo leitor | |
| Tabela: Enter, Esc | Abre e fecha o Raio-X, e o foco volta à linha | Sim | Sim | |
| Tabela: ? | O balão com os atalhos é lido e fecha com Esc | Sim | Sim | |

### Raio-X

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Abrir pela lista | O painel anuncia o título, e o foco entra nele | Componente (`cnt_layers_test`) | Sim | |
| Trocar a visão e a aba | Anuncia a escolhida. Cabeçalho e rolagem não mudam | Rolagem (`security_raiox_lens_test`) | Sim | |
| Velas com as compras | Há outro caminho para as compras: aba Movimentações e "Compras" | Não | Sim. Ver a falha conhecida | |
| Resultados em 10 anos | Uma frase por quadro. Setas andam no ano dos seis | Componente (`cnt_lens_b_test`) | Sim | |
| Magic Number com valores ocultos | Não diz a quantidade nem a proporção | Sim | Sim | |

### Registro

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Buscar um ativo | A quantidade de sugestões é anunciada. Setas e Enter escolhem | Componente (`cnt_combobox_test`) | Sim | |
| Enviar com erro | O foco vai ao primeiro campo inválido, e o erro é lido | Só a vibração do campo recusado (`cnt_haptics_test`) | Sim | |
| Salvar | O aviso é lido, e "Desfazer" é alcançável. Com leitor ligado, o aviso com ação não expira | Leitura do aviso (`cnt_feedback_test`). O prazo, não | Sim | |
| Teclado do celular aberto | O campo em edição e o botão principal ficam à vista | Não | Aparelho | |

### Proventos e Extrato

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Barras por mês | Mês, recebido e a receber numa frase. Enter abre o Extrato do mês | Componente | Sim | |
| Mapa anual | Setas andam na grade. Cada célula diz ativo, mês e valor | Componente (`cnt_cell_charts_test`) | Sim | |
| Faixa de meses de pagamento | Uma frase com os meses, e não doze letras | Componente (`cnt_new_charts_a_test`) | Sim | |
| Extrato: filtrar | A nova contagem é anunciada | Não | Sim | |

### Risco e metas

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Correlação | Setas andam nos pares. Diz os dois nomes e o coeficiente | Componente (`cnt_cell_charts_test`) | Sim | |
| Ajustar uma meta | O deslizante diz o valor a cada passo, e o campo aceita o número | Componente (`cnt_choice_test`) | Sim | |
| Soma das metas | A falta para 100% é anunciada | Não | Sim | |

### Mercado e Panorama

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Preço que se atualiza | Não é lido a cada 15 s | Não | Sim | |
| Faixa de controles | Período, tipo, indicadores e ferramentas com nome e estado | Parcial | Sim | |
| Velas por teclado | A faixa acima do gráfico traz a última vela em texto. O quadro das velas tem um resumo: ativo, período, último preço, variação e extremos. Não há leitura vela a vela. Ctrl com a roda amplia, e Esc sai da tela cheia | Resumo (`cume_mercado_test`) | Sim | |
| Notícia | O link diz que abre fora do app | Não | Sim | |

### Explorar e Independência financeira

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Comparar ativos | Cabeçalhos da tabela lidos com o valor. O destaque é dito em texto | Alinhamento (`asset_comparison_test`) | Sim | |
| Mover o aporte | O novo ano é anunciado ao soltar | Texto (`ux_market_planning_wave_test`) | Sim | |

### Imposto de Renda

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Percorrer os três passos | Número, título e estado de cada um | Não | Sim | |
| Escolher um mês | Mês, vendas e situação numa frase, com a seleção | Não | Sim | |
| Copiar um texto | "Copiado" é anunciado, porque a confirmação está no botão | Não | Sim | |

### Conta e Arquivos

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Mudar tema, texto, densidade, visão, leitura dos gráficos e tom | Cada controle diz o nome e a escolha | Opções presentes (`account_a11y_menu_test`) | Sim | |
| Importar um arquivo | O andamento e o resultado são anunciados | Parcial (`transfer_loading_test`) | Sim | |

### Entrada

| Passo | Esperado | Automático | Leitor real | Resultado |
|---|---|---|---|---|
| Abrir o app sem sessão | A ilustração não é lida. O primeiro controle é o de entrar | Parcial (`auth_login_gate_and_avatar_test`) | Sim | |
| Conta sem acesso | O motivo e "Entrar com outra conta" são lidos | Parcial | Sim | |

## Falhas encontradas

| Data | Tela | Sistema e leitor | O que aconteceu | Destino |
|---|---|---|---|---|
| 28/12/2026 | Raio-X, velas | Chrome 159, árvore de leitura ligada, sem leitor real | O ponteiro não chega às velas | A decidir |
