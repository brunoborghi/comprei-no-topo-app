# Carregamento no Flutter

No Widgetbook, abra **07 Feedback → Carregamento por componente** para inspecionar os componentes do produto no cabeçalho de cada destino. Em **Skeletons**, alterne entre carregamento e conteúdo e pause a animação.

## Como integrar

- Mantenha a mesma árvore de cards, abas, filtros, títulos e ações. Use as mesmas regras de largura e escala de texto da visualização com dados.
- Use `CntPending` no campo ainda em leitura. Quando apenas a área de dados inteira depende da resposta, passe `loadingPlaceholder` ao `CntSectionCard`. Preserve controles e conteúdo que continuam disponíveis fora do placeholder.
- Monte o placeholder com `CntBone` dentro das mesmas colunas do conteúdo. O primeiro argumento é a fração da largura disponível e o segundo é a altura lógica. Em uma linha, delimite a largura com `Expanded`, `Flexible` ou `SizedBox`.
- Vincule cada leitura à sua própria fonte. Se houver dados anteriores da mesma consulta, mantenha-os e inclua `CntRefreshMark` enquanto a atualização estiver em andamento. Ao concluir, diferencie ausência, zero, falha e lista vazia.
- O `CntLoadingHost` reúne as leituras da superfície visível. O shell já o fornece acima do cabeçalho e os painéis adaptativos têm um host próprio. A barra de 3 px fica sobre a borda superior, sem alterar a altura do conteúdo. Preserve a área segura do dispositivo.
- Use rótulos de carregamento que identifiquem o campo. O DS respeita a preferência de redução de movimento. Indicadores de alocação e progresso de metas representam dados e permanecem nos cards.

## Verificação

Em `test/core/widgets/loading_host_test.dart`, duas respostas chegam em momentos diferentes. O card mantém posição, dimensões e identidade, e a barra desaparece após a última resposta. A matriz em `test/widgetbook/carbon_matrix_test.dart` inclui os dois temas e, com `PHASE2_LIMITS=true`, nove larguras entre 320 e 1440 px. A menor largura usa escala de texto de 200%.
