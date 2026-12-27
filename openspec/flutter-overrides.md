# Flutter Local Overrides (Protegido contra sobrescrita)

Registre aqui ajustes manuais feitos diretamente no projeto Flutter (Repo B) que devem ser preservados durante /sync-openspec e /reconcile-flutter-changes.

## Alteracoes Manuais Ativas
- **Categoria A — UI/UX & Layout Multiplataforma (`lib/features/**/presentation/pages/`, `lib/features/**/presentation/widgets/`, `lib/core/widgets/app_shell.dart`, `lib/core/theme/`)**: Preservar 100% das melhorias manuais de UI/UX, responsividade mobile/tablet/desktop, gestos e animações ao reconciliar contratos de rede/auth/API.
- **Linguagem e experiência (`ux-experiencia-clara`)**: Preservar os nomes de `lib/core/copy/cnt_terms.dart`, a ajuda de `lib/core/widgets/cnt_term_help.dart` e "Registrar" no lugar de "Lançar". Textos do protótipo web não substituem estes.
- **Abas (`lib/core/widgets/cnt_tabs.dart`)**: A regra é do componente. Uma linha a 100%, com rolagem se não couber, à esquerda a partir de `768px` e em mais linhas com texto ampliado. As telas não definem quebra própria.
- **Telas que abrem com a resposta**: Independência financeira (`fire_answer.dart`), Imposto de Renda em três etapas, Mercado com um só horário e "Opções do gráfico", Explorar com uma ação principal por ativo.
