# Proposal: Travessia em imersão e realce das abas

## Why

- As abas de página usam o mesmo componente, mas pareciam diferentes de tela para tela. Em Proventos, por exemplo, as abas ficavam com fundo cinza. Ao trocar de aba, a árvore da página muda, o alvo perde o ponteiro sem aviso e o véu do realce ficava aceso.
- A Travessia é a página narrativa do produto, e tinha as mesmas superfícies cinza das telas de consulta.

O responsável escolheu, em 01/01/2027, a direção "Imersão", com o novo visual só no bloco principal de cada aba.

## What Changes

- `CntPressable` e `CntTapTarget` apagam o realce quando a árvore os move. Vale para todas as abas e controles do app.
- A página Travessia e o cabeçalho do app sobre ela passam a ser violeta no tema escuro e lilás no claro. A barra lateral e a barra inferior continuam neutras.
- Cada aba ganha um palco (`CntStage`), em gradiente violeta nos dois temas: o gráfico na Linha, o topo em destaque em Topos, a escada em Renda, a constância em Hábitos e o número do ano na Retrospectiva. Listas e cards de apoio continuam como cards comuns.
- Os marcos do grupo topos passam de violeta a dourado (`warning`), para se separarem do fundo. Vale onde o alfinete aparece, inclusive fora da Travessia. O glifo de cada grupo não muda.
- Em alto contraste nada disso vale: a página usa as cores do tema, e o palco é um card.

Textos, dados, ordem dos blocos, gestos e movimento não mudam.

## Impact

- **App:** `cnt_primitives.dart`, `cnt_theme.dart`, `cnt_stage.dart` (novo), `cnt_story_stage.dart`, `cnt_loading.dart`, `cnt_journey_pin.dart`, `app_shell.dart` e as abas de `features/journey`.
- **Specs:** `journey-and-milestones` e `shell-and-design-system`.
- **Contrato visual:** `design-tokens.json` ganha a chave `scope`. Nenhum valor existente muda.
- **Imagens de referência:** as histórias com alfinete de topo e com o palco mudam e precisam ser geradas no CI Linux.
- **API e dados:** nenhum.

## Medição

Sem medição nova: a entrega muda só a aparência. Não cria nem muda tela, aba, camada, ação da pessoa ou Bloc.
