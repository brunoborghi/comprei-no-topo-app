# Conferência do Cume

Lista de [design.md](design.md), seção 14.

## Parada 1, fim da onda 1

**Aprovação do titular:** dada em 01/01/2027. As ondas 2 a 9 podem começar depois que o PR desta onda entrar na `main`.

| Data | Decisão | Desvios apontados |
| :--- | :--- | :--- |
| 01/01/2027 | Visual aprovado | Nenhum |

Conferência feita em 01/01/2027 por quem executou a onda. Para percorrer o catálogo, rode `flutter run -d chrome -t widgetbook/main.dart` e abra **Telas**. As histórias são as oito da tabela de capturas. Largura, tema e valores ocultos se trocam em **Addons**.

### Lista

| # | Item | Situação | Nota e captura |
| :--- | :--- | :--- | :--- |
| 1 | Primeira dobra na ordem: aviso, abas, frase de abertura, valor principal, indicadores, caminhos, filtros, gráfico ou lista | Conforme, com uma diferença | As abas vêm antes do aviso, porque ficam na moldura da página, como na Travessia. O resto segue a ordem. [Achados, dado antigo](conferencia/bussola-achados-1440-escuro.webp) |
| 2 | Um só elemento violeta cheio por dobra | Conforme, depois de corrigir | "Escrever agora" era um segundo botão cheio, ao lado de "Registrar". Agora é secundário. [Carta, ainda não escrita](conferencia/bussola-carta-390-claro.webp) |
| 3 | Bricolage só no valor principal e nos títulos a partir de 16 px; IBM Plex Sans tabular no restante | Conforme | Estilos só de `context.cntText`. [E se](conferencia/bussola-e-se-1440-claro.webp) |
| 4 | Cartões flat com borda de 1 px, sem sombra | Conforme | [Achados](conferencia/bussola-achados-1440-claro.webp) |
| 5 | Cantos superelípticos de 10 a 24 por `CntRadius`; selo, barra e pílula circulares | Conforme | Nenhum raio escrito à mão: `literals_check` em zero. [Espelho](conferencia/bussola-espelho-390-claro.webp) |
| 6 | Ícones Lucide. Nenhum widget Material genérico | Conforme | `material_check` sem aumento. Explorar ativos passou a usar o telescópio, porque a bússola agora é desta página. |
| 7 | Conteúdo de margem a margem; `CntFlowGrid`; indicadores até 392; prosa até 680 | Conforme, depois de corrigir | O aviso de dado antigo do Espelho passava de 680 com o texto ampliado. O texto foi encurtado. [Achados](conferencia/bussola-achados-2560-escuro.webp) |
| 8 | Nível e situação com glifo ou texto além da cor. Ganho e perda com sinal | Conforme | [As quatro situações da tese](conferencia/tese-390-claro.webp) |
| 9 | Máscara em cartão, gráfico, dica, acessibilidade e transição | Conforme no que esta onda desenha | Cartão, gráfico, texto da IA e acessibilidade conferidos. A dica e a transição vêm dos componentes existentes e serão vistas no app na Parada 2. [Valores ocultos](conferencia/bussola-e-se-390-escuro.webp) |
| 10 | Rótulos com o termo de `CntTerm`; títulos em substantivo curto | Conforme, depois de corrigir | "IBOV" na pergunta virou "Ibovespa". As perguntas são títulos em forma de pergunta, por desenho. |
| 11 | Carregando, vazio e erro por região, com ação | Conforme, com duas exceções | "Esta aba ainda não está disponível" e "Histórico curto para ler padrões" (com menos de 12 compras) não têm ação, porque não há o que fazer ali. "Tentar de novo" trocou a seta de avanço pelo ícone de atualizar. [Estados do Espelho](conferencia/bussola-espelho-1440-claro.webp) |
| 12 | Foco visível, ordem de teclado, alvos de toque e contraste AA nos dois temas | Conforme, depois de corrigir | O motivo de uma pergunta sem resposta ficava apagado junto com o item. Agora tem o contraste de texto secundário. Alvos de 44 px e contraste medidos em todos os estados, a 390 px, nos dois temas. Foco e ordem por Tab vistos no navegador, na aba Achados. Leitor de tela fica para a Parada 2. [Perguntas sem resposta](conferencia/bussola-perguntas-1440-escuro.webp) |
| 13 | Texto da IA sempre rotulado, e distinguível do texto calculado | Conforme | "Gerado por IA" e fio violeta em todos os textos. [Último balanço](conferencia/ultimo-balanco-390-claro.webp) |

