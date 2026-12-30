# Achados da onda 16, frente I (sobras de 2560)

30/12/2026. Respostas R-21 (Proventos), R-23 (Explorar e Travessia), R-24 (Meus ativos), R-25 e R-27. Medidas tiradas de captura ou de teste, com os dados do catálogo. Nenhum número novo.

**Desfeito depois:** o arranjo de Proventos voltou ao anterior (R-29, `onda-16-l.md`).

## O que mudou

| Tela | Antes, em 2560 | Agora |
|---|---|---|
| Explorar, Buscar e Fundos | Só a coluna do nome crescia: o preço ficava a cerca de 1.300 px do nome | Todas crescem juntas. Do nome curto ("PETR4 · Petrobras") ao preço são cerca de 620 px. Em 1440, imagem idêntica |
| Travessia e retrospectiva | Data na margem direita | A linha do marco para em 680, com a data no fim. Em 1440 a data vem 204 px para a esquerda. Em 1200 e abaixo, nada muda |
| Mercado | Cinco cartões de 392 e 252 px vazios | Cinco de 442, até a margem. Em 1440 e 1920, igual |
| Panorama, Focus | Título 11 px abaixo dos vizinhos | Diferença de até 1 px. A tabela sobe 38 px. A frase aparece como subtítulo em toda largura |
| Proventos por classe | Cerca de 270 px vazios embaixo | Cerca de 100 px. Vale quando a área passa de 1.560, o que inclui 1920. Em 1440, imagem idêntica |
| Meus ativos, falha | No alto, com título de seção | No meio, com título de página, em toda largura |

A escolha da onda 10 desfeita é a EX-14: acima da área de 1440, só a coluna do nome crescia, para os números ficarem juntos à direita.

## Escolhas sem decisão escrita

- **Rosca em cima da legenda.** Com a rosca ao lado, como em 480 ou mais, sobrariam cerca de 240 px. Na linha de três cards ela fica sempre em cima. O limite de 480 não mudou e segue valendo nas outras larguras.
- **Legenda até 392**, centralizada sob a rosca. É o limite de um indicador e o que a R-11 fez nas metas. Sem ele, o valor ficaria longe do nome da classe.
- **"Cinco ou mais"** vem da quantidade da faixa padrão (`MacroStripPreviewDefaults.symbols`).
- **`PortfolioReadFailure` ganhou `size`**, com o tamanho de seção como padrão. As outras telas não mudam.
- **Sem projeção no boletim**, o subtítulo do Focus não aparece: não há indicador para selecionar.

## O que ainda sobra

- **Proventos mensais.** Na linha de três, o card anual põe os controles embaixo do título, porque o card tem menos de 840, e fica mais alto que o mensal. O vazio sob o mensal foi de cerca de 60 para 115 px. O gráfico mensal também passa a mostrar um rótulo de mês sim, um não. Não mexi nesses dois cards, que estão fora do pedido. Pergunta: o card anual pode manter título e controles numa linha só quando couberem? Pede escolher a largura em que isso acontece.
- **Proventos por classe.** Restam cerca de 100 px com três classes. Com mais classes, a legenda cresce e a sobra some. Com muitas, o card passa a ser o mais alto da linha.
- **Travessia.** À direita dos marcos continua vazio, como a proposta avisava.
- **Panorama, Focus.** Embaixo dos três blocos não há mais conteúdo na aba.
- **Explorar.** Os números ficam mais longe uns dos outros: 286 px entre colunas em 2560.

## Fora desta frente

- **Título grande nas falhas de Proventos, Extrato e Risco (R-24).** Já ficam no meio, mas ainda usam o tamanho de seção. Basta passar `size: CntStateSize.page` a `PortfolioReadFailure`. Em Proventos as abas continuam à vista, então a falha não é tudo o que há na tela: falta dizer se vale ali.
- `achados/README.md`, itens 9 e 31 da seção 1: atendidos aqui. O arquivo é de outra frente.
