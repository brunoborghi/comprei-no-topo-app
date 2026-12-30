# Achados, onda 15b, frente B (estado da carteira)

## Como ficou

- `PortfolioView.lastReadAt` é a hora em que o app recebeu a última carteira inteira: na leitura e na resposta de uma escrita que relê a carteira. Falha não a muda, e trocar de conta a apaga. É a hora do aparelho, só em memória.
- `PortfolioReadNotice` (`lib/shared/portfolio/portfolio_read_status.dart`) junta o aviso de conexão e o de leitura falha, com a hora e uma nova tentativa. Está em Meus ativos, Proventos, Extrato e Travessia.
- Sem dado na tela, a falha traz a causa "Você está sem conexão." e o aviso do topo sai.
- `lib/features/portfolio/application/portfolio_view.dart` não estava na lista da frente. Mudou porque o contrato da carteira mora ali.

## Aberto: 15b.9 nas telas fora desta frente

A tarefa fica aberta em `tasks.md` até estas quatro telas mudarem.

Sem conexão e com leitura falha, estas telas ainda mostram dois avisos. A troca é a mesma: `PortfolioReadNotice(failed: …)` em `notice`, e sai o `CntLoadFailure` com `stale: true`. Sem dado na tela, `notice` fica vazio e o erro passa a ser `PortfolioReadFailure`.

| Tela | Arquivo | Observação |
| :--- | :--- | :--- |
| Independência | `fire_simulator_page.dart` | O aviso também está sem hora. O de conexão tem frase própria, "A simulação continua, com a última carteira carregada.", e `PortfolioReadNotice` não a aceita: falta decidir se fica a frase ou a hora |
| Risco e metas | `risk_cerrado_page_layout.dart` | A hora mostrada é a das cotações. Na falha sem dado o aviso de conexão já não aparece |
| Visão geral | `portfolio_overview_page.dart` | A hora mostrada é a das cotações. A falha sem dado ocupa a página (`CntStateSize.page`), tamanho que `PortfolioReadFailure` não aceita (VG-15) |
| Pendências | `portfolio_issues_page.dart` | Igual à Visão geral. `PortfolioReadFailure` recebe a hora das cotações |

## "Salvando…" em Produtos sem código

O teste do bloc reproduziu: a segunda falha igual não emitia estado. No app, `app.dart` limpa a mensagem depois de mostrá-la, o que na prática costumava esconder o defeito. A correção limpa a mensagem quando a gravação começa, e vale também para a recusa "Atualize a carteira e confira a operação anterior.".

## Escolhas sem decisão escrita

- **Formato da hora:** `CntFormat.dateTimeBr`, "28/12/2026 14:02", como em Risco e metas. Meus ativos usava "28/12 às 14:02". Visão geral e Pendências ainda usam essa forma.
- **Texto do aviso único:** título "Você está sem conexão" e, abaixo, "Exibindo os dados de 28/12/2026 14:02.". As duas frases já existiam. Sem hora, vale a frase padrão do aviso de conexão.
- **Catálogo:** estados novos "Dado antigo sem conexão" em Meus ativos, Tabela, Proventos, Extrato e Travessia, e "Falha sem conexão" em Proventos.