Outros dois desvios corrigidos nesta onda: o título da pergunta aparecia duas vezes no celular, e o Espelho sem compras dizia "0 compras".

### Capturas

Cada prancha reúne todos os estados da história, com o nome de cada um. As de 1440 e 2560 estão reduzidas.

| História | 390 | 1440 | 2560 |
| :--- | :--- | :--- | :--- |
| Bússola · Achados | [claro](conferencia/bussola-achados-390-claro.webp) · [escuro](conferencia/bussola-achados-390-escuro.webp) | [claro](conferencia/bussola-achados-1440-claro.webp) · [escuro](conferencia/bussola-achados-1440-escuro.webp) | [claro](conferencia/bussola-achados-2560-claro.webp) · [escuro](conferencia/bussola-achados-2560-escuro.webp) |
| Bússola · Carta | [claro](conferencia/bussola-carta-390-claro.webp) · [escuro](conferencia/bussola-carta-390-escuro.webp) | [claro](conferencia/bussola-carta-1440-claro.webp) · [escuro](conferencia/bussola-carta-1440-escuro.webp) | [claro](conferencia/bussola-carta-2560-claro.webp) · [escuro](conferencia/bussola-carta-2560-escuro.webp) |
| Bússola · Perguntas | [claro](conferencia/bussola-perguntas-390-claro.webp) · [escuro](conferencia/bussola-perguntas-390-escuro.webp) | [claro](conferencia/bussola-perguntas-1440-claro.webp) · [escuro](conferencia/bussola-perguntas-1440-escuro.webp) | [claro](conferencia/bussola-perguntas-2560-claro.webp) · [escuro](conferencia/bussola-perguntas-2560-escuro.webp) |
| Bússola · Espelho | [claro](conferencia/bussola-espelho-390-claro.webp) · [escuro](conferencia/bussola-espelho-390-escuro.webp) | [claro](conferencia/bussola-espelho-1440-claro.webp) · [escuro](conferencia/bussola-espelho-1440-escuro.webp) | [claro](conferencia/bussola-espelho-2560-claro.webp) · [escuro](conferencia/bussola-espelho-2560-escuro.webp) |
| Bússola · E se | [claro](conferencia/bussola-e-se-390-claro.webp) · [escuro](conferencia/bussola-e-se-390-escuro.webp) | [claro](conferencia/bussola-e-se-1440-claro.webp) · [escuro](conferencia/bussola-e-se-1440-escuro.webp) | [claro](conferencia/bussola-e-se-2560-claro.webp) · [escuro](conferencia/bussola-e-se-2560-escuro.webp) |
| Antes de comprar | [claro](conferencia/antes-de-comprar-390-claro.webp) · [escuro](conferencia/antes-de-comprar-390-escuro.webp) | [claro](conferencia/antes-de-comprar-1440-claro.webp) · [escuro](conferencia/antes-de-comprar-1440-escuro.webp) | [claro](conferencia/antes-de-comprar-2560-claro.webp) · [escuro](conferencia/antes-de-comprar-2560-escuro.webp) |
| Raio-X: tese | [claro](conferencia/tese-390-claro.webp) · [escuro](conferencia/tese-390-escuro.webp) | [claro](conferencia/tese-1440-claro.webp) · [escuro](conferencia/tese-1440-escuro.webp) | [claro](conferencia/tese-2560-claro.webp) · [escuro](conferencia/tese-2560-escuro.webp) |
| Raio-X: último balanço | [claro](conferencia/ultimo-balanco-390-claro.webp) · [escuro](conferencia/ultimo-balanco-390-escuro.webp) | [claro](conferencia/ultimo-balanco-1440-claro.webp) · [escuro](conferencia/ultimo-balanco-1440-escuro.webp) | [claro](conferencia/ultimo-balanco-2560-claro.webp) · [escuro](conferencia/ultimo-balanco-2560-escuro.webp) |

