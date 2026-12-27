# Auditoria de componentes do Widgetbook · 24/12/2026

> Registro da auditoria inicial. Consulte as [mudanças P1](ux-p1-flutter.md) e as [mudanças P2](ux-p2-flutter.md) para o estado atualizado.

## Resultado

O catálogo Flutter principal tem **9 grupos, 30 componentes cadastrados e 47 exemplos**. Em Dados financeiros → Proventos por mês, os novos exemplos “Recebido e sem registro” e “Privacidade” permitem alternar a exposição dos totais. Com a máscara ativa, o mês e a situação continuam legíveis. Os dados são fictícios. A composição usa CntSectionCard, CntStatusText, CntMaskedValue e PrivacyCubit do produto. O exemplo não reproduz a gaveta inteira nem altera sua implementação.

**Ponto de atenção para o acompanhamento mensal.** Em [dividends_ledger_page.dart](../lib/features/dividends/presentation/pages/dividends_ledger_page.dart#L2044), totais menores ou iguais a zero recebem “Sem registro (N/D)”, embora o cartão abaixo exiba um valor monetário. É possível interpretar a ausência de informação como zero recebido. Antes de mudar a regra, verificar com dados de teste um mês sem lançamento, um mês com soma zero e um ajuste negativo. Mostrar “Sem lançamentos” só quando a lista estiver vazia e distinguir dados indisponíveis. Na tela estreita, verificar o rótulo longo ao lado do ticker com texto a 200%. O exemplo usa Wrap, enquanto a gaveta usa Row.

## Cobertura e decisões para a próxima rodada

| Grupo | Evidência atual no catálogo principal | Próxima validação de UX |
| --- | --- | --- |
| 01 Fundamentos | Cores, tipografia e espaço | Comparar leitura de negativos, casas decimais e subtítulos nos quatro temas. |
| 02 Ações | Seleção, abas, foco e densidade compacta | Comparar ordem de Tab no desktop e alvos de toque no celular. |
| 03 Formulários | Campos, escolhas e validação monetária | Exercitar teclado decimal, colagem em pt-BR e erro sem apagar a entrada. |
| 04 Dados financeiros | Máscara, indicadores públicos e proventos | Verificar a distinção entre valores privados, públicos e ausentes também na árvore semântica da tela completa. |
| 05 Visualização | Tabela, cartões, paginação e gráficos | Manter contexto ao alternar entre gráfico e dados, conferir leitura por toque e teclado. |
| 06 Navegação | Exemplo de navegação isolada | Priorizar a barra inferior e Mais no celular, o menu recolhido e a busca por teclado no desktop. |
| 07 Feedback | Carga, vazio, falha, consulta anterior e skeletons | Testar nova tentativa com a última consulta preservada e hora de atualização visível. |
| 08 Sobreposições | Exemplo de camadas | Verificar retorno do foco após Esc no desktop e botão Voltar com teclado aberto no celular. |
| 09 Busca e filtros | Explorar e quatro áreas de filtros | Validar manutenção dos filtros ao voltar de um detalhe e ação de limpar no estado vazio. |

[main.dart](../lib/widgetbook/main.dart) mantém um segundo catálogo sob CATALOG_LEGACY. Ele expõe nove seções em três estados, uma entrada de login e três de administração. São prévias isoladas. Uma revisão do catálogo padrão não percorre essas jornadas.

A inspeção textual de classes públicas com prefixo Cnt que herdam diretamente de StatelessWidget ou StatefulWidget em lib/core/widgets identificou 46 definições, das quais 18 sem referência nominal em lib/widgetbook/*.dart. Isso não mede cobertura de execução, pois há composições indiretas. Entre as prioridades estão CntMobileBottomBar, CntDesktopSidebar, CntTopHeader em [app_shell.dart](../lib/core/widgets/app_shell.dart), CntCommandBar e CntQueryPanel. Evitar réplicas estáticas ao incorporar esses controles. Usar rotas locais e dados fictícios, com teste de ida e volta.

## Verificação reproduzível

- flutter analyze --no-pub lib/widgetbook test/widgetbook — sem apontamentos.
- flutter test --no-pub test/widgetbook --reporter expanded — **367 testes passaram**.
- [Matriz](../test/widgetbook/carbon_matrix_test.dart) — 42 exemplos dos oito primeiros grupos × 390 e 1200 px × temas claro e escuro. A suíte de filtros é separada. Os testes de renderização detectam exceções, sem comparar imagens pixel a pixel.
- [Novos testes](../test/widgetbook/design_system_preview_test.dart) — ocultar e revelar os dois totais sem perder os estados. Alto contraste escuro em 320 px com texto a 200% e alto contraste claro em 1200 px.
- Para abrir localmente, usar `flutter run -d chrome -t lib/widgetbook/main.dart`. Acrescentar `--dart-define=CATALOG_LEGACY=true` para as seções.

A validação deste catálogo não inclui dispositivos físicos, tecnologias assistivas reais, login, dados remotos nem testes completos do aplicativo. Nenhum novo componente de produção foi criado.
