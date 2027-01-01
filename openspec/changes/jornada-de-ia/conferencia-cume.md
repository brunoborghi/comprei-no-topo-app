# Conferência do Cume

Lista de [design.md](design.md), seção 14.

## Parada 1, fim da onda 1

**Aprovação do titular:** dada em 01/01/2027. As ondas 2 a 9 podem começar depois que o PR desta onda entrar na `main`.

| Data | Decisão | Desvios apontados |
| :--- | :--- | :--- |
| 01/01/2027 | Visual aprovado | Nenhum |

Conferência feita em 01/01/2027 por quem executou a onda. Para percorrer o catálogo, rode `flutter run -d chrome -t widgetbook/main.dart` e abra **Telas**. As histórias são as oito da tabela de capturas. Largura, tema e valores ocultos se trocam em **Addons**.

### Lista

| # | Item | Situação | Nota e captura |
| :--- | :--- | :--- | :--- |
| 1 | Primeira dobra na ordem: aviso, abas, frase de abertura, valor principal, indicadores, caminhos, filtros, gráfico ou lista | Conforme, com uma diferença | As abas vêm antes do aviso, porque ficam na moldura da página, como na Travessia. O resto segue a ordem. [Achados, dado antigo](conferencia/bussola-achados-1440-escuro.webp) |
| 2 | Um só elemento violeta cheio por dobra | Conforme, depois de corrigir | "Escrever agora" era um segundo botão cheio, ao lado de "Registrar". Agora é secundário. [Carta, ainda não escrita](conferencia/bussola-carta-390-claro.webp) |
| 3 | Bricolage só no valor principal e nos títulos a partir de 16 px; IBM Plex Sans tabular no restante | Conforme | Estilos só de `context.cntText`. [E se](conferencia/bussola-e-se-1440-claro.webp) |
| 4 | Cartões flat com borda de 1 px, sem sombra | Conforme | [Achados](conferencia/bussola-achados-1440-claro.webp) |
| 5 | Cantos superelípticos de 10 a 24 por `CntRadius`; selo, barra e pílula circulares | Conforme | Nenhum raio escrito à mão: `literals_check` em zero. [Espelho](conferencia/bussola-espelho-390-claro.webp) |
| 6 | Ícones Lucide. Nenhum widget Material genérico | Conforme | `material_check` sem aumento. Explorar ativos passou a usar o telescópio, porque a bússola agora é desta página. |
| 7 | Conteúdo de margem a margem; `CntFlowGrid`; indicadores até 392; prosa até 680 | Conforme, depois de corrigir | O aviso de dado antigo do Espelho passava de 680 com o texto ampliado. O texto foi encurtado. [Achados](conferencia/bussola-achados-2560-escuro.webp) |
| 8 | Nível e situação com glifo ou texto além da cor. Ganho e perda com sinal | Conforme | [As quatro situações da tese](conferencia/tese-390-claro.webp) |
| 9 | Máscara em cartão, gráfico, dica, acessibilidade e transição | Conforme no que esta onda desenha | Cartão, gráfico, texto da IA e acessibilidade conferidos. A dica e a transição vêm dos componentes existentes e serão vistas no app na Parada 2. [Valores ocultos](conferencia/bussola-e-se-390-escuro.webp) |
| 10 | Rótulos com o termo de `CntTerm`; títulos em substantivo curto | Conforme, depois de corrigir | "IBOV" na pergunta virou "Ibovespa". As perguntas são títulos em forma de pergunta, por desenho. |
| 11 | Carregando, vazio e erro por região, com ação | Conforme, com duas exceções | "Esta aba ainda não está disponível" e "Histórico curto para ler padrões" (com menos de 12 compras) não têm ação, porque não há o que fazer ali. "Tentar de novo" trocou a seta de avanço pelo ícone de atualizar. [Estados do Espelho](conferencia/bussola-espelho-1440-claro.webp) |
| 12 | Foco visível, ordem de teclado, alvos de toque e contraste AA nos dois temas | Conforme, depois de corrigir | O motivo de uma pergunta sem resposta ficava apagado junto com o item. Agora tem o contraste de texto secundário. Alvos de 44 px e contraste medidos em todos os estados, a 390 px, nos dois temas. Foco e ordem por Tab vistos no navegador, na aba Achados. Leitor de tela fica para a Parada 2. [Perguntas sem resposta](conferencia/bussola-perguntas-1440-escuro.webp) |
| 13 | Texto da IA sempre rotulado, e distinguível do texto calculado | Conforme | "Gerado por IA" e fio violeta em todos os textos. [Último balanço](conferencia/ultimo-balanco-390-claro.webp) |

