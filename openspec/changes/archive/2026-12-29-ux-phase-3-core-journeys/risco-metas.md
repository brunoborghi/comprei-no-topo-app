# Fase 3 · Risco e Metas

Revisão da rota `/#/risco`. A navegação anterior reunia os indicadores, todos os ativos, a matriz e os cenários na mesma rolagem. A edição de metas por classe estava disponível apenas na Visão Geral. O novo desenho mantém os atalhos de volta e divide a jornada em quatro abas.

## Comparativo

| Aba | Problema observado | Revisão e critério de aceite |
|---|---|---|
| Risco | Uma pontuação derivada do Top 3 alegava baixa correlação. A matriz parecia descrever o histórico da carteira. | Mostrar o peso das três maiores posições, HHI, Sharpe, volatilidade e beta. Apresentar as cinco maiores exposições, escala relativa à maior e percentual sobre o total. Identificar os coeficientes fixos e selecionar pares de classes. |
| Metas | A rota não oferecia o editor por classe. | Compartilhar o componente de Visão Geral. Comparar posição atual e meta no gráfico e nas oito classes. Editar, normalizar, cancelar e salvar. Mostrar erro e manter o rascunho quando a gravação falha. |
| Notas por ativo | O rascunho não recalculava os pesos. O atalho de checklist produzia notas sem consultar um checklist. O salvamento repetia gravações e podia indicar sucesso após erro. | Atualizar proporções durante a edição, preservar a ordem das linhas, igualar as notas em 5 por escolha explícita, permitir desfazer e gravar o conjunto uma única vez. Somente confirmar sucesso com retorno positivo. |
| Simulações | O beta indisponível deixava todos os resultados vazios. A alta da Selic usava um choque acionário arbitrário. | Escolher o choque, ler a hipótese, conferir saldo exposto, impacto e patrimônio projetado. A barra separa saldo restante e perda. Alterações são locais e não criam lançamentos. |

## Matriz autenticada

| Flutter Web | Indicadores e matriz | Metas por classe | Notas | Simulações |
|---|---|---|---|---|
| 1440 × 900 · Papel quente | Indicadores e barras | 115%, normalizar e cancelar | Editar e cancelar | Quatro cenários |
| 1440 × 900 · Grafite | Seleção Ações BR × Tesouro | 115%, normalizar e cancelar | Editar e cancelar | Quatro cenários |
| 390 × 844 · Papel quente | FIIs × BDRs e barras | 121%, normalizar e cancelar | Alterar e cancelar | Quatro cenários e duração |
| 390 × 844 · Grafite | BDRs × FIIs e barras | 121%, normalizar e cancelar | Alterar e cancelar | Quatro cenários |

Amostra autenticada no navegador. Sem alteração de metas ou notas reais. Em todas as combinações a soma inválida bloqueou o salvamento, a normalização voltou a 100% e o cancelamento restaurou as metas. Os totais acima reproduzem os gestos da sessão, não valores obrigatórios de teste. O total de 100% no centro da rosca representa a **carteira atual**. A soma ao lado dos controles representa o **rascunho**. A abertura de uma ordem ou de um lançamento não integra o salvamento de metas.

Os testes isolados exercitam gravação de metas em repositório simulado, rejeição de soma inválida, falha e nova tentativa nas notas, troca de conta, rateio em centavos, cenários de queda e de juros. O teste de interface mantém a leitura pendente por seis segundos, verifica o skeleton oficial, simula falha e recuperação e percorre as abas nos dois temas e tamanhos. Não houve ensaio em aparelho nativo ou gravação remota de produção.

## Regras e limites

- O HHI soma os quadrados dos pesos percentuais positivos. Em uma carteira 60/40 vale 5.200. A Visão Geral e Risco usam o mesmo serviço. O gráfico de exposição apresenta até cinco posições com percentuais explícitos.
- A volatilidade é a média ponderada das volatilidades individuais anualizadas, com hipótese de 252 observações por ano. Exige pelo menos cinco preços positivos e finitos por posição financiada. Não inclui covariância. O beta fica indisponível sem série do índice. O Sharpe simplificado exige Selic e base de preços. A fórmula existente mistura retorno acumulado e referência anual e limita o resultado entre −3 e 5. Não interpretar como série histórica comparável.
- A matriz é ilustrativa. Os valores são constantes do serviço local. Tocar na célula mostra o nome completo do par e o coeficiente.
- Cada nota entre 1 e 10 determina um peso relativo à soma das notas. O novo aporte é dividido proporcionalmente ao déficit em reais após o aporte. Os centavos residuais vão aos maiores restos. Não há venda automática.
- Choques de −10%, −20% e −30% incidem sobre ações BR e EUA, FIIs, BDRs e cripto. Os demais saldos ficam constantes. Para juros, a hipótese é uma alta paralela de 2 pontos percentuais. A aproximação linear multiplica o saldo de Tesouro e renda fixa por −0,02 e pela duração modificada escolhida de 0 a 10 anos. O valor inicial de 3 anos é uma hipótese do simulador. Não há curva individual, ajuste cambial ou convexidade.
- Exemplos sintéticos de regressão com R$ 600 em ações e R$ 400 em Tesouro. Uma queda de 20% reduz o total a R$ 880. O cenário de juros com duração 3 reduz o total a R$ 976.
- O cache de notas agora inclui o proprietário. A chave antiga, sem proprietário, fica preservada e não é vinculada automaticamente. As notas legadas podem precisar de recuperação. O app ainda não hidrata essas notas do Firestore em outro dispositivo.

## Segunda etapa · API e dados

| Prioridade | Evidência | Próximo contrato e teste |
|---|---|---|
| Alta · metas | O cliente aceita soma de 100% com tolerância de 0,05 ponto percentual. O caso de uso de PUT /api/v1/portfolio/targets valida itens, arredonda e aceita um mapa sem validar a soma final. | Compartilhar precisão e regra de soma após arredondamento. Rejeitar chaves desconhecidas, soma inválida e conflitos de versão. Retornar o mapa confirmado e sua versão. Testar duas sessões simultâneas. |
| Alta · notas | Escrita em users/{uid}.cerradoNotes via Firestore e leitura local por proprietário. Não há reconciliação entre dispositivos na jornada. | Sincronizar por proprietário e identificador estável do ativo, registrar versão e momento da atualização e oferecer migração explícita do cache anterior. Confirmar gravação em outro dispositivo e tratar falha parcial. |
| Alta · risco | Preços resumidos sem calendário comum, série de benchmark ausente e Selic agregada. | Fornecer série datada de retorno total ajustado por fluxos, IBOV e taxa livre de risco para o mesmo período, cobertura, frequência e origem. Calcular Sharpe, beta e volatilidade da carteira em janela consistente. |
| Alta · correlação | Coeficientes locais por classe, inclusive para pares sem histórico. | Retornar matriz por janela, pontos em comum e instante de referência. Manter lacunas explícitas se a amostra for insuficiente. |
| Média · juros | A simulação usa a mesma duração presumida para todo o bloco de renda fixa. | Expor indexador, vencimento, duração, sensibilidade por vértice e cobertura por instrumento. Distinguir duração informada e assumida. |

Nenhuma alteração no backend. A validação com usuários sobre linguagem e horizonte de planejamento permanece sob o item 2.3.
