# Proposta: Patrimônio diário (app)

## Por quê

O app só mostra o patrimônio no último dia de cada mês. Um pico ou uma queda dentro do mês não aparece em lugar nenhum. A API passou a guardar a série diária e a publicar o maior patrimônio, a queda máxima e a distância do pico. O caso que originou o pedido está na proposta da API.

## O que muda

- Gráfico de patrimônio por dia nos períodos curtos, com o alfinete no maior patrimônio.
- Maior patrimônio, distância do pico e queda máxima, quando a API os publica.
- Dia estimado aparece no gráfico, com a marca de estimativa.

## O que não muda

- `Tudo` continua mensal, e o gráfico mensal é o que aparece quando a série falta.
- O app não calcula pico, queda nem saldo do dia: mostra o que a API declara.

## Dependências

- `patrimonio-diario` em `comprei-no-topo-api`, publicada.

## Riscos

- **Dia estimado lido como medido.** Por isso o traço de estimativa e o selo nos indicadores.
- **Série de outra revisão.** A série só vale para a revisão da carteira que está na tela.
