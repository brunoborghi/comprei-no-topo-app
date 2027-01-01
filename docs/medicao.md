# Medição de produto

Identificadores da propriedade do Google Analytics 4 do Comprei no Topo. Nenhum deles é segredo. O plano está em [openspec/changes/medicao-de-produto](../openspec/changes/medicao-de-produto/proposal.md) e a regra em [.agents/rules/10-product-analytics.md](../.agents/rules/10-product-analytics.md).

| Item | Valor |
| :--- | :--- |
| Projeto Firebase | `manifest-camera-vlhpf` |
| Conta do Google Analytics | Comprei no Topo (`422357283`) |
| Propriedade | Comprei no Topo (`572221732`) |
| Fluxo Android | `16669968597` |
| Fluxo iOS | `16669968888` |
| Fluxo Web (app) | `16669917991`, `measurementId` `G-JQVST3KV22` |
| Fluxo Web "Servidor" (API) | `16669996817`, `measurementId` `G-80WH60YL08` |

A chave secreta do Measurement Protocol do fluxo "Servidor" é segredo: fica só no Secret Manager e não entra em nenhum arquivo.

## Como a propriedade está configurada

Feito em 01/01/2027, pelo roteiro de [painel.md](../openspec/changes/medicao-de-produto/painel.md), parte A.

- Fuso de São Paulo (GMT-03:00) e moeda BRL.
- Retenção de 14 meses para dados de evento e de usuário.
- Google Signals desligado. Personalização de anúncios desligada nas 307 regiões.
- Compartilhamento de dados da conta com o Google todo desligado (produtos e serviços, comparativo de mercado, suporte técnico, especialistas de contas).
- Medição aprimorada desligada nos dois fluxos Web.
- Identidade dos relatórios: Misto.
- BigQuery: vínculo com o próprio projeto (`manifest-camera-vlhpf`), local Estados Unidos, exportação diária de eventos e de dados do usuário, sem expiração. Identificadores de publicidade e exportação contínua desligados. O conjunto de dados `analytics_572221732` aparece depois da primeira exportação.
- Acesso: só o titular, além dos grupos automáticos do projeto Firebase.
