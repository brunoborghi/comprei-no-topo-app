# Achados, Onda 3 (Meus ativos e Tabela)

## Escolhas feitas aqui

- **Topo.** O saldo usa o papel `hero` (D4), fora de card. "Distância do topo", alocação e pregão são o apoio. O refluxo é de `CntFlowGrid`: 480 por bloco e 340 para o saldo, as duas medidas da prancha Ativos. Sem esses 340 o `CntAmount` abrevia o valor ("214,9 mil"). Por isso, em 1440 a "Distância do topo" fica abaixo do saldo, e ao lado dele em 1200, 1920 e 2560.
- **Uma grade para título, classe e posição (AT-05, AT-06).** "% da carteira" virou coluna própria, com 96 de largura, e saiu da segunda linha da posição. A tabela, as colunas de custo e resultado e a sobra dividida passam a exigir 96 a mais do que antes (1026, 1356 e 1626). A barra de peso da classe só aparece quando a coluna do nome tem 300 ou mais.
- **Colunas vazias na classe.** Cotação, custo e resultado em reais ficam em branco na linha da classe. A soma do custo inclui posições sem preço e a do resultado não: mostrar as duas lado a lado seria comparar bases diferentes.
- **Fundo da classe aberta.** Saiu. Com todas abertas (M-13) ele valia para todas, apagava o trilho da barra de peso e passava do canto arredondado do card no celular.
- **Rolagem (AT-13).** A lista tem uma rolagem só, a da página, em toda largura, e os títulos das colunas ficam presos. A Tabela ocupa o que sobra da janela e no mínimo 60% da altura (os 40% que o topo já podia ocupar) ou 12 linhas dela, o maior dos dois. Quando não cabe, a página rola.
- **Detalhe da posição (AT-42, D8).** O número de colunas sai de `CntStatStrip.itemMax` (392): duas em 1440, três em 1920 e 2560 (são seis ou sete campos). É medida que já existe, e não uma nova.
- **Tabela (M-02).** A linha do topo mantém o papel `hero`, para a especificação da primeira dobra valer nos dois modos.

## Fora dos arquivos da onda

- `test/support/cume_widths.dart`: `cumeProblems` só enxerga `CntCardSurface`, `CntDataGrid` e `CntMetricGrid`. A lista de Meus ativos é um sliver com o desenho de card e não conta. O teste da área usa `cumeCases`, `showCume` e `cumeProblems` com a mesma matriz de 32 casos, e confere as duas bordas pela linha da classe. Incluir `CntDataRow` na busca permitiria `testCume` direto.
- `lib/features/assets/domain/services/position_insights.dart`: o menu "Ordenar" ainda diz "Ativo e peso". Com o peso em coluna própria, "Ativo" basta. O título da coluna já mudou.
- `lib/core/widgets/cnt_allocation_bar.dart`: o esqueleto do modo `compact` desenha uma tabela de quatro linhas, bem mais alta que a legenda. A tela desenha o próprio esqueleto.
- `lib/core/widgets/cnt_offline_notice.dart` e `PortfolioReadFailure`: sem conexão e com leitura falha, os dois avisos aparecem juntos, cada um com a própria nova tentativa. Vale para toda tela com carteira.

## Limites do catálogo

- As histórias usam a página real com uma leitura que não muda. Abrir o Raio-X ou o Registro a partir delas depende de provedores que o catálogo não tem.
- `widgetbook/main.dart` ainda monta uma composição antiga chamada "Meus ativos", com dados de exemplo e sem a página. Por isso a história desta onda se chama "Meus ativos, tela". Quando a composição antiga sair, o nome pode ficar curto.
