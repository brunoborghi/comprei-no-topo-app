# Onda 16, frente A: código e contrato

## Conferência de 16.1

| Rota | Teste das seis larguras |
|---|---|
| Visão geral, Pendências | `cume_visao_geral_test.dart` |
| Meus ativos | `cume_ativos_test.dart` e, no detalhe, `cume_raio_x_test.dart` |
| Proventos, Extrato | `cume_proventos_extrato_test.dart` |
| Risco e metas | `cume_risco_test.dart` |
| Mercado | `cume_mercado_test.dart` |
| Panorama | `cume_panorama_test.dart` |
| Explorar | `cume_explorar_test.dart` |
| Independência financeira | `cume_independencia_test.dart` |
| Imposto de Renda | `cume_imposto_test.dart` |
| Travessia | `cume_travessia_test.dart` |
| Administração, página não encontrada | `cume_moldura_test.dart` |

Nenhum usa `cumePending`. Mercado, Meus ativos, Registro, Entrada e Administração rodam os mesmos 32 casos por `cumeCases`, com conferência própria no lugar de `testCume`: o motivo está escrito em cada arquivo.

Antes de o parâmetro sair, todas as chamadas de `CntPageScaffold` das telas passavam `fill: true`. Só não passavam os protótipos da Travessia em `lib/widgetbook/journey_*.dart`, que agora também ocupam a largura toda acima de 1744 px. Meus ativos, Mercado e Independência montam a própria rolagem e não usam o componente.

## Para a frente B

- `docs/design-system/tokens.md`: a linha de `contentMax` na seção de medidas e o "4.0.0" da seção 13, no título e no exemplo. O contrato está em 5.0.0.
- `docs/design-system/componentes.md`, na tabela de `CntPageScaffold`: "Largura" e "Regiões" citam `fill`, e a primeira cita `contentMax`.
- `docs/design-system/padroes.md`: o parágrafo que manda usar `CntPageScaffold(fill: true)`. O parâmetro não existe mais.

## Escolhas da 16.8

- **Texto só depois das fontes.** `font-display: block` espera 3 s e depois mostra a fonte do sistema. Em rede lenta, a assinatura trocaria de fonte à vista. Por isso a assinatura e o estado ficam invisíveis até as duas fontes carregarem. Se uma falhar, o texto aparece com o que houver. A marca anima desde o começo.
- **Corpo por largura.** Abaixo de 768 px valem os corpos de celular do tema (22 e 14), como no app.
- **Densidade compacta fora.** Nela, o `label` do app tem 1 px a menos. O pré-carregador não lê essa preferência e usa a densidade confortável.
- **Texto do estado.** É igual nos dois: "Preparando sua carteira...".
