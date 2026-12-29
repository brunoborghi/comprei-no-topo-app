# Explorar Ativos · roteiro de validação

O piloto cobre o Buscador fundamentalista. A tabela ordenável, a barra de ferramentas e a recuperação no contexto da consulta seguem a referência do IBM Carbon. Os componentes usam os temas e formatadores Cnt em Flutter. As demais abas mantêm sua implementação.

## Reprodução

Execute `flutter run -d chrome -t lib/widgetbook/main.dart` na raiz do app. Abra **05 Visualização → Tabela e cartões**. Em **Addons**, alterne Mobile 390 e Desktop 1200 com Papel quente e Grafite sóbrio. Repita em 320 com texto a 200% e em 1440 para conferir os extremos.

| Verificação | Resultado esperado |
| --- | --- |
| ExploreScreener | Cinco ativos. Desktop com números alinhados à direita. Em espaço estreito, cartões com os mesmos indicadores e ações. |
| CntMarketValue | BRAV4 com DY de 0,0% e ROE negativo. DELT3 com N/D e explicação de indisponibilidade. |
| Ordenar por DY 12M | Alternar sentidos no cabeçalho ou controle móvel. DELT3 fica por último e CORA3 precede ESTR3 no empate. |
| Buscar e filtrar | Buscar Energia e conferir ALFA3 e ESTR3. Buscar um código inexistente e limpar a consulta. |
| Paginação | Em Tabela e cartões, cinco ativos dispensam a barra. Abra 05 Visualização → Lista paginada com 47 ativos. No desktop avance, troque para 20 e confira a volta à primeira página. Com 50, mantenha só o seletor e o total. No celular, role para carregar mais. |
| Comparar | Selecionar até quatro ativos, remover um e incluir outro. |
| CntQueryPanel | Em 07 Feedback, Carregando exibe esqueleto. Sem resultados permite limpar. Falha inicial oferece nova tentativa. Atualizando e Falha ao atualizar preservam a lista. |

O catálogo usa dados fictícios e a mesma barra de filtros do aplicativo. Gráfico, alerta e registro apenas demonstram o acionamento. A tela do app conserva seus filtros completos e integrações. Validar a sessão autenticada e dispositivos físicos separadamente.

Os testes em `test/widgetbook/explore_pilot_test.dart` cobrem a matriz principal. Em `test/features/explore_fire_tax/explore_loading_and_roe_filter_test.dart`, conferir também o enriquecimento por perfil e a retenção de resultados apenas na mesma consulta.

## Busca e filtros

