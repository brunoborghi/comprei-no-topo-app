# Aceite da onda 6

O que o código e os testes já cobrem, e o que só pessoas e aparelhos podem confirmar. Nenhum resultado abaixo foi preenchido sem execução.

## Coberto por testes automáticos

| Regra | Teste |
|---|---|
| Abas em uma linha a 100%, à esquerda a partir de 768 px, com a aba escolhida visível | `test/core/widgets/underline_tabs_test.dart` |
| Abas quebram em linhas com texto ampliado, sem esconder nenhuma | `test/core/widgets/underline_tabs_test.dart` |
| Ajuda abre com Enter e Espaço, fecha com Escape e devolve o foco | `test/core/widgets/term_help_a11y_test.dart` |
| Leitor de tela recebe um só botão com nome e dica. Ordenar e pedir ajuda são ações separadas | `test/core/widgets/term_help_a11y_test.dart` |

## Aparelho (6.2 e 6.3)

Usar a carteira fictícia, nos dois temas. Registrar aparelho, sistema e resultado.

| # | Passo | Esperado | Android | iOS |
|---|---|---|---|---|
| 1 | Registrar uma compra com o teclado aberto | O campo em edição e o botão de salvar ficam visíveis | | |
| 2 | Arrastar as abas do Raio-X e do Imposto de Renda | As abas rolam e a página não anda | | |
| 3 | Abrir uma ajuda e arrastar para baixo | A folha fecha e a tela volta à mesma posição | | |
| 4 | Voltar pelo gesto do sistema com a ajuda aberta | Fecha só a ajuda | | |
| 5 | Girar o aparelho em Mercado e na tela cheia do gráfico | Nada fica sob a câmera ou a barra do sistema | | |
| 6 | Abrir "Opções do gráfico" e trocar o intervalo | O gráfico continua respondendo ao toque depois | | |

## Leitor de tela (6.3)

TalkBack no Android e VoiceOver no iOS.

| # | Passo | Esperado | TalkBack | VoiceOver |
|---|---|---|---|---|
| 1 | Percorrer os indicadores da Visão geral | Nome, valor e leitura em palavras, uma vez cada | | |
| 2 | Abrir a ajuda de um indicador e fechar | O foco volta ao indicador | | |
| 3 | Trocar de aba no Raio-X | Anuncia a aba e que está selecionada | | |
| 4 | Ocultar os valores e percorrer a tela | Nenhum valor pessoal é lido | | |
| 5 | Desligar a internet e atualizar | A mensagem de falha é anunciada uma vez | | |

## Teste de compreensão (0.3 e 6.4)

Cinco pessoas, sendo ao menos duas iniciantes, com a carteira fictícia. Sem ajudar durante a tarefa. Não anotar nome nem dado pessoal: usar P1 a P5.

Comparar a versão do commit `99d01ff`, que só tem a onda 1, com a atual. Alternar qual delas cada pessoa vê primeiro.

| Pergunta | P1 | P2 | P3 | P4 | P5 |
|---|---|---|---|---|---|
| Quanto você ganhou até hoje? E quanto disso veio de proventos? | | | | | |
| Este +25,88% e este +37,24% são a mesma coisa? | | | | | |
| Sua carteira está concentrada? Como você sabe? | | | | | |
| O preço que está na tela é de agora? | | | | | |
| Falta quanto para sua meta de independência? | | | | | |
| Onde você veria notícias e juros? (menu "Panorama de mercado" e "Notícias e economia") | | | | | |
| Onde você veria quanto juntar para viver de renda? (menu "Simulador FIRE" e "Independência financeira") | | | | | |

Marcar **sozinho**, **com ajuda** ou **não conseguiu**, e anotar as palavras que a pessoa usou.

**Critério:** quatro de cinco acertam sozinhas, e ninguém interpreta dado ausente como zero. Os nomes novos de menu só entram se passarem.
