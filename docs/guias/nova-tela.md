# Criar uma tela

Para quem vai acrescentar uma tela ao menu do app. Ao fim, ela abre pelo menu e pelo endereço, é medida, está no catálogo e passa nas seis larguras.

## Pré-requisito

- Uma [mudança OpenSpec](mudanca-openspec.md) com os requisitos da tela e a seção de medição.
- Ter lido [Limites e dependências](../arquitetura/limites-e-dependencias.md) e a [regra 03](../../.agents/rules/03-responsive-design-tokens.md), do design.
- Saber em que funcionalidade de `lib/features/` a tela mora. Ver [Estrutura de pastas](../referencia/estrutura-de-pastas.md).

## Passos

1. **Domínio.** Em `domain/`, escreva as entidades, a interface do repositório, com métodos que devolvem `Future<Result<T>>`, e os casos de uso. Só Dart puro. Teste o cálculo antes da tela.
2. **Dados.** Em `data/`, leia a resposta da API, converta e traduza as falhas. Rota nova já precisa estar nos [contratos](../referencia/contratos.md).
3. **Estado.** Em `presentation/bloc/`, um Bloc para eventos assíncronos ou um Cubit para estado simples. Anote com `injectable` e regenere a injeção:

   ```bash
   dart run build_runner build
   ```

   Leva alguns minutos na primeira vez. O resultado, `lib/core/di/injection.config.dart`, é versionado. No Windows ele pode aparecer como alterado só pelo fim de linha: confira com `git diff`.

4. **Página.** Em `presentation/pages/`, monte sobre `CntPageScaffold`. Trate carregando, vazio, falha, sem conexão e valores ocultos. Use os componentes `Cnt*` e os tokens do tema: nenhum valor de cor, letra, espaço ou duração escrito à mão. Um bom modelo curto é [portfolio_issues_page.dart](../../lib/features/portfolio/presentation/pages/portfolio_issues_page.dart).
5. **Frase de abertura.** O texto fica em `lib/core/utils/cnt_leads.dart` e os caminhos para outras telas, em `cnt_paths.dart`.
6. **Blocos.** Declare os blocos em `<funcionalidade>_surfaces.dart` e ligue a lista em [arrange.dart](../../lib/app/arrange.dart). O `id` de um bloco vai para a conta da pessoa: não muda nem é reaproveitado.
7. **Menu e endereço.** Acrescente o destino a [AppDestination](../../lib/core/navigation/app_destination.dart) e o ramo a [AppRouter](../../lib/app/router/app_router.dart), **na mesma posição nos dois**: o menu abre o ramo pelo índice. No celular, ponha o destino em `mobileOverflow`, a folha Mais. Aba que se abre por link fica na URL, com `?tab=`.
8. **Ligação entre áreas.** Uma tela não importa a apresentação de outra funcionalidade. O que junta as duas fica em `lib/app/`.
9. **Medição.** Inclua a rota em `screens` e siga [Criar um evento de medição](novo-evento-de-medicao.md). Sem a entrada, o verificador falha.
10. **Catálogo.** Acrescente os estados da tela: [Usar o catálogo](widgetbook.md#acrescentar-o-estado-de-uma-tela).
11. **Testes.** Domínio, Bloc, leitura da resposta e a tela com `testCume`. Ver [Testar](testar.md#escrever).

## Como conferir

1. Veja a tela no catálogo, em todos os estados. Depois, chegue a ela pelo menu, pela busca e pelo endereço num app com sessão: a [simulação](rodar.md#simulação), se já estiver consertada, ou [uma API sua](rodar.md#app-com-outra-api). A API fictícia só responde às rotas de [server.cjs](../../tool/ux_sim/server.cjs): acrescente a sua.
2. Percorra com o teclado, com o texto ampliado, com os valores ocultos e nos dois temas.
3. Rode os comandos de [Antes do push](entregar.md#antes-do-push).
4. Acrescente a tela a [Rotas do app](../referencia/rotas-do-app.md).

Conferido em 2027-01-02.
