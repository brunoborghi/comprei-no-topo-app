# Achados, Onda 14 (Entrada e conta), 29/12/2026

## Escolhas para o responsável conferir

- **Boas-vindas com movimento reduzido.** Antes elas não apareciam. O requisito diz que "MUST aparecer prontas", então agora aparecem paradas e somem sozinhas depois de 1,56 s, o mesmo ponto em que a versão animada começa a abrir (60% de `CntMotion.story`). Toque, Esc, Enter ou Espaço fecham na hora. Se a intenção era não mostrar nada, basta devolver `&& !reduceMotion` a `greet`, em `auth_login_gate.dart`, e o teste correspondente.
- **Foco depois de pular.** Vai para o primeiro controle da tela na ordem de leitura, que no app é um controle da moldura. Se as boas-vindas terminam sozinhas, o foco não muda.
- **A tela não é mais remontada.** O portão trocava de estrutura quando as boas-vindas entravam e saíam, e isso remontava o que estava por baixo. Agora a pilha é sempre a mesma. Sem isso o foco se perderia.
- **Versões na situação da carteira.** "Livro" e "Projeção" viraram "Movimentações" e "Posições". O número passou a dizer "Versão 128", para não ser lido como quantidade de movimentações. "Metas" usa a mesma palavra, no lugar de "Revisão".
- **Apoio da entrada.** Passou de 520 para `readingMax` (680), como pede TM-12.

## Fora do que a onda previa

- `auth_account_button.dart` não estava na lista de arquivos. Mudou em dois pontos: o `import` de `CntTerm`, porque os arquivos da conta são `part` dele, e o parâmetro opcional `useRootNavigator` de `AuthControlSheet.show`, com o padrão de antes, para o catálogo abrir o painel.
- `cume_entrada_test.dart` não usa `testCume`. Ele exige um bloco até a margem direita da página, ao lado da barra lateral, e a entrada, o acesso restrito, as boas-vindas e o painel da conta ficam fora da moldura. O teste percorre os mesmos `cumeCases` e confere estouro e prosa até 680. Em 390, 1440 e 2560 confere também que a entrada ocupa a janela.
- `first_access_layout_test.dart` não mudou: ele testa `CntEmptyPortfolioState`, que esta onda não toca.

## Para outras ondas

- **Onda 15:** o cabeçalho ainda diz "Ocultar valores pessoais", e a barra de comandos, "Ocultar ou mostrar valores" (V-03). A conta já usa `CntTerm.ocultarValores`.
- **Onda 16:** registrar em `padroes.md` a exceção M-11. No catálogo, "Entrada" (`widgetbook/main.dart`, com `CatalogLoginPreview` e `CatalogWelcomePreview`) repete as histórias novas "Entrada e acesso" e "Conta". `CatalogWelcomePreview` ainda é usado pela história nova.
- **Sem dona:** `account_preference_status.dart` diz "neste dispositivo", e o resto da conta, "neste aparelho".

## Não verificado

- TalkBack, VoiceOver e aparelho real. A ação de pular foi conferida só na árvore de semântica dos testes.
