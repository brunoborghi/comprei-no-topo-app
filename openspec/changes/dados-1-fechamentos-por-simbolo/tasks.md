# Tarefas

Ler `plano.md`, `proposal.md` e `design.md`. Regras e aceite comuns estão em `plano.md`. Um PR na API, depois um no app.

## 1. API · corte e gravação

- [ ] 1.1 Em `TwrMarketRefreshTests`, reproduzir a falha: ativo brasileiro até terça, ativo dos EUA até sexta, segunda-feira americana recuperada. Ver o teste falhar.
- [ ] 1.2 Ler o ramo `codex/cotacoes-pendencias-24` e listar no PR o que foi reaproveitado (`DailyCloseHistoryTests`, `PersistentDailyClosesTests`) e o que não vale mais. Não fazer merge dele.
- [ ] 1.3 D1.1: corte por símbolo atrás do modo. Testes: símbolo ausente da base usa o corte global; a base privada vence; Tesouro e cripto inalterados; `legacy` produz saída idêntica à de hoje.
- [ ] 1.4 D1.2: `AppendDailyClosesAsync` com um teste por linha da tabela.
- [ ] 1.5 Emulador: duas instâncias gravam dias diferentes e os dois ficam; carga repetida não cria revisão; o Tesouro sobrevive a uma gravação de outro ativo; leitura em outro processo sem rede.

## 2. API · coleta

- [ ] 2.1 D1.3: leitura diária do COTAHIST com arquivo sintético: FII, ETF, BDR com fator diferente de um (recusado), dia sem negócio, papel suspenso, troca de código, dois anos.
- [ ] 2.2 D1.3: recibo só completa com mensal e diário gravados. Teste de interrupção entre os dois.
- [ ] 2.3 D1.4: diário dos EUA. Testes: horário de verão americano, feriado só nos EUA, sexta anterior a feriado, barra do dia corrente descartada, desdobramento entre a barra e a coleta, símbolo trocado pelo provedor.
- [ ] 2.4 Medir a rotina com 60 ativos sintéticos: tempo dentro do limite de 400 s, documentos lidos e gravados, bytes do maior documento e entradas de índice. Isentar `closes` e `origins` de índice se necessário.

## 3. API · leitura e contrato

- [ ] 3.1 D1.5: leitura guardada antes do provedor, PTAX na leitura, falha do Firestore. Exemplo fixo: 10 ações a US$ 100 com taxa de 5,20 valem R$ 5.200; sem taxa, `missing_fx` e o preço em dólar continua guardado.
- [ ] 3.2 Desdobramento: 100 ações a R$ 40 viram 200 a R$ 20, saldo de R$ 4.000 constante e retorno zero.
- [ ] 3.3 D1.6: `priceCoverage` com teste dos cinco motivos e de carteira sem ativo de mercado.
- [ ] 3.4 D1.8: relatório agregado em `compare`, com teste de que nenhum símbolo sai no log.
- [ ] 3.5 Captura da API, `openapi.yaml` e `firestore-contract.json` (`origins`, `revision`, revisões e a descrição de `dailyCloses`, que hoje diz ser só do Tesouro).
- [ ] 3.6 Aceite comum da API.

## 4. App

- [ ] 4.1 D1.7: entidade e modelo, com resposta sem o campo.
- [ ] 4.2 D1.7: linha da Visão geral. Testes de um e de vários ativos em falta, e da ausência do campo.
- [ ] 4.3 D1.7: Pendências, um teste por motivo.
- [ ] 4.4 Dois temas, três larguras, valores ocultos e leitor de tela.
- [ ] 4.5 Aceite comum do app.

## 5. Depois de publicado

- [ ] 5.1 Com o pedido do titular: `compare` em produção por uma semana e contagens em `evidencias.md`, sem ativos nem saldos.
- [ ] 5.2 Anotar em `stage-2-24-integrated-closure/tasks.md` que as duas marcas de persistência se referiam ao PR 28.
