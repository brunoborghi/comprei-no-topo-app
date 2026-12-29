# Travessia 2: museu dos topos, a linha com alfinetes e a lembrança

Depende de `travessia-1-motor-e-retrospectiva` aplicada. Leia a proposta dela para as três regras de produto.

## Por quê

O nome do app é uma piada sobre comprar no topo. Hoje o Raio-X conta quantas compras foram perto da máxima, mas não conta o que aconteceu depois. A parte que dá personalidade é a travessia: quanto tempo a compra ficou abaixo do preço pago e quando o preço voltou. Isso transforma arrependimento em história.

## O que muda

1. **Travessia de cada compra perto da máxima**: em travessia, superada (com a duração) ou nunca ficou abaixo. Cálculo no domínio de Ativos, a partir das velas diárias.
2. **Nervos de aço**: marcos para quem manteve a posição durante uma queda de 20% ou mais até a recuperação, e para quem comprou durante a queda.
3. **Museu dos topos**: aba da página Travessia com todas as compras perto da máxima da carteira.
4. **A linha**: aba inicial da página Travessia, com o gráfico do patrimônio e os marcos como alfinetes, agrupados por mês e filtráveis por tipo.
5. **Raio-X**: cada compra perto da máxima mostra a situação da travessia.
6. **Lembrança na Visão geral**: uma linha, no máximo uma por visita, dispensável.
7. **Retrospectiva**: cartões de topos superados no ano e da maior travessia.

## O que não muda

Contrato HTTP, schema Firestore, tokens, a regra de "perto da máxima" (terço superior das 52 semanas anteriores), o gráfico da Visão geral (continua sem alfinetes), `showCntMoment`. Não há "anti-selo" para quem vendeu na queda: seria usar perda como pressão.

## Impacto

Uma chamada de velas por ativo com compra, feita uma vez por sessão ao abrir a Travessia (até 40 ativos, três por vez). Domínio de Ativos, funcionalidade `journey`, composição da Visão geral em `lib/app`, `DevicePreferences` (uma chave nova), `CntSummitChart` se precisar de alfinete com contagem, especificações `journey-and-milestones`, `assets-and-custom-curves` e `portfolio-overview`.
