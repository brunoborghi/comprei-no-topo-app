# Acessibilidade

Para quem desenha, programa ou confere uma tela. Ao fim, você conhece o piso que toda tela cumpre e sabe percorrer uma tela para conferi-lo.

## Situação

Os testes automáticos conferem contraste, foco, teclado, rótulos e texto ampliado. **Nenhum leitor de tela real foi usado até hoje.** TalkBack, VoiceOver e NVDA podem falar algo diferente do que o teste espera. A execução está na mudança [acessibilidade-em-aparelho](../../openspec/changes/acessibilidade-em-aparelho/tasks.md), com todas as tarefas abertas.

## O piso

| Item | Requisito |
|---|---|
| Contraste de texto | 4,5 para 1, em todos os temas |
| Contraste de controle, ícone com função e foco | 3 para 1 |
| Cor | Nunca sozinha. Variação tem sinal, estado tem texto, série tem traço |
| Daltonismo | Cores de dado distintas também em simulação de protanopia e deuteranopia |
| Alvo de toque | 44 por 44 px, mesmo que o desenho seja menor (`CntTapTarget`) |
| Texto | Até 200%. Nada cortado nem sobreposto: linhas empilham, tabelas viram lista. O valor principal para em 130% |
| Largura | Até 320 px, sem rolagem horizontal da página |
| Teclado | Tudo o que o mouse faz, na ordem da leitura |
| Foco | Sempre visível. Camada aberta prende o foco e o devolve ao fechar |
| Arrastar | Tem alternativa com um toque e pelo teclado |
| Movimento reduzido | Vale o pedido do sistema ou o do app. O movimento vira troca direta, e nenhuma função some |
| Leitor de tela | Cada controle com nome, valor e estado, uma vez. Decoração fora da leitura |
| Gráfico | Um resumo em frase, setas entre os pontos e uma tabela |
| Aviso, erro e espera | Anunciados sem roubar o foco |
| Valores ocultos | Não são vistos nem lidos |

Os pares de cor e os contrastes calculados estão em [cor por papel](fundamentos/_gerado/color.md).

**No código:** as durações vêm de `CntMotion.of(context)`, que zera com movimento reduzido. Para sair de uma camada para outra tela, use `leaveTo`: ele fecha o que está por cima antes de navegar. A vibração sai de `CntHaptics` e não existe na Web.

## O que já é testado

| Regra | Teste |
|---|---|
| Contraste e distância entre cores | [palette_check_test.dart](../../test/tool/palette_check_test.dart) |
| Alto contraste, densidade compacta, valores ocultos e 200%, em cada história do catálogo | [story_boards_test.dart](../../test/widgetbook/story_boards_test.dart) |
| Foco e Esc nas camadas | [cnt_layers_test.dart](../../test/core/widgets/cnt_layers_test.dart) |
| Gráfico por teclado e por toque | [cnt_chart_interaction_test.dart](../../test/core/widgets/cnt_chart_interaction_test.dart) |
| Maior texto entre o do sistema e o do app | [a11y_text_scale_floor_test.dart](../../test/core/widgets/a11y_text_scale_floor_test.dart) |
| Dinheiro e quantidade cobertos | [personal_figures_mask_test.dart](../../test/features/privacy/personal_figures_mask_test.dart) |
| Ajuda de termo | [term_help_a11y_test.dart](../../test/core/widgets/term_help_a11y_test.dart) |

Teste verde não substitui a passada com uma pessoa.

## Roteiro: oito passadas

Faça em cada tela, no tema escuro e no claro. Use a [simulação](../guias/rodar.md#simulação), com a carteira fictícia, ou uma conta de teste no aparelho.

1. **Só teclado.** Tab segue a leitura, o foco está sempre à vista, e Esc fecha e devolve o foco.
2. **TalkBack**, no Android. Cada controle diz nome, valor e estado, uma vez.
3. **VoiceOver**, no iOS. O mesmo.
4. **Alto contraste.** Texto, borda e foco mais fortes, sem perder informação.
5. **Texto a 200%.** Nada cortado, e rolagem só na vertical.
6. **Movimento reduzido.** Nada desliza nem cresce, e tudo ainda funciona.
7. **Valores ocultos.** Nenhum valor em dinheiro nem quantidade é visto ou ouvido.
8. **320 px de largura.** Uma coluna.

Anote sistema, leitor, versão e resultado.

## Roteiro: o que é próprio de cada tela

| Tela | Confira também |
|---|---|
| Visão geral | O patrimônio é lido uma vez, por extenso. Trocar a visão anuncia a escolha e mantém a rolagem. O aviso de novo topo é lido uma vez |
| Pendências | A contagem vem antes dos itens. "Como conferir" diz se está aberto |
| Meus ativos | Ordenar diz a direção. O detalhe diz se está aberto |
| Meus ativos, Tabela | O corpo é uma parada do Tab. Cada linha é uma frase. Enter abre o Raio-X, Esc volta à linha, e "?" mostra os atalhos |
| Raio-X | O painel anuncia o título e recebe o foco. As compras têm outro caminho além das velas, na aba Movimentações |
| Registro | A contagem de sugestões é anunciada. Com erro, o foco vai ao primeiro campo inválido. O botão principal fica à vista com o teclado aberto. "Desfazer" é alcançável |
| Proventos | Cada barra diz mês, recebido e a receber. No mapa, cada célula diz ativo, mês e valor |
| Extrato | Filtrar anuncia a nova contagem |
| Risco e metas | Na correlação, cada par diz os dois nomes e o coeficiente. Ao ajustar uma meta, o valor e o que falta para 100% são anunciados |
| Mercado | O preço que se atualiza não é lido a cada vez. O quadro das velas tem um resumo. Não há leitura vela a vela |
| Panorama de mercado | O link da notícia diz que abre fora do app |
| Explorar ativos | Na comparação, o valor é lido com o nome da linha, e o destaque é dito em texto |
| Independência financeira | O novo ano é anunciado ao soltar o controle |
| Imposto de Renda | Cada mês diz nome, vendas e situação. Copiar anuncia o resultado |
| Bússola | O texto da IA traz o rótulo "Gerado por IA" na leitura. Trocar de aba anuncia a escolhida |
| Travessia | A Linha é lida em ordem de data. Com movimento reduzido, nada pulsa |
| Importar e exportar | O andamento e o resultado são anunciados |
| Minha conta | Cada preferência diz o nome e a escolha |
| Modo Organizar | Erguer, mover e soltar pelo teclado. O leitor diz nome, posição e total |
| Entrada | A ilustração não é lida. O acesso vem antes da história. Conta sem acesso diz o motivo |

O passo a passo de dezembro de 2026, com o teste de cada item, está no [roteiro anterior](../historico/design-system/acessibilidade.md).

## Falha conhecida

**Velas com leitor de tela ligado, na Web.** A camada de leitura do Flutter fica por cima do gráfico, e o mouse não chega a ele: o cursor e as etiquetas dos alfinetes não respondem. Visto no Chrome, no Raio-X. As compras continuam na aba Movimentações. Está nas [pendências](pendencias.md).

Conferido em 2027-01-02.