As capturas vêm de `test/widgetbook/cume_telas_capture.dart` com `CAPTURE_FULL=true`, que desenha as mesmas histórias do catálogo. No navegador foi conferida a aba Achados.

### Diferenças do plano

- As abas usam `CntUnderlineTabs`, e não `CntSegmentedTabs`: é o componente que `docs/design-system/padroes.md`, seção 1.3, pede para abas de página.
- `CntPageScaffold` não tem mais `fill`. A página usa a forma atual.
- As histórias da tese e do balanço estão em `raio_x_tese.dart`, e a do painel de compra em `registro_antes.dart`.
- `lib/app/app.dart` também mudou, para fornecer o cubit do ponto de novidade. O ponto fica apagado até a onda 3.

## Parada 2, onda 10

**Aprovação do titular:** pendente (tarefa 10.6).

Conferência feita em 01/01/2027 por quem executou a onda, em duas partes:

- **Dados reais:** a versão publicada em 01/01/2027, na Web, com a sessão que o titular já tinha aberta e a API real.
- **Catálogo:** as histórias do Widgetbook, com dados de exemplo, medidas por teste em todas as telas.

O repositório é público. Por isso a passada com dados reais está registrada só em texto, sem captura, valor nem código da carteira. As capturas são do catálogo.

### O que foi visto com dados reais

| Tela | Tema claro, valores visíveis | Tema escuro, valores ocultos |
| :--- | :--- | :--- |
| Achados | 390, 1024, 1440, 2560 | 390, 768, 1200, 1440, 1920 |
| Carta | 390, 1200, 1440, 2560 | 390, 768 |
| Perguntas | 1200, 1440, 1920 | 390, 768, 1440 |
| Espelho | 1440, 1920, 2560 | 390, 768 |
| E se | 768, 1200, 1440, 2560 | 390, 768, 1440 |
| Antes de comprar, sem gravar | Só no catálogo | 390, 1440 |
| Raio-X: achado no cabeçalho, tese vazia e balanço | Só no catálogo | 1440 |
| Achado na Visão geral | 1024 | Só no catálogo |
| Caminho do achado em Proventos e em Risco e metas | Só no catálogo | 1440 |

As combinações que faltam nesta tabela foram conferidas só no catálogo. Também ficaram só no catálogo e nos testes:

- texto em 200% e movimento reduzido;
- tese gravada e as quatro situações dela: a conta não tem tese, e nenhuma foi escrita nela;
- falhas, teto do dia e IA desligada;
- achado de setor.

### Lista

"Todas" são as cinco abas, o painel de compra, a tese e o balanço.