Outros dois desvios corrigidos nesta onda: o título da pergunta aparecia duas vezes no celular, e o Espelho sem compras dizia "0 compras".

### Capturas

Cada prancha reúne todos os estados da história, com o nome de cada um. As de 1440 e 2560 estão reduzidas.

| História | 390 | 1440 | 2560 |
| :--- | :--- | :--- | :--- |
| Bússola · Achados | [claro](conferencia/bussola-achados-390-claro.webp) · [escuro](conferencia/bussola-achados-390-escuro.webp) | [claro](conferencia/bussola-achados-1440-claro.webp) · [escuro](conferencia/bussola-achados-1440-escuro.webp) | [claro](conferencia/bussola-achados-2560-claro.webp) · [escuro](conferencia/bussola-achados-2560-escuro.webp) |
| Bússola · Carta | [claro](conferencia/bussola-carta-390-claro.webp) · [escuro](conferencia/bussola-carta-390-escuro.webp) | [claro](conferencia/bussola-carta-1440-claro.webp) · [escuro](conferencia/bussola-carta-1440-escuro.webp) | [claro](conferencia/bussola-carta-2560-claro.webp) · [escuro](conferencia/bussola-carta-2560-escuro.webp) |
| Bússola · Perguntas | [claro](conferencia/bussola-perguntas-390-claro.webp) · [escuro](conferencia/bussola-perguntas-390-escuro.webp) | [claro](conferencia/bussola-perguntas-1440-claro.webp) · [escuro](conferencia/bussola-perguntas-1440-escuro.webp) | [claro](conferencia/bussola-perguntas-2560-claro.webp) · [escuro](conferencia/bussola-perguntas-2560-escuro.webp) |
| Bússola · Espelho | [claro](conferencia/bussola-espelho-390-claro.webp) · [escuro](conferencia/bussola-espelho-390-escuro.webp) | [claro](conferencia/bussola-espelho-1440-claro.webp) · [escuro](conferencia/bussola-espelho-1440-escuro.webp) | [claro](conferencia/bussola-espelho-2560-claro.webp) · [escuro](conferencia/bussola-espelho-2560-escuro.webp) |
| Bússola · E se | [claro](conferencia/bussola-e-se-390-claro.webp) · [escuro](conferencia/bussola-e-se-390-escuro.webp) | [claro](conferencia/bussola-e-se-1440-claro.webp) · [escuro](conferencia/bussola-e-se-1440-escuro.webp) | [claro](conferencia/bussola-e-se-2560-claro.webp) · [escuro](conferencia/bussola-e-se-2560-escuro.webp) |
| Antes de comprar | [claro](conferencia/antes-de-comprar-390-claro.webp) · [escuro](conferencia/antes-de-comprar-390-escuro.webp) | [claro](conferencia/antes-de-comprar-1440-claro.webp) · [escuro](conferencia/antes-de-comprar-1440-escuro.webp) | [claro](conferencia/antes-de-comprar-2560-claro.webp) · [escuro](conferencia/antes-de-comprar-2560-escuro.webp) |
| Raio-X: tese | [claro](conferencia/tese-390-claro.webp) · [escuro](conferencia/tese-390-escuro.webp) | [claro](conferencia/tese-1440-claro.webp) · [escuro](conferencia/tese-1440-escuro.webp) | [claro](conferencia/tese-2560-claro.webp) · [escuro](conferencia/tese-2560-escuro.webp) |
| Raio-X: último balanço | [claro](conferencia/ultimo-balanco-390-claro.webp) · [escuro](conferencia/ultimo-balanco-390-escuro.webp) | [claro](conferencia/ultimo-balanco-1440-claro.webp) · [escuro](conferencia/ultimo-balanco-1440-escuro.webp) | [claro](conferencia/ultimo-balanco-2560-claro.webp) · [escuro](conferencia/ultimo-balanco-2560-escuro.webp) |

As capturas vêm de `test/widgetbook/cume_telas_capture.dart` com `CAPTURE_FULL=true`, que desenha as mesmas histórias do catálogo. No navegador foi conferida a aba Achados.

### Diferenças do plano

- As abas usam `CntUnderlineTabs`, e não `CntSegmentedTabs`: é o componente que `docs/design-system/padroes.md`, seção 1.3, pede para abas de página.
- `CntPageScaffold` não tem mais `fill`. A página usa a forma atual.
- As histórias da tese e do balanço estão em `raio_x_tese.dart`, e a do painel de compra em `registro_antes.dart`.
- `lib/app/app.dart` também mudou, para fornecer o cubit do ponto de novidade. O ponto fica apagado até a onda 3.

## Parada 2, onda 10

Ainda não feita.
