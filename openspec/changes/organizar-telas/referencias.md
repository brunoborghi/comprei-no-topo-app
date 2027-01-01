# Referências: Organizar telas

Estudo feito em 01/01/2027, antes da proposta. Cada item diz o que o produto faz e o que esta mudança aproveita. As fontes de produto são páginas de ajuda: mostram o que existe, não provam que funciona bem. As de pesquisa e de norma estão marcadas.

## 1. O que a pesquisa diz

| Fonte | O que diz | O que fazemos |
|---|---|---|
| Nielsen Norman Group, [Customization of UIs and Products](https://www.nngroup.com/articles/customization-of-uis-and-products/) e [Customization vs. Personalization](https://www.nngroup.com/articles/customization-personalization/) (pesquisa) | Pouca gente personaliza, mesmo com ferramenta fácil. O desenho padrão atende a maioria. Personalizar custa esforço e pode deixar a pessoa perdida | O padrão continua sendo o desenho principal e não muda nesta entrega. A organização é opcional, fica a um toque e sempre tem "Restaurar padrão" |
| W3C, [WCAG 2.2, 2.5.7 Dragging Movements](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements) (norma, nível AA) | Toda ação feita por arraste precisa de alternativa com um só toque ou clique. Teclado sozinho não cumpre | Todo bloco tem menu com mover, largura e ocultar. O arraste é o atalho, não o único caminho |
| GOV.UK, [guia do 2.5.7](https://alphagov.github.io/guide-to-wcag/sc/2.5.7.html) | Reordenar só por arraste reprova. Botões de subir e descer resolvem | "Mover para cima" e "Mover para baixo" no menu do bloco |
| Apple, [HIG: Drag and drop](https://developer.apple.com/design/human-interface-guidelines/drag-and-drop) | Oferecer alternativa ao arraste. Deixar desfazer, porque soltar no lugar errado é comum | "Desfazer" dentro do modo e "Cancelar" para o conjunto |

## 2. O que os produtos fazem

| Produto | Padrão | O que aproveitamos |
|---|---|---|
| [Robinhood Legend: Layouts](https://robinhood.com/us/en/support/articles/layouts-on-legend) e [Widgets](https://robinhood.com/us/en/support/articles/widgets-in-robinhood-legend) | Blocos são widgets. A alça aparece no topo do bloco. Redimensiona e reposiciona, os vizinhos abrem espaço. Até 8 layouts com nome e modelos prontos | Alça no título do bloco. Vizinhos se acomodam enquanto se arrasta. Layouts com nome ficam para uma segunda mudança: as visões Técnica e Fundamentos já são os dois modelos prontos |
| [Robinhood, novo app](https://robinhood.com/us/en/support/articles/new-rh-app-experience) | A tela inicial do celular é feita de widgets | Confirma o caminho no celular para app de investimento |
| [Wealthsimple: tela inicial](https://help.wealthsimple.com/hc/en-ca/articles/40278860207131-Customize-your-home-screen-on-the-Wealthsimple-app) | Ícone de edição abre o modo de reordenar e fixar contas | Entrada explícita no modo, por um botão visível |
| [Monese: tela inicial](https://monese.com/blog/new-home-screen) | Arrastar para reordenar, adicionar e remover widgets | Mover e ocultar no mesmo modo |
| [UBS Mobile Banking](https://ubs.com/ch/en/help/mobile-banking/entry-page-settings.html) | A pessoa organiza a tela de entrada | Banco tradicional também oferece: não é recurso só de app de trader |
| Painéis corporativos: [Infor](https://docs.infor.com/depm/2023.x/en-us/depmolh/mobile_applications_macos/iny1607349087385.html), [FRAFOS](https://doc.frafos.com/monitor/production/next/dashboards/custom-dashboards/edit-mode), [SmartSuite](https://help.smartsuite.com/en/articles/9889188-managing-widgets), [Ignition](https://docs.inductiveautomation.com/docs/2027/appendix/components/perspective-components/perspective-display-palette/perspective-dashboard/configuring-a-dashboard) | Modo de edição ligado por um controle no topo. Mudanças ficam em rascunho até salvar; cancelar devolve o arranjo anterior. Prévia do lugar e do tamanho ao arrastar. Bloco selecionado ganha borda e alças de tamanho. O que sobra é empurrado para o primeiro espaço livre | Modo Organizar com Concluir e Cancelar. Marcador do destino com o tamanho final. Alça de largura na borda. Reacomodação previsível |
| [GitLab: Dashboard Customization Framework](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/dashboard_customization_framework) | Um só padrão de personalização em todo o produto, com o componente personalizável embrulhando o de layout que já existe | Um componente em `core` para todas as telas, que embrulha o andaime `CntPageScaffold` |
| [Microsoft Power Automate: layout dinâmico](https://learn.microsoft.com/en-us/power-automate/process-mining-studio-dynamic-layout) | Manter juntas as visualizações relacionadas | A ordem padrão de cada visão já agrupa. Pares que hoje dividem a linha continuam vizinhos no padrão |

## 3. Pacotes Flutter avaliados

| Pacote | Serve? |
|---|---|
| `ReorderableListView` (SDK) | Só lista de uma coluna. Serve ao celular, não à grade com larguras |
| [`flutter_reorderable_grid_view`](https://pub.dev/packages/flutter_reorderable_grid_view) | Grade de células iguais. Não cobre blocos de larguras e alturas diferentes |
| [`reorderables`](https://pub.dev/documentation/reorderables/latest/) | `ReorderableWrap` aceita tamanhos diferentes, mas não tem alternativa de teclado nem a regra de linha do design system |
| [`reorderable_staggered_grid_view`](https://pub.dev/documentation/reorderable_staggered_grid_view/latest/), [`drag_grid_list`](https://pub.dev/packages/drag_grid_list) | Novos, pouco uso. Risco para um recurso em todas as telas |

Nenhum cobre ao mesmo tempo: larguras de 4, 6, 8 e 12 colunas, alturas livres, estado do bloco preservado ao mover (o gráfico de velas não pode ser recriado), teclado e leitor de tela. A proposta é um componente próprio, sem pacote novo. A primeira tarefa da Onda 0 é um protótipo que confirma isso antes do resto.

## 4. O que tiramos disso

1. **O padrão manda.** Quem nunca organiza vê exatamente o app de hoje.
2. **Modo explícito.** Fora dele nada arrasta, então rolar a tela nunca move um bloco.
3. **Rascunho.** Nada é gravado antes de "Concluir". "Cancelar" e "Desfazer" sempre à mão.
4. **Arraste com alternativa.** Menu e teclado fazem tudo o que o arraste faz.
5. **Destino visível.** Enquanto arrasta, a pessoa vê onde o bloco cai e com que largura.
6. **Nada se perde.** Bloco oculto continua na lista "Ocultos", na busca e nos caminhos que levam a ele.
7. **Um padrão só.** O mesmo gesto, o mesmo menu e as mesmas palavras em todas as telas.
