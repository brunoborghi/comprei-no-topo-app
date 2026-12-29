# Fase 3 · aceite das jornadas principais

**Situação** — aceite parcial. Manter a mudança aberta. Por decisão do responsável pelo produto, a fase 4 foi liberada. As quatro verificações em aberto foram [transferidas para a homologação final](../2026-12-29-ux-phase-5-accessibility-quality/tasks.md). [Checklist](tasks.md) · [Comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html#aceite-jornadas) · [Etapa 2](etapa-2-api-consolidada.md).

## Escopo e evidências

Aplicativo 1.0.0+1 do diretório de trabalho, Flutter Web local em Windows. A conferência reúne os registros anteriores por jornada e a rodada adicional abaixo. Os exemplos numéricos de testes são sintéticos. Sem identificação da conta, saldos reais ou arquivos do investidor. Os resultados de largura de navegador não comprovam teclado nativo ou pinça em aparelho.

| Critério | Evidência e decisão |
| --- | --- |
| 2.1 e 3.3 · aceitos tecnicamente | [Visão Geral](visao-geral.md) cobre lacunas, janela, atualização, unidades, soma e cancelamento. [Primeiro acesso e Meus Ativos](primeiro-acesso-e-ativos.md) cobre estados sintéticos, guia, máscara e lançamento contextual cancelado. [Explorar](explorar-ativos.md) cobre abas, detalhe, retorno, catálogo e dados faltantes. |
| 2.2 · aceito no escopo sintético | [Proventos e Extrato](proventos-extrato.md) e [arquivos](lancamentos-arquivos.md) documentam seleção mensal, detalhe, limpeza rápida, formatos, arquivo truncado, cancelamento e falha parcial. Ver o escopo de 3.2 abaixo. |
| 2.3 · telas revisadas, compreensão pendente | [Notícias e Calendário](noticias-calendario.md), [Risco e Metas](risco-metas.md), [FIRE](simulador-fire.md), [IR](imposto-de-renda.md) e [conta](conta-administracao.md) possuem matrizes próprias. Os testes funcionais não medem compreensão dos termos nem do horizonte temporal. |
| 3.5 · V01 e V02 | Comparação com os critérios dos protótipos de [V01 e V02](../2026-12-29-improve-portfolio-ux/auditoria-responsiva.md) e com o comparativo em 390 e 1440 px nos dois temas. Ver diferenças abaixo. Sinais opostos foram reproduzidos em widget, sem manipular a carteira. |
| 3.6 · V03 | O indicador lê o mesmo limite do serviço. Zero mantém trilha sem preenchimento. R$ 0,01 usa 0,0000005 da faixa. R$ 20.000,00 atinge o limite e R$ 20.000,01 excede com margem zero. A 0,001 do limite, a exibição arredondada pede conferência. Não se inferiu mudança de imposto a partir da barra. O status mensal continua calculado pelo serviço. |
| 3.8 · V07 e V08 | Risco identifica métricas disponíveis e origem das correlações. Mercado distingue ausência de zero, atualização da cotação, consulta da série e vela. Zoom por rolagem e restauração verificados na web. |
| 3.9 · V11 e V12 | FIRE separa cenário local e meta da carteira. Administração distingue impacto individual e coletivo. O teste de cancelamento abriu a confirmação de atualização global com cubit simulado, cancelou, verificou fechamento e nenhuma chamada de atualização. |

## Comparativo de regressões

| Superfície e método | Falha ou risco | Resultado esperado e conferência |
| --- | --- | --- |
| Administração · web autenticada 390 × 844 e 1200 × 900, ambos os temas | A centralização incluía o rótulo. No teste de 679 dp o campo terminava em 204 e o botão em 189,5. | Bases coincidentes no desktop. No celular a ação ocupa toda a largura com intervalo de 12 dp. Campo vazio produziu erro local e Consultar novamente. O erro de rede foi simulado nos testes, sem depender do tempo de resposta do provedor. |
| Administração · admin_dividend_reconciliation_test | Mudança de texto durante espera e falha podia deslocar a ação. | Medir início, espera e falha em 320, 360, 390, 600, 679, 680, 1039, 1040, 1200 e 1440 dp, nos dois temas. Em 1040 usar escala de texto 200%. Validar skeleton, bloqueio de repetição e recuperação. |
| Visão Geral · overview_score_kpi_test e navegador autenticado | O percentual sobre custo continuava legível após ocultar. A cor e o ícone indicavam direção. O DY ponderado e o desvio no atalho também revelavam dados. | Caso sintético de oito dígitos, +10% sobre custo, −4% acumulados, DY de 6% e nota ausente. Conferir sinais antes da máscara e ausência dos números depois, em 320, 390 e 1440 dp nos dois temas. Ícone neutro e atalho sem classe ou desvio quando oculto. |
| Proventos · portfolio_assets_dividends_depth_test | Médias e YoC separavam o recebido do anunciado. A distribuição por classe excedia a linha em 25 px a 320 dp. A coluna central aparecia mais alta no desktop. | Verificar sequência recebido, a receber, média. O estimado fica N/D e continua excluído do recebido. Ano e comparação continuam legíveis. Valor e participação podem ir para outra linha. Teste de ordem em 320, 390, 1200 e 1440 nos dois temas e de alinhamento nas duas larguras maiores. |
| Mercado · live_market_start_and_mobile_chart_test | Sem variação aparecia zero verde. Um preço de seis dígitos gerou excesso de 26 px no teste móvel. Candles quebrava e o controle de restauração cobria o RSI. | Sem preço e sem variação usam traços. Zero informado é neutro. Valores podem quebrar entre blocos. Estilo e indicadores têm linhas independentes. Botão e contador ficam fora da área de plotagem. |
| Mercado · sessão autenticada 390 × 844 e 1200 × 900, ambos os temas | A rolagem sobre a série alterava a escala sem reversão direta. | A roda sobre o gráfico mudou a janela e o apontamento identificou a vela selecionada. Restaurar escala recuperou a janela completa com preço automático. Fora da área, a página rolou. A saída do ponteiro voltou à última vela. Horas intradiárias e atualização usam horário local, candles diários usam a data UTC da série. Consulta da série não comprova horário do negócio. |
| IR e administração · testes isolados | Arredondamento visual e cancelamento de ação global | monthly_sales_band_test cobre seis limites. onda2_portfolio_api_reset_and_admin_test verifica restrições e cancelamento sem gravação. |

## Complemento de aceite · 3.2 e 3.4

[Primeiro registro e busca transversal](primeiro-registro-e-busca.md) — aceitos no escopo de engenharia. Foram combinados teste isolado de carteira inicialmente vazia e primeira inclusão de quatro posições na conta de teste autenticada. As quatro sobreviveram à nova leitura sem duplicação. Não houve reset para simular uma conta nova. Busca por carteira e por mercado preservou filtros e rolagem. A validação de bruto e líquido continua na etapa 2. Suíte atualizada com 1.373 testes aprovados.

## Pendências para decisão de aceite

1. **2.3 e 3.1 · participantes.** Executar 04–07 em 360 e 1440 px nos dois temas. Pedir para abrir a primeira posição sem ajuda, explicar os dois retornos, localizar o mês do recebimento, distinguir anunciado de recebido e explicar o horizonte FIRE. Registrar conclusão, ajuda, erro de interpretação e recuperação por participante anônimo. Anotar o termo usado espontaneamente antes de sugerir um rótulo.
2. **3.7 e 4.1 · dispositivo.** Repetir com teclado virtual real, altura curta e rotação. Em V01–V06 verificar abertura contextual, primeiro erro, foco, preservação dos campos, cancelamento e retorno à origem. Registrar a pinça no gráfico separadamente da roda do mouse. A revisão integral de acessibilidade continua na fase 5.

As dependências de backend foram retiradas da fila de correções visuais. O [mapa da etapa 2](etapa-2-api-consolidada.md) mantém o diagnóstico de fontes, as regras fiscais por produto e os demais contratos após as cinco fases.

## Fechamento técnico da rodada anterior

- Flutter Web compilado com recursos locais. A versão final foi conferida em Visão Geral e Proventos com privacidade ativada em 390 × 844 e 1440 × 900, Papel quente e Grafite sóbrio. Rebalancear deixou de exibir classe e desvio. Os cartões de cada linha alinharam topo e base. YoC e DY preservaram o símbolo percentual durante a máscara. Tema, privacidade e dimensões foram restaurados.
- Administração e Mercado foram conferidos em sessão autenticada nas dimensões registradas acima. As demais telas mantêm as evidências por jornada. Nenhuma ação global foi confirmada e nenhum lançamento real foi criado.
- `flutter test --dart-define=PHASE2_LIMITS=true --no-pub -r expanded` passou em 1.369 testes, incluindo a matriz automatizada dos oito grupos do Widgetbook. `flutter analyze --no-pub` terminou sem ocorrências. Não houve falha residual na suíte. A cobertura por componente varia e não equivale a executar todas as telas em cada largura em aparelho físico.
- Validação estrita das mudanças ux-phase-3-core-journeys e improve-portfolio-ux aprovada. Revisão do diff sem erros de espaço em branco. O item 4.1 continua aberto para a parte da matriz ainda sem evidência.
