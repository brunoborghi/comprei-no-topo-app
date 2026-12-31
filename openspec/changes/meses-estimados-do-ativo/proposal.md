# Proposta: Meses estimados do ativo (app)

## Por quê

No Raio-X, a grade mensal de um ativo ficava quase toda com "—" e o risco sem valor, porque a API só publicava os meses com provento confirmado. A API passou a publicar também os meses estimados e a usá-los no risco do ativo, na mudança de mesmo nome em `comprei-no-topo-api`.

## O que muda

- **Rentabilidade mensal:** o mês sem taxa confirmada mostra a estimada, com um ponto no canto. A leitura e o leitor de tela dizem o motivo.
- **Contas da grade:** "Meses positivos", "Pior mês", o total do ano, "Rentabilidade por período", "Queda máxima" e a faixa central da distribuição incluem os meses estimados e avisam.
- **Risco do ativo:** Volatilidade, Sharpe e Beta mostram "Estimado", e a ajuda diz quantos meses são estimados.
- **Outras telas com o mesmo número:** a coluna Volatilidade da Tabela e as amostras de Risco e metas levam a mesma marca.
- **Contrato:** captura nova da API, com `estimatedMonths`, `estimatedN`, o valor `estimated_months` e `disabled` em `sync-fundamentals`.

## O que não muda

- A rentabilidade acumulada do ativo, a da carteira e a das classes.
- O risco da carteira e das classes e a correlação.
- O mês a custo e a posição encerrada, que continuam sem taxa.

## Impacto

- Especificações: `assets-and-custom-curves` e `risk-and-cerrado`.
- Com uma API anterior, ou um relatório ainda não refeito, os campos faltam e a tela fica como antes.
- Reversão: basta desfazer a mudança no app. Não há dado gravado.
