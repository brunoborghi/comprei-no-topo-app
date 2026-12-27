# Comprei no Topo · Auditoria de UX do Flutter

> Registro da auditoria inicial. Consulte as [mudanças P1](ux-p1-flutter.md) e as [mudanças P2](ux-p2-flutter.md) para o estado atualizado.
24 de dezembro de 2026 · Desktop e celular

**Primeira entrega recomendada — tornar a carteira conferível.** Hoje, quem vê “Avaliação parcial” recebe a orientação de conferir o Raio-X e precisa descobrir por conta própria quais posições abrir. O sistema já identifica lacunas. Transformar esse aviso em uma lista acionável e impedir valores involuntários no lançamento traz mais segurança à rotina de acompanhamento.

## Evidência e limites

- Percorri os dez destinos do [roteador](../lib/app/router/app_router.dart) no [Flutter Web publicado](https://compreinotopo.borghi.dev.br/), em uma aba autenticada do Chrome, no tema claro. Usei 1366 × 844 e 390 × 844 na mesma sessão. Observei a entrada e a hierarquia inicial de cada destino. A transição de largura preservou FIRE. Validei Mais sobre Mercado → Risco e abri o lançamento a partir de Explorar. Fechei sem salvar. Restaurei a máscara e as dimensões. Não armazenei imagens da carteira.
- Observei a entrada Google em grafite na build local ux-web em ambas as larguras. Cruzei a interface com a base local 08287a9. Não verifiquei a equivalência binária da publicação. Alguns pedidos de captura expiraram e foram repetidos. Isso não mede a latência do produto.
- [Inventário mobile e jornadas complementares](auditoria-ux-mobile-2026-12-24.md) e [componentes, estados e testes do Widgetbook](auditoria-widgetbook-2026-12-24.md) detalham a revisão de código. As propostas e hipóteses abaixo ainda precisam de teste de usabilidade. P1 indica risco de registro ou interpretação incorreta, P2 indica esforço recorrente e P3 indica acabamento.
- Cobertura visual de entrada das rotas não equivale a homologação de todas as abas, modais e estados. Faltam Android e iOS físicos, leitores de tela, uso prolongado por teclado, repetição integral em grafite, perfis sem acesso e testes de escrita em ambiente isolado. Nenhuma importação, venda, exclusão ou alteração administrativa real. Não foi auditada a exatidão dos cálculos.

## Matriz visual · observações na publicação e propostas por canal

Cada linha registra a abertura nas duas larguras. As colunas finais descrevem mudanças a testar. A análise de login se refere à build local.

| Entrada | O que apareceu | Desktop · análise e comparação | Celular · consulta e ação |
|---|---|---|---|
| Login | Marca e proposta à esquerda no desktop. Ação Google antes da marca no celular. | Manter duas colunas e explicar a conta autorizada junto ao botão. | Identificar o app acima do botão. Deixar detalhes de recursos abaixo. |
| Visão Geral | Aviso genérico acima dos indicadores. Com máscara, Retorno % selecionado e histórico insuficiente. | Abrir posições pendentes ao lado do resumo. Destacar o intervalo elegível antes de apresentar o gráfico vazio. | Mostrar “Patrimônio parcial” com ação “Ver pendências” e hora da cotação. Evitar que o aviso ocupe o espaço do resumo. |
| Meus Ativos | Saldo da seleção, Por Classe e Lista, busca e filtros antes da lista. | Fixar cabeçalhos e manter seleção ao abrir Raio-X. Oferecer filtro de dados ausentes. | Exibir filtros aplicados em uma linha e reabrir na posição anterior após o detalhe. |
| Proventos e Extrato | Aviso de cobertura e abas Análise, Extrato, Mapa anual. No telefone aparece “Registrar aporte / provento”. | Vincular mês e pagador às linhas do extrato no mesmo período. Diferenciar período recebido e projetado. | Mostrar próxima entrada e recebimentos do mês separadamente. Selecionar o tipo antes de abrir o formulário. |
| Risco e Metas | Quatro abas e links “Voltar para” com três destinos. Concentração e HHI visíveis sob máscara no desktop. | Manter comparação lado a lado. Explicar valores indisponíveis junto à métrica. | Uma exposição por vez e detalhe das posições que a compõem. Voltar à origem real. |
| Mercado ao Vivo | Índices com traços na entrada desktop. No celular, papel, origem, horários, fechamento, cotação e ações acima do gráfico. | Diferenciar carga de falta de cotação por índice. Preservar série e zoom no detalhe. | Identificar preço e referência temporal na mesma linha. Manter o menu utilizável sobre o gráfico como observado. |
| Notícias | As cinco abas ficam em uma fileira no desktop e duas no celular. “Cobertura parcial” acompanha os resultados. | Expor Agenda na busca global e ao lado dos ativos. Conservar filtros por fonte. | Usar nomes curtos e testar “Notícias e agenda” em Mais. Oferecer data e fonte antes do resumo. |
| Explorar Ativos | Duas linhas de abas móveis. “Ativos encontrados” aparece antes do aviso de resultados parciais e da ordenação. | Manter comparação visível e alinhar métricas por unidade, moeda e data. | Dizer “N ativos carregados”. Colocar “Carregar mais” após os resultados e fixar a seleção para comparar. |
| Simulador FIRE | Aviso sobre valores reais e cenário temporário. No celular, dois prazos ocultos mostram R$. | Comparar cenário base e alternativo com premissas e diferenças alinhadas. | Manter um cenário por vez e resumo da alteração. Trocar a máscara monetária do prazo por “Prazo oculto”. |
| Imposto de Renda | Título e links de retorno repetem o padrão de Planejamento. Exercício, ano-calendário e ressalva aparecem no celular. | Reunir divergências e informe em colunas pareadas. Deixar arquivo técnico em opções avançadas. | “Rendimentos de 2025 · exercício 2026” para o exemplo observado. Conferir uma pendência por vez e permitir retomar. |
| Administração | Aviso de alcance coletivo. Status, escopo e perfil em blocos que empilham no celular. | Separar diagnóstico, histórico e alterações. Repetir alcance na confirmação. | Resumir os três estados em uma lista compacta. Mostrar diagnóstico antes das ações de escrita. |

## Três jornadas prioritárias e critérios de aceite

### 1 · P1 · Entender quanto do patrimônio está avaliado

O [resumo](../lib/features/portfolio/presentation/pages/portfolio_overview_page.dart#L175) consulta hasPricingGap e mostra uma mensagem sem ação. Proposta de texto “Faltam dados para avaliar parte da carteira. Ver posições afetadas”. Exibir contagem apenas se o conjunto for conhecido. Distinguir preço, taxa e câmbio quando a fonte indicar o motivo. Um horário de atualização não comprova cobertura completa.

**Fluxo** — Resumo → lista filtrada → Raio-X → voltar à seleção. No desktop usar painel lateral e seleção persistente. No celular usar detalhe em tela cheia com volta para a mesma linha. Se nenhuma posição tiver lacuna, omitir a ação. Se a leitura falhar, explicar o uso da última posição disponível. Testar com zero, uma e várias lacunas, com máscara e após atualização. A lista deve conter exatamente os itens sinalizados.

### 2 · P1 · Registrar apenas o que a pessoa informou

No celular, Explorar → + → Compra abriu com 10 unidades. Os atalhos rápidos repetem essa opção. A [implementação](../lib/features/assets/presentation/widgets/quick_composer_sheet.dart#L162) também inicializa taxa e instituição para produtos específicos. A ocorrência de gravação incorreta não foi testada. No mesmo arquivo, “Confirmar venda real” pode ser entendido como envio de ordem.

**Fluxo** — Tipo → dados → revisão → registrar no extrato. Começar sem quantidade, manter atalhos como escolha explícita e restaurar apenas o rascunho correspondente. Mostrar instituição editável para o produto aplicável. Desktop com resumo lateral e sequência de Tab. Celular com teclado numérico e total visível acima dele. Texto de revisão “Registrar venda no extrato” e “Este registro atualiza sua carteira. Nenhuma ordem será enviada à corretora.” Testar em ambiente isolado que cancelar não gera evento, trocar de produto não carrega dados do anterior e duplo toque não duplica o lançamento.

### 3 · P1 · Conciliar renda e distinguir ausência de zero

No [detalhe mensal](../lib/features/dividends/presentation/pages/dividends_ledger_page.dart#L2044), o sinal do total define o status. O [Widgetbook](auditoria-widgetbook-2026-12-24.md) agora reproduz a ambiguidade com dados fictícios. Antes de substituir o rótulo, separar o estado da consulta da existência de eventos.

| Situação a testar | Texto proposto | Ação |
|---|---|---|
| Fonte incompleta | Cobertura parcial | Ver o que falta |
| Consulta completa sem eventos | Sem lançamentos neste mês | Alterar período |
| Eventos com soma zero | Saldo líquido de R$ 0,00 | Ver lançamentos |
| Total negativo | Saldo líquido negativo | Ver composição |
| Evento futuro | Previsto | Ver data prevista |

Manter o corte por data de pagamento no caminho Mapa → mês → Extrato. No desktop comparar linhas e total simultaneamente. No celular abrir a lista do mês e preservar o ano na volta. Com máscara, não revelar montantes em texto, leitor de tela ou dica. Confirmar a regra para valores relativos antes de ocultar métricas de risco.

## Arquitetura da informação, design e escrita

**Preservar** a estrutura do [menu](../lib/core/navigation/app_destination.dart), as cores de marca, a tipografia tabular e o acesso direto a Proventos na barra inferior. A prioridade é conectar tarefas que já existem. Evitar acrescentar uma décima primeira página para pendências.

- **Desktop** — Carteira concentra resumo, posições, renda e risco. Mercado e Notícias reúne consulta, agenda e comparação. Planejamento mantém simulação e IR. Administração fica isolada por perfil. Manter Ctrl+K e a ação principal no cabeçalho. Dar ao painel lateral foco inicial, saída por Esc e retorno ao elemento que o abriu. Usar o espaço horizontal para comparar períodos e reconciliar valores. Evitar repetir o menu em links “Voltar para” que levam a destinos arbitrários.
- **Celular** — Início, Ativos, Proventos, Mercado e Mais. Em Mais, separar consulta, planejamento e conta. Manter o título da rota ao navegar pelas seções secundárias. Oferecer acesso ao extrato pela busca e pela renda. Priorizar a próxima tarefa no primeiro bloco e reservar explicações extensas para detalhes. Comparar por métrica em uma lista curta. Evitar comprimir uma tabela inteira.
- **P2 · Privacidade e unidades** — O [FIRE](../lib/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart#L645) usa a [máscara em reais](../lib/core/widgets/cnt_primitives.dart#L620) em durações. Definir variantes para dinheiro, prazo, percentual e quantidade, inclusive na fala. Em [Risco](../lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart#L643) a concentração continua visível. Esclarecer se o olho protege apenas saldos ou também composição e proporções. Não classificar como vazamento sem definir o escopo.
- **P2 · Estado do dado** — O [roteador](../lib/app/router/app_router.dart#L97) usa autenticação para indicar sincronização. Usar “Conta conectada” para a identidade, “Salvando…” para a operação e “Salvo” somente após confirmação. Exibir “Cotação de [data e hora]” junto ao preço e “Último fechamento” junto à referência da série.
- **P3 · Vocabulário** — Substituir “Buscador (Screener)” por “Buscar”, “Voltar para” por “Atalhos” quando houver vários destinos e “YoC vs DY” por “Rendimento sobre custo e cotação” no texto introdutório. Manter siglas reconhecíveis acompanhadas de explicação acessível. Trocar “Atenção” por títulos que descrevam a consequência, como “Patrimônio parcial”.

## Referência IBM Carbon e contrato de componentes

Usar o Carbon para comportamento e anatomia, mantendo os tokens Flutter. Para cada mudança proposta, entregar o caso no Widgetbook junto com a implementação e o teste de interação.

| Referência IBM | Aplicação proposta | Caso de aceite no Widgetbook |
|---|---|---|
| [Notificações](https://www.carbondesignsystem.com/building-blocks/core/components/notification/guidelines) | Aviso contextual ao lado do resumo, com ação visível e consequência específica. | Parcial, falha com leitura anterior, nova tentativa e sucesso. Verificar anúncio sem repetição. |
| [Tabelas de dados](https://www.carbondesignsystem.com/building-blocks/core/components/data-table/guidelines) | Busca, filtro e ações na barra da tabela. No telefone, folha de filtros com resumo ativo. | Ordenar números, limpar busca, voltar do detalhe e distinguir consulta vazia de carteira vazia. |
| [Entrada numérica](https://www.carbondesignsystem.com/building-blocks/core/components/number-input/guidelines) | Unidade junto ao valor e ajuste explícito de quantidade. Para dinheiro, preservar formatação local. | Campo vazio, vírgula decimal, quantidade inválida, rascunho, teclado e revisão. |
| [Seleção de datas](https://www.carbondesignsystem.com/building-blocks/core/components/date-picker/guidelines) | Intervalo do histórico com digitação brasileira e calendário. Converter o formato apenas no envio. | Data impossível, fim anterior ao início, limpeza e retorno com intervalo preservado. |

## Sequência recomendada

1. **Confiança** — Resolver quantidade e instituição iniciais, revisão de venda, classificação mensal e máscara de prazo. Em teste com massa fictícia, exigir que cada participante identifique o efeito da ação e diferencie ausência, zero e valor negativo.
2. **Acompanhamento** — Prototipar primeiro Resumo → pendências → posição e Mapa → Extrato. Medir conclusão sem ajuda, tempo para identificar a pendência certa, retornos ao menu e perda de filtros em cada canal. Comparar com a versão atual usando os mesmos cenários.
3. **Análise** — Validar a comparação de ativos e cenários, a agenda e a conferência fiscal. Medir se a pessoa identifica a data, a unidade e o escopo do valor. Incluir contraste, foco, toque, texto a 200%, leitor de tela e privacidade. Nenhuma métrica de usuário foi coletada nesta auditoria.

## Verificação técnica desta rodada

- flutter analyze --no-pub concluiu sem apontamentos.
- flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded terminou em 1 min 33 s com **1.566 aprovações, duas omissões condicionais e nenhuma falha**. Os casos de stage23_acceptance_test.dart dependem de ACCEPTANCE_BACKUP e ACCEPTANCE_23. Os totais focais dos anexos já estão incluídos.
- A matriz ampliada percorreu os 42 exemplos dos oito primeiros grupos em 320, 360, 390, 679, 680, 1039, 1040, 1200 e 1440 px nos dois temas. O grupo de filtros tem testes separados. Renderização automatizada não mede compreensão nem aprova a estética de cada tela.
