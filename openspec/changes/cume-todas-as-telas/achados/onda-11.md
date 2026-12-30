# Achados da onda 11, Independência financeira

## Para a onda 15 (moldura)

- **V-05:** o nome na navegação e na moldura ainda é "Simulador FIRE" (`AppDestination.fire`). Dentro do app a tela não repete mais o título da moldura (EX-21), então até a onda 15 entrar só se lê "Simulador FIRE". Fora da moldura, a tela mostra "Independência financeira".
- Testes que esperam o nome antigo: `privacy_mask_text_and_shell_test.dart`, `shell_command_keyboard_test.dart` e `cnt_terms_test.dart`.

## Para um PR de fundamentos

- **`CntFireProjectionChart` com `isMasked`** cobre os valores, mas escreve o ano da chegada e desenha a linha da meta. O ano da chegada é o prazo, que continua coberto (`pendencias.md`). A tela usa `CntChartFrame` sem a meta e sem a chegada quando os valores estão ocultos. Com a correção no componente, `_MaskedProjection` sai da tela.
- **`CntSliderField` com valores ocultos:** não há variante. A tela tem `_MaskedSlider`, com a alça no começo. Se outra área precisar, vira parâmetro do componente.
- **`CntChartFrame` e V-09:** o padrão de `missing` continua "N/D".

## Medidas usadas, nenhuma nova

- Cartões do Magic Number: mínimo de 320 (`CntPageScaffold.asideMin`, igual ao cartão mais estreito de antes) e até quatro colunas (`padroes.md` 1.1).
- Resultado ao lado da renda: 720 por bloco (`CntChartTheme.wideWidth`, o limiar de M-12).
- Indicadores: `CntStatStrip.itemMax` (G-02).

## Em aberto

- **Hora do dado antigo:** o aviso de falha não diz de quando é a carteira. `PortfolioView` só informa a hora das cotações, que não é a da leitura da carteira.
- **Cálculo no `build`:** a projeção e o Magic Number continuam calculados ali. O desenho deixa isso fora desta mudança.
- **Ocultar valores na largura intermediária:** os títulos dos blocos não mudam de lugar em 390 e 1440. Dentro da projeção, a legenda perde "Meta" e pode ocupar uma linha a menos.
- **Textos para o responsável conferir:** "Mostre os valores para editar", "Por mês, no cenário base", as linhas de "Premissas do cálculo" e a frase do aviso sem conexão.
- Não conferido: aparelho real e leitor de tela.