Referências de interação do IBM Carbon — [busca](https://carbondesignsystem.com/components/search/usage/) e [filtros em lote](https://carbondesignsystem.com/patterns/filtering/). A espera de 300 ms, os pontos de quebra e os limites financeiros são decisões locais.

Abra **09 Busca e filtros**, com painel expandido. Teste em 390 e 1200 nos dois temas.

1. Selecione FIIs. Os 47 ativos continuam visíveis até aplicar. Cancelar descarta o rascunho.
2. Reabra Filtros, escolha FIIs e aplique. Devem restar 14. Digite SIM103 para ver um único resultado. Limpar busca restaura os 14 e remover FIIs volta aos 47.
3. Combine DY mínimo, P/VP máximo, P/L máximo e ROE mínimo. Redefinir ajusta o rascunho. Aplicar filtros confirma. As etiquetas permitem remover um critério por vez sem perder a busca.
4. Ordene por Preço no desktop e passe o cursor sobre o título. O destaque deve acompanhar o botão. A seta antecede os rótulos numéricos e o título Ações fica centralizado sobre o grupo de controles. Em celular use Ordenar por.

### Revisão por componente

Usei o índice do relatório Flutter de 14 seções para direcionar a inspeção de código. As capturas originais do usuário orientaram as verificações de alinhamento.

| Área | Achado e ação |
| --- | --- |
| Buscador | O botão herdava a largura da coluna. O título de ações usava alinhamento à direita. Área interativa ajustada ao conteúdo, com mínimo de 44 dp, e cabeçalho centralizado. Teste mede a largura de Preço e compara os centros com tolerância de 2 dp. |
| Fundos imobiliários | O cabeçalho não reservava os 12 dp antes das ações. Adotado o mesmo título ordenável, espaçamento e grupo centralizado. Para acomodar oito colunas, usar cartões abaixo de 1100 dp ou com texto ampliado acima de 16 dp para base 14. |
| Meus Ativos, Proventos e Extrato, Notícias e calendário | Adotaram a barra responsiva compartilhada. O botão passa para a linha seguinte em largura reduzida. Ver matriz de validação abaixo. O ranking de pagadores usa ordenação separada, sem o mesmo botão expandido no cabeçalho. |
| Comparador e Alertas | A busca no código por títulos de ação e controles de ordenação não identificou o mesmo padrão. Sem mudança nessas abas. |

A inspeção de código fora do piloto não substitui uma verificação visual autenticada.

### Contraste dos botões em repouso

Razões calculadas por luminância relativa dos tokens opacos. Em Grafite, Aplicar filtros usa branco sobre #7C3AED (5,70∶1) e os botões secundários usam #A78BFA sobre #262830 (5,40∶1). Em Papel, os mesmos pares têm 8,46∶1 e 6,80∶1. Estes valores cobrem o texto no painel em repouso.

## Busca e filtros nas demais áreas

Abra a pasta **09 Busca e filtros** no Widgetbook. Os quatro casos usam PortfolioFilters e a mesma CntFilterBar do Explorar. Os exemplos abrem expandidos para inspeção. No app, o painel inicia recolhido. Os resultados do catálogo usam dados locais e ilustram a interação, sem carregar carteiras, extratos ou feeds reais.

| Caso | Exercício | Resultado |
| --- | --- | --- |
| Meus Ativos | Selecionar FIIs e aplicar | De oito posições para LUME11. Combinar com Margem de segurança para ver o estado vazio. |
| Proventos e Extrato | Com Jun/2026 selecionado, aplicar Renda | De três lançamentos para um. Remover Renda restaura três. Limpar filtros mostra os cinco. |
| Notícias | Aplicar Somente minha carteira | De quatro notícias para duas. Buscar ALFA3 reduz a uma. Limpar busca preserva as duas. |
| Calendário | Aplicar Somente minha carteira | De cinco eventos para quatro. Copom e Fed permanecem. Combinar com Balanços reduz a um. Limpar filtros restaura os cinco. |

Em Addons, usar Mobile 390 e Desktop 1200 em Grafite sóbrio e Papel quente. Conferir também abertura em Mobile 320 com escala 2. O campo e o botão ficam em linhas distintas abaixo de 445 dp na escala padrão. A referência cresce com a escala de texto. O painel de Meus Ativos no app tem rolagem própria para reservar espaço para a lista.

**Contrato** — digitar aguarda 300 ms, Enter confirma imediatamente. Cancelar descarta o rascunho. Redefinir altera o rascunho até Aplicar filtros. Limpar filtros mantém o texto. Limpar busca preserva os critérios. As etiquetas removem um único critério. A seleção de mês é originada no gráfico do app e pode ser removida no extrato.

## Rodada de espaçamento e homologação

O painel usa 14 dp de margem interna em largura reduzida e 20 dp em largura ampla. O intervalo entre título e opções é de 10 dp. Grupos empilhados têm 20 dp de separação e as colunas têm 32 dp. No Calendário, o aviso sobre eventos macroeconômicos ocupa uma linha própria. O divisor das ações ocupa 32 dp de altura.

Validação autenticada no navegador com o aplicativo local. OK indica fluxo conferido em 390 × 844 ou 1200 × 900.

| Área | 390 Papel | 390 Grafite | 1200 Papel | 1200 Grafite |
| --- | --- | --- | --- | --- |
| Explorar Ativos | OK | OK | OK | OK |
| Meus Ativos | OK | OK | OK | OK |
| Proventos e Extrato | OK | OK | OK | OK |
| Notícias | OK | OK | OK | OK |
| Calendário | OK | OK | OK | OK |

### Evidência funcional da sessão autenticada

Aplicação Flutter web local ligada aos serviços reais, no navegador integrado. Dimensões em pixels lógicos. A auditoria usou o conteúdo autenticado e valores pessoais mascarados. Os quadros no HTML são reconstruções sem dados da conta. O tema Papel quente, a preferência de privacidade inicial, a largura original e a Visão Geral foram restaurados.

Em cada combinação, abrir o painel, selecionar o critério abaixo, cancelar e confirmar o descarte. Reabrir, aplicar e conferir o contador. Pesquisar uma sequência sem correspondência, limpar o texto e conferir a permanência do critério. Limpar os filtros e conferir o retorno ao estado inicial. O aceite se refere a esse caminho, sem extrapolação para todas as combinações de dados.

| Área | Critério exercitado | Antes | Após a revisão |
| --- | --- | --- | --- |
| Explorar Ativos | FIIs | Com a barra lateral aberta, 850 dp úteis não acionavam a tabela. | Tabela a partir de 840 dp úteis na escala padrão. No celular, os cartões mantêm a ordenação e os indicadores. |
| Meus Ativos | FIIs | Em 390 dp, as últimas opções ficavam abaixo da dobra. | Rolagem interna alcança as características e os botões sem cobrir a lista. |
| Proventos e Extrato | Renda | A lista interna tratava todos os lotes como visíveis. O extrato longo ficou lento ao filtrar. | A página controla o carregamento. Dois avanços de rolagem exibiram lotes sucessivos. Limpar a busca restaurou o grupo e limpar filtros restaurou o total. |
| Notícias | Somente minha carteira | A busca dividia espaço com o botão em largura estreita. | Campo e botão em linhas próprias no celular. Remover a consulta preservou a cobertura da carteira. |
| Calendário | Somente minha carteira | A aba ativa sumia à direita e o texto de ajuda competia com a opção. | Abas em duas linhas em 390 dp. Ajuda em linha própria, acima do divisor. Limpar filtros removeu a restrição de carteira. |

A falha observada no Extrato grafite foi reproduzida em teste de widget nos dois temas. A seção abaixo registra o diagnóstico e a regressão. No celular, o crescimento contínuo da lista foi tratado separadamente. O teste de regressão em `cnt_pagination_test.dart` cobre a espera por rolagem, a entrada do segundo lote e o reinício ao filtrar. A rodada final de mobile ocorreu depois dessa correção, que só afeta o modo de carregamento progressivo.

Os 97 testes Flutter são evidência adicional. Não houve ensaio em aparelhos físicos, teclado virtual ou leitor de tela, nem publicação de versão.

## Limpeza rápida da consulta

Quando a página estava rolada, a lista de 47 movimentações encolhia para o estado vazio. O limite de rolagem recuava e deslocava o centro de Limpar busca de 188 para 714 dp no desktop. No celular, a rolagem automática ao focar o campo também podia consumir o toque. A região de busca conserva a altura visível anterior enquanto há consulta, limitada à altura da janela de rolagem. Ao limpar, libera essa reserva. O campo mantém 20 dp de proteção inferior para o teclado.

Em 390 e 1200 dp, Papel quente e Grafite, digitar XYZ404. Na primeira tentativa tocar em 80 ms e verificar após o debounce de 300 ms. Na segunda, registrar o alvo aos 285 ms e tocar nessa posição aos 315 ms, com o estado vazio renderizado. Aceitar deslocamento inferior a 1 dp, campo vazio, botão removido e contagem anterior restaurada sem perder o filtro aplicado.

A página de Extrato usa o cubit com dados controlados. Os pilotos exercitam os componentes de Explorar Ativos, Meus Ativos, Proventos e Extrato, Notícias e Calendário com filtros ativos. Explorar, Notícias e Calendário compartilham a proteção para páginas com rolagem externa. Meus Ativos tem rolagem separada. A reprodução original foi no Extrato. Os testes de componente das demais áreas não simulam todas as posições da página autenticada.

## Skeletons oficiais

No Widgetbook, abrir **07 Feedback → Skeletons** e alternar **Carregando** e **Conteúdo**. O componente CntAreaSkeleton é compartilhado com a aplicação. A amostra de conteúdo é fictícia.

| Superfície | Estrutura |
| --- | --- |
| Explorar Ativos | Símbolo, ticker, setor, preço, indicadores e ações. No celular os indicadores passam à segunda linha. |
| Meus Ativos | Identificação, classe, quantidade, saldo e variação. |
| Proventos e Extrato | Símbolo, operação, data e valor alinhado à direita na linha de movimentação. |
| Notícias | Duas linhas de título com comprimentos diferentes e metadados menores. |
| Calendário | Dia destacado, ativo, tipo de evento e horário. |

Usar somente na primeira carga. Preservar título, busca e filtros operáveis. Em atualização, manter resultados e usar o indicador de atualização. Em erro ou lista vazia, encerrar a animação e mostrar o estado correspondente. O pulso é sincronizado, com opacidade entre 54% e 100% e 1,2 s por sentido. Oferecer pausa, respeitar redução de movimento e expor um único anúncio de carregamento por seção. O pulso para após dois ciclos. Na homologação, comparar com dados reais, títulos longos e texto ampliado.

## V10 — integridade dos indicadores (23/12/2026)

A fase 1 preserva o piloto existente e corrige o DTO de perfil para distinguir preço ausente de zero explícito, conservando P/L negativo e P/VP zero. A hidratação deixa de substituir ausência por zero. O formatador comum e a ordenação estável com ausências no fim permanecem cobertos pelas fixtures de Explorar e Widgetbook nos dois temas, em 390/1200 dp e texto ampliado em 320 dp. Não houve troca de skeleton nem homologação autenticada desta revisão. [Evidência da fase 1](../2026-12-29-ux-phase-1-transaction-integrity/evidencias.md).

## Fase 2 — revisão do catálogo (2026-12-23)

No Widgetbook, **Design System financeiro** reúne Seleção, foco e botões; Densidade compacta; Formulário e feedback; Valores financeiros e privacidade; e Valores protegidos. As amostras usam os primitivos Cnt de produção e fixtures locais. Os addons incluem 320, 360, 390, 432, 679/680, 768, 1039/1040, 1200 e 1440 dp; as quatro paletas; escala de 100 a 200% com passo de 5%. Consulte os resultados em [evidências da fase 2](../2026-12-23-ux-phase-2-design-system/evidence.md).

As cinco variantes estão integradas. [Comparar as quatro configurações por superfície](http://127.0.0.1:51937/revisao/index.html#34). [Rodada autenticada dos 20 cenários](../2026-12-23-ux-phase-2-design-system/homologacao.md). As transições foram reproduzidas em 20 casos de teste com falhas e atraso controlados.

## Consolidação da fase 2

[Revisão dos oito grupos e roteiro dos doze gráficos](../2026-12-23-ux-phase-2-design-system/carbon.md). Nos gráficos cartesianos, conferir seleção por ponto, lista de dados e ampliação em séries longas. A matriz usa dados de demonstração.

## Início da fase 3

[Visão Geral e limites do histórico](../2026-12-29-ux-phase-3-core-journeys/visao-geral.md). A tela continua disponível quando o histórico não permite formar uma curva. A matriz do Widgetbook mantém exemplos sintéticos identificados.

## Aceite das jornadas · fase 3

[Registro técnico e critérios pendentes](../2026-12-29-ux-phase-3-core-journeys/aceite-fase-3.md) · [contratos para a segunda etapa](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-consolidada.md).

Na revisão do piloto, repetir a busca com filtro, abrir o Raio-X, voltar e conferir texto e posição da lista. Distinguir essa navegação local da busca de comandos entre carteira e mercado. Em dispositivos estreitos, conferir giro da tela, erro e nova tentativa antes de concluir o fluxo. A rodada com participantes continua aberta.

### Primeiro registro e busca transversal

[Conferência de 3.2 e 3.4](../2026-12-29-ux-phase-3-core-journeys/primeiro-registro-e-busca.md). O catálogo aberto pela busca usa uma instância própria. A posição abre sobre a origem. Repetir com um código fora do filtro local, cancelar a inclusão e conferir que o histórico continua com a mesma contagem. Para uma posição nova, conferir uma única tentativa, retorno automático e leitura após recarga.

## Fase 4 · Descoberta e retorno

No celular, abrir Mais, localizar Conta, mudar o tema, ampliar para 200% e recarregar. Conferir as duas preferências e o fechamento após rolar. No desktop, filtrar Notícias, rolar, abrir a busca por teclado e cancelar. Buscar “calendario”, abrir o detalhe de um evento, fechar e voltar. Conferir o mesmo item, filtro e posição. Repetir com os dois temas e pesquisar IR e Administração por perfil. Restaurar as preferências iniciais.

Consultar [matriz e pendências](../2026-12-29-ux-phase-4-navigation/homologacao.md). A hierarquia atual continua até a rodada com participantes.

## Fase 5 · Privacidade, teclado e recuperação

Usar [roteiro por tarefa](../2026-12-29-ux-phase-5-accessibility-quality/roteiro.md) e [evidências](../2026-12-29-ux-phase-5-accessibility-quality/homologacao.md). Verificar a diferença entre preço público e valor da posição na árvore de acessibilidade. Abrir busca, percorrer campo e Fechar nos dois sentidos, sair com Escape e reabrir. Testar retorno de Arquivos e Lançamento antes de salvar. Simular uma gravação pendente e conferir que Escape não libera outra tentativa. Repetir com 360 e 1440 dp além da matriz principal e com redução de movimento.