| # | Item | Dados reais | Catálogo | Nota e captura |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Primeira dobra na ordem | Conforme nas cinco abas | Conforme | As abas vêm antes do aviso, como na Parada 1. [E se](conferencia/bussola-e-se-1440-claro.webp) |
| 2 | Um só violeta cheio por dobra | Conforme nas telas vistas | Conforme | Só "Registrar". No registro, só "Registrar compra". [Carta](conferencia/carta-onda-4-1440-claro.webp) |
| 3 | As duas vozes da tipografia | Conforme nas telas vistas | Conforme | [Espelho](conferencia/bussola-espelho-1440-escuro.webp) |
| 4 | Cartões flat com borda de 1 px | Conforme nas telas vistas | Conforme | [Achados](conferencia/achados-onda-3-1440-claro.webp) |
| 5 | Cantos por `CntRadius` | Conforme nas telas vistas | Conforme | `literals_check` em zero |
| 6 | Ícones Lucide, nenhum Material genérico | Conforme nas telas vistas | Conforme | `material_check` sem aumento |
| 7 | De margem a margem, prosa até 680 | Conforme até 2560 | **Desvio 6, corrigido** | [Avisos do Espelho](conferencia/bussola-espelho-2560-claro.webp) |
| 8 | Glifo ou texto além da cor, sinal em ganho e perda | Conforme | Conforme | [Situações da tese](conferencia/tese-390-claro.webp) |
| 9 | Máscara em cartão, gráfico, dica, acessibilidade e transição | Conforme: cartões, gráfico, dica do gráfico, preço médio do painel de compra | Conforme | O leitor de tela foi conferido pelo texto de acessibilidade, em teste. [Valores ocultos](conferencia/bussola-e-se-390-escuro.webp) |
| 10 | Termo de `CntTerm`, títulos curtos | **Desvio 1, corrigido** | Conforme | "Meta" aparecia para quem não tem meta |
| 11 | Carregando, vazio e erro por região | **Desvios 2 e 3, corrigidos** | Conforme | [E se](conferencia/bussola-e-se-390-claro.webp) · [Espelho](conferencia/bussola-espelho-390-claro.webp) |
| 12 | Foco, teclado, toque e contraste | Conforme: Tab, foco visível e Enter nas abas e nas perguntas, em 1200 | Conforme | Toque e contraste medidos em todos os estados, a 390, nos dois temas |
| 13 | Texto da IA rotulado | Conforme: carta, explicação e balanço | Conforme | [Último balanço](conferencia/ultimo-balanco-390-claro.webp) |

### Desvios

Os desvios 1 a 5 só aparecem com dados reais. Todos têm teste e foram repetidos no catálogo ou em teste. **A versão corrigida ainda não foi vista com dados reais:** isso depende do deploy.

| # | Desvio | Onde | Correção |
| :--- | :--- | :--- | :--- |
| 1 | As metas que o app sugere apareciam como meta da pessoa, enquanto Perguntas dizia "Sem meta definida por classe" | Achados, Carta, Visão geral, painel de compra | Só a meta gravada pela pessoa conta. A regra é uma só, `PortfolioSnapshot.hasOwnTargets`, usada também por Perguntas e pelo fechamento da Travessia |
| 2 | Com falha só nos preços de alguns ativos, o aviso dizia que as compras não foram atualizadas | Espelho | O aviso diz de quantos ativos faltam preços e em que leitura isso pesa. [Preços de dois ativos](conferencia/bussola-espelho-1440-claro.webp) |
| 3 | Com falha só no Ibovespa, o aviso não citava o Ibovespa | E se | "Não foi possível carregar o Ibovespa. A comparação com o CDI está em dia." [Sem o Ibovespa](conferencia/bussola-e-se-1440-claro.webp) |
| 4 | "Aportes depois de alta" não aparecia em contas com retorno diário | Espelho | A leitura usa o mesmo retorno mensal dos Achados e das Perguntas |
| 5 | O pedido de explicação levava nomes que a pessoa deu a produtos próprios. A decisão T4 permite só códigos | Perguntas | Só código de mercado é enviado. A lista acaba no primeiro nome próprio, para o seguinte não passar por maior |
| 6 | Com o texto ampliado, um aviso longo passava de 680 | `CntNotice`, em todo o app | A frase do aviso para na largura de leitura |
| 7 | O achado "abaixo do CDI" sumia nos primeiros dias do mês, até sair o índice do mês anterior | Achados | Vale a janela de 12 meses que já tem o índice, como em Perguntas |
| 8 | As capturas da aba E se eram de antes da onda 7 | Este documento | Refeitas, e as do Espelho também, nas três larguras e nos dois temas |

O teste de larguras da Bússola ganhou texto em 200% a 390, 768 e 1440, em todos os estados. Antes, a escala só era medida a partir de 1920.

Uma carta já escrita não muda. A que citou uma meta sugerida continua com o texto até a semana seguinte.

### Privacidade (10.3)

Conferência feita com o tráfego aberto, na Web, com a conta do titular. Foram lidos os corpos dos pedidos a `/api/v1/ai/*`:

| Pedido | O que leva |
| :--- | :--- |
| `PUT findings/seen` | Identificadores dos achados |
| `POST letters` | Tipo, assunto, percentuais, pontos percentuais e o tom |
| `POST explanations` | Classes, percentuais e nomes das posições. Ver o desvio 5 |
| `POST earnings-notes/{código}` | Corpo vazio |
| `GET` de teto, teses e cartas | Sem corpo |

