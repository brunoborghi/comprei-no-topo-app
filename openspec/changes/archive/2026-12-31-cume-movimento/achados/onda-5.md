# Achados, Onda 5 (cobertura e fechamento)

30/12/2026. Tarefas 5.1 a 5.5 e 5.7 a 5.13, em duas passadas. A [segunda](#segunda-passada) aplica P-24 a P-26 e corrige parte do que a primeira achou. A 5.6 é do responsável.

## Conferir

- **A barra lateral dava um salto visível.** Ao passar pelos 200 px, os ícones pulavam cerca de 65 px para a direita e 17 px para baixo num quadro só, e voltavam deslizando. É anterior à mudança. Corrigido na segunda passada (P-26).
- **Os botões internos do calendário** seguem com o tooltip do Material: aceito em P-25.
- **A troca de visão no Raio-X deixa a área vazia por um instante.** Ver a tabela da conferência.

## O que mudou

| Tarefa | Antes | Agora |
|---|---|---|
| 5.7 Quatro esmaecimentos (P-16) | Linear | `enter` no que aparece (`dropIn`, divisor do painel ao surgir). `exit` no que some (divisor ao sair, fundo do realce do número, onda do alfinete) |
| 5.8 `CntIconButton` (P-18) | Tooltip do Material: 150 e 75 ms, sem ler a preferência do app | `CntTooltip` |
| 5.9 `CntPageRoute` (P-19) | Com movimento reduzido, a página solta antes da metade ainda deslizava por cerca de 350 ms | Volta na hora. O gesto continua |

`CntTooltip` abria também quando o foco voltava ao botão depois de um clique com o mouse, por exemplo ao fechar um painel. Agora só abre com o foco que vem do teclado.

## Testes

Nove testes falham sem o código desta onda: arrasto do iPhone com movimento reduzido, `dropIn`, onda, realce do número, divisor do painel, e quatro do tooltip de botão de ícone (movimento, movimento reduzido, foco depois do clique e texto para leitor de tela).

Os de menu, popover, diálogo, painel, folha, aviso e rosca passam também sem o código. São cobertura do que já estava certo, e não prova de defeito.

`cnt_panel_interactions_test.dart` procurava o botão por fora do tooltip. A ordem inverteu, e a busca foi ajustada. A medida de 44 px continua a mesma.

## 5.4, conferência no Chrome

Compilação `--release` da árvore desta onda, com a carteira de exemplo de `tool/ux_sim`. O Chrome rodou **sem janela**, com o ponteiro e o teclado enviados pelo protocolo de depuração. É o caminho de entrada do navegador, mas não é uma pessoa com um mouse. Temas escuro e claro, salvo onde a tabela diz outra coisa.

**Os três pontos de design 7**

| Pergunta | Resposta |
|---|---|
| O navegador repassa ao Flutter o pedido de movimento reduzido? | Sim. Com o pedido emulado, desvio, cascata e barra lateral aparecem prontos. Com o Chrome aberto com `--force-prefers-reduced-motion`, a barra troca na hora. A passagem do Windows para o Chrome não foi testada: exigiria mudar uma configuração do sistema |
| A barra lateral salta aos 200 px? | Sim, nos dois sentidos. Corrigido depois (P-26). Filmado no escuro, quadro a quadro |
| A escala de 0,985 e o hover de 90 ms se notam? | A medida está certa; a percepção é de quem usa. Na linha de Meus ativos, a cor do hover chega ao fim em cerca de 100 ms. A escala recua 9 px de cada lado numa linha de cerca de 1.120 px, em cerca de 150 ms, e se vê na captura |

**O restante da lista**

| Item | Visto |
|---|---|
| Realce com sangria: linha de tabela, linha de lista, sanfona, link de ação, ajuda do indicador | Com respiro, sem corte pelo card e sem cobrir o vizinho |
| Seta do hover | No lugar reservado; nenhuma coluna anda. Linha com seta própria mostra uma só |
| Tooltip, inclusive de botão de ícone | Com o desenho do sistema. Fica no lugar enquanto some, mesmo que o botão ande, como na barra lateral |
| Combobox | Lista abre sob o campo e fecha com Esc |
| Calendário | Abre e fecha como os outros diálogos, sobre o Registro |
| Raio-X, troca de visão | Uma versão só. Num dos quadros filmados o bloco está vazio; no seguinte ele já reaparece, esmaecendo. As velas chegam depois, entre 270 e 380 ms do clique no escuro |
| Mapa | Revela da esquerda para a direita, uma vez |
| Cascata e desvio | Barras crescem em sequência; textos já no lugar |
| Importar/Exportar | O conteúdo troca direto, e só o indicador desliza. Abas filmadas só no escuro |

**Detalhes.** Os dois primeiros foram corrigidos na segunda passada.

- Em Risco, o realce da ajuda de "Diversificação" encosta no fim do rótulo ao lado, sem cobri-lo.
- No Extrato, o realce do título "Data" termina a cerca de 5 px do título "Ativo".
- Os realces de "Caminhos" e dos indicadores têm os cantos quase retos.

**Não conferido**

- Android, iOS, Safari, Firefox e Chrome com janela.
- Arrasto da folha e volta por arrasto no iPhone: só por teste.
- Pressionar, hover quadro a quadro e barra lateral no tema claro.
- Cascata do Imposto de Renda.
- Etapas da importação depois de "Arquivo": nenhum arquivo foi enviado.
- "Histórico da carteira", no Extrato: a carteira de exemplo devolve "Consulta interrompida". Só o painel foi visto.

As capturas ficaram fora do repositório, na pasta de trabalho da sessão.

## 5.10, quadros na Web em 2560

`main` (`f6fb9156`) contra `de9c309f`, o merge do PR 116. Compilação `--release`, 2560 por 900, tema escuro, Chrome sem janela com perfil novo em cada execução, 12 rodadas intercaladas em dois blocos de seis. Tempo de trabalho por quadro, em ms.

**A diferença não é só desta mudança.** Entre as duas versões entraram também os PRs de outras mudanças (118 a 132).

**Processos ao lado**

| Momento | CPU da máquina | Processos |
|---|---|---|
| Início do bloco 1 | 64% | 11 `flutter_tester` de outras sessões, parados. Nenhum `dart` |
| Entre os blocos | 48% | Os mesmos 11, parados, e um `dartvm` com 5% de um núcleo |
| Fim do bloco 2 | 100% | 17 `flutter_tester`, seis deles em uso pleno, 3 `dart`, 3 `dartvm` e 3 `dartaotruntime`, de outra sessão |

O bloco 1 é o mais limpo. O 2 pegou uma suíte de testes de outra sessão, que não encerrei.

| Medida, p95 | Bloco | `de9c309f` | `main` | Mediana |
|---|---|---|---|---|
| Visão geral, rolagem | 1 | 5,9 · 5,8 · 6,3 · 7,8 · 6,8 · 7,2 | 6,1 · 5,6 · 5,8 · 7,1 · 6,3 · 6,9 | 6,5 para 6,2 |
| | 2 | 7,5 · 8,7 · 8,5 · 8,3 · 8,3 · 9,2 | 6,2 · 6,0 · 7,4 · 8,5 · 8,4 · 8,0 | 8,4 para 7,7 |
| Visão geral, abertura, depois da montagem | 1 | 35,2 · 22,1 · 21,8 · 36,0 · 39,2 · 36,5 | 34,5 · 32,7 · 22,1 · 22,6 · 35,8 · 48,4 | 35,6 para 33,6 |
| | 2 | 36,4 · 25,1 · 45,0 · 45,0 · 29,3 · 47,6 | 35,5 · 29,1 · 30,4 · 31,5 · 29,7 · 30,0 | 40,7 para 30,2 |
| Independência, quadro que monta a tela | 1 | 173,9 · 173,5 · 168,9 · 233,2 · 188,1 · 195,0 | 172,4 · 171,3 · 171,3 · 206,0 · 204,7 · 187,6 | 181,0 para 180,0 |
| | 2 | 171,4 · 229,1 · 235,7 · 280,0 · 254,1 · 260,0 | 200,3 · 239,3 · 268,8 · 243,9 · 269,1 · 241,4 | 244,9 para 242,7 |
| Independência, abertura, depois da montagem | 1 | 14,5 · 13,6 · 12,9 · 15,4 · 14,5 · 15,6 | 13,6 · 12,3 · 12,9 · 14,6 · 15,1 · 14,4 | 14,5 para 14,0 |
| | 2 | 15,0 · 21,0 · 18,7 · 18,2 · 23,4 · 17,5 | 13,7 · 18,5 · 23,8 · 20,2 · 20,6 · 18,1 | 18,5 para 19,4 |
| Independência, rolagem | 1 | 6,5 · 6,0 · 6,6 · 8,8 · 6,7 · 6,8 | 5,9 · 5,6 · 5,8 · 6,1 · 8,0 · 8,8 | 6,7 para 6,0 |
| | 2 | 6,9 · 9,3 · 8,1 · 8,9 · 9,2 · 8,7 | 6,6 · 9,8 · 9,1 · 8,1 · 11,4 · 8,7 | 8,8 para 8,9 |

O quadro que monta a Visão geral, o maior da abertura, foi de 293 · 293 · 280 · 311 · 310 · 304 para 299 · 280 · 304 · 290 · 324 · 326 no bloco 1. A mediana subiu de 299 para 302.

No bloco 1, nenhuma mediana piorou mais de 3 ms, e o quadro que monta a Independência ficou igual. As diferenças são menores que a variação entre rodadas da mesma versão. Nada foi retirado.

## Imagens de referência

Nenhuma muda. Comparadas no Windows com e sem o código da onda: as mesmas 90 falham nas duas versões, com imagens idênticas byte a byte, e as outras 222 passam nas duas. As histórias são gravadas com movimento reduzido.

## Escolhas sem decisão escrita

- `enter` para o que aparece e `exit` para o que some, nos quatro de P-16.
- A curva da onda entrou na função comum. Vale também para o ponto de hoje da Linha e para a celebração dos gráficos.
- O tooltip abre com foco só quando ele vem do teclado.
- O botão de ícone e o tooltip são lidos como um item só pelo leitor de tela.

## Segunda passada

**Barra lateral (P-26).** O mesmo salto foi filmado em `de9c309f`: é anterior a esta mudança, que não tocou na lógica dos 200 px.

- A barra trocava de arranjo de uma vez. Agora o que muda de lugar (recuos, altura entre os grupos, botão) acompanha a largura. Rótulos, ícone e texto do botão continuam a trocar aos 200 px.
- Os ícones andam 5 px na horizontal, até o meio da barra recolhida.
- **O botão não pode ficar parado até o fim e também não pular**, porque recolhido ele fica embaixo da marca. Ele segue a borda direita e desce 54 px pelo caminho.
- O teste compara cada ícone, a marca, o retrato e o botão a cada 8 ms. Nenhum pode andar mais que a borda da barra no mesmo quadro, mais 10% e 1 px. A borda dá a velocidade real: percorre 176 px, e o botão a segue e ainda desce. Sem a correção, "Visão geral" andava 68 px num quadro em que o limite é 9.
- No Chrome, sem janela, filmada nos dois sentidos, no escuro e no claro: nenhum salto. Ao abrir, o tooltip do botão, que está sumindo, passa de cima para baixo dele no caminho.

**Esmaecimentos (P-24).** Os seis usam as curvas do tema. Só a seta do hover tem saída animada, e ela usa `exit`. Cada um tem um teste que falha sem a troca. `journey_content.dart` é override de Categoria A: mudou só a curva.

**Respiro.** A regra de P-07 mede do realce ao próprio conteúdo e proíbe cobrir o vizinho, mas não dizia a distância até ele. A regra ganhou essa linha, com `x2`, para dois casos: nome de coluna e ajuda depois de um rótulo.

- `CntSortHeading`: do lado da outra coluna, o respiro passou para dentro da própria coluna. "Data" ficava a 4 px de "Ativo" na medida do teste, e em Meus ativos e em `CntDataGrid` o realce encostava no nome vizinho. A largura das colunas e a área de toque não mudaram.
- `CntTermHelpButton`: 8 px depois do rótulo. O ícone anda 8 px em Risco, Independência, Raio-X, Comparador e filtros de Explorar.
- No cabeçalho de coluna com ajuda, nada mudou: afastar tiraria largura do nome.

**Raio-X.** Pela leitura, o quadro vazio é do `CntLensFade`, que recomeça da opacidade zero, e não da carga das velas.

**Imagens de referência.** Mudam seis, nenhuma gravada: `CntKeyValue`, `CntSliderField` e `CntTermHelp`, no claro e no escuro, pelos 8 px da ajuda. `CntDesktopSidebar` em repouso não muda. As outras 90 que falham no Windows geram a mesma imagem da primeira passada.
