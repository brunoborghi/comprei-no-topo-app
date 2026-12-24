# V01 · Visão Geral

Base de partida — [fase 2 arquivada](../archive/2026-12-23-ux-phase-2-design-system/homologacao.md). A revisão adicional de acessibilidade pertence à fase 5.

## Primeira entrega

O gráfico usava uma trajetória local de 18 meses ajustada ao saldo atual quando o histórico era curto. Também calculava índices de mercado por fórmulas fixas. A Visão Geral agora usa os pontos de monthlyHistory e monthlyProfitability. O contrato mensal disponível fornece carteira e CDI. Outras referências continuam no catálogo de demonstração, fora desta comparação pessoal até possuírem dados correspondentes.

O seletor usa meses de calendário e a data final comum às duas séries. Na presença de lacunas, exibe a sequência contínua mais recente disponível no intervalo. O subtítulo indica as datas efetivas, a unidade e a cobertura parcial. Com menos de dois pontos consecutivos, exibe a explicação. Leitura inválida de valor não cria ponto com zero. O cálculo de rebase permanece relativo ao primeiro mês exibido. Um denominador inválido interrompe a comparação.

A rentabilidade da carteira é identificada como estimada. Em PortfolioProfitabilityEngine.cs, a API distribui o retorno agregado entre meses anteriores segundo a evolução acumulada do CDI ou o progresso no tempo. O Flutter não tem indicação de origem por ponto para separar todas as estimativas do CDI. Não houve mudança de fórmula ou persistência no servidor.

## Regressões e continuidade

- overview_history_test.dart cobre histórico ausente, ordem, lacunas, CDI zero, janela e base inválida.
- consolidated_valuation_and_history_test.dart cobre a leitura de retornos e patrimônio ausentes em contraste com zero explícito.
- Próximo recorte de 2.1 — validar atualização e cobertura por fonte, cancelamento da edição de metas, retorno e primeiro acesso com dados sintéticos. Manter a rodada com usuários em aberto.

Verificação no navegador autenticado — alternar Patrimônio, Retorno % e 6M atualizou a unidade e os limites do intervalo. Suíte ampliada com 1.229 testes aprovados.

## Revisão autenticada de indicadores, risco e metas

| Navegador | Claro | Escuro |
| --- | --- | --- |
| 390 × 844 | Indicadores, retorno, alteração, bloqueio, normalização e cancelamento | Patrimônio, indicadores indisponíveis, alocação e simulação |
| 1440 × 900 | Resumo, comparação com CDI e janela de seis meses | Horário local, evolução mensal, risco e oito classes lado a lado em duas colunas |

As quatro configurações renderizaram resumo, histórico, saúde, soma e oito controles na sessão autenticada. A revisão usou dimensões de navegador. Não houve gravação das metas nem inclusão de dados da conta nos artefatos. A confirmação positiva do servidor permanece fora do teste manual.

O resultado sobre custo e a rentabilidade têm bases distintas. O resumo usa as cotações recebidas e o gráfico usa histórico mensal, que pode divergir após uma atualização. A tela indica ausência de série e de nota. Aportes aceitam decimal brasileiro ou ponto decimal simples. Com pesos positivos, as maiores frações recebem as unidades restantes em ordem estável. A opção de restaurar o padrão aparece com soma zero.

Foram aprovados 1.231 testes com limites de largura, incluindo rateio, separadores e recuo interno do cabeçalho. Análise estática sem ocorrências. Galeria regenerada com 39 exemplos em quatro combinações. Continuam abertos o primeiro acesso, a validação com usuários e as outras jornadas de 2.1.