Nenhum levou valor em reais, saldo ou quantidade. A gravação e a conferência da tese não foram exercitadas com dados reais, só em teste. Elas levam a frase da pessoa, com aviso na tela. O pedido de explicação corrigido também foi conferido só em teste.

Chamadas ao modelo feitas com a conta do titular nesta conferência: uma carta, uma explicação e um balanço. Nenhuma conferência de tese.

### Três decisões do titular

Nada abaixo foi implementado.

**A. E se: descontar as retiradas.** Hoje o cenário repete os aportes e não repete as retiradas, e a tela diz isso. Quem retirou dinheiro aparece mais abaixo do índice do que ficou de fato.

- **O que muda:** o cenário passa a usar o fluxo líquido do mês, com a retirada diminuindo o saldo simulado. Muda também a frase do rodapé do gráfico. Falta definir o que mostrar se a retirada deixar o cenário negativo.
- **Arquivos:** `wealth_history.dart` (o mês ganha o fluxo líquido, sem mexer em `contribution`, que a Travessia usa), `what_if_service.dart`, `what_if_copy.dart`, os testes e o requisito "Cenários com os mesmos aportes".
- **Tamanho:** pequeno, um PR.
- **Estado atual:** [1440 claro](conferencia/bussola-e-se-1440-claro.webp) · [390 escuro](conferencia/bussola-e-se-390-escuro.webp)

**B. Antes de comprar: painel abaixo de "Resumo" no computador.** Hoje o painel fica depois do último campo, na coluna do formulário. Em 1440 é preciso rolar para vê-lo, com espaço livre ao lado.

- **O que muda:** a partir da largura em que o Resumo vai para o lado, o painel passa para baixo dele. No celular continua depois dos campos. Falta conferir a altura da janela com o painel completo e com o texto em 200%.
- **Arquivos:** `quick_composer_sheet_layout.dart`, `registro_antes.dart`, os testes do formulário e as imagens de referência do registro.
- **Tamanho:** pequeno, um PR.
- **Estado atual:** [1440 claro](conferencia/registro-antes-de-comprar-1440-claro.webp) · [390 claro](conferencia/registro-antes-de-comprar-390-claro.webp)

**C. Tese: preservar o texto não gravado.** Hoje, sair da aba Fundamentos do Raio-X e voltar descarta o que foi digitado e não gravado.

- **O que muda:** o rascunho passa a viver enquanto o Raio-X do ativo está aberto. Ao fechar o Raio-X ou trocar de titular, ele é descartado. Nada vai para o aparelho. Falta decidir se fechar com rascunho pede confirmação, como o registro de compra.
- **Arquivos:** `asset_thesis.dart` e `thesis_block.dart` (que já aceita um texto inicial em `draft`), o Raio-X, que guardaria o rascunho, e os testes.
- **Tamanho:** pequeno, um PR.
- **Estado atual:** [1440 claro](conferencia/tese-1440-claro.webp) · [390 claro](conferencia/tese-390-claro.webp)

### Depende do titular

- [ ] **Aparelho Android e, havendo, iOS (10.1).** Percorrer as cinco abas, o painel de compra e o Raio-X, nos dois temas, com valores ocultos e com a fonte do sistema no máximo.
- [ ] **Leitor de tela no aparelho (10.1).** TalkBack ou VoiceOver em Achados, E se e no painel de compra, com valores ocultos.
- [ ] **Repetir os desvios 1 a 5 com dados reais,** depois do deploy.
- [ ] **Uma semana de uso real dentro do teto (10.4).** Conferir `GET /api/v1/admin/usage/ai` e que nenhuma chamada foi a modelo pago.
- [ ] **Cota gratuita do Gemini no AI Studio.** Comparar com os tetos de 12 chamadas por titular e 100 no total, por dia.
- [ ] **As três decisões acima.**
- [ ] **Aprovação final e arquivamento (10.6).**
