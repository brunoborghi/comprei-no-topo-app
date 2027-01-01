# Tarefas: Organizar telas (app)

Ler `proposal.md`, `referencias.md`, `design.md` e `api.md` desta pasta. As tarefas da API ficam na mudança de mesmo nome em `comprei-no-topo-api`. Cada onda ou trilha é um PR. Antes de começar: `git fetch origin` e ramo novo a partir de `origin/main`.

Aceite comum: o bloco "Validação" de `design.md`. Em cada item, os testes vêm antes do código.

## 0. Onda 0 · Fundação e Visão geral (sozinha; vai para produção só depois da tarefa 0.5 da API)

- [x] 0.1 D0.1: protótipo de `CntArrangeBoard` no Widgetbook e os três critérios. Registrar o resultado em `validacao.md`. Se falhar, parar e levar a alternativa ao titular.
- [x] 0.2 D0.2: `firestore-contract.json` 1.10.0 com `layout`; captura e SHA-256.
- [x] 0.3 Testes e código de D2 e D3: `BlockSpec`, `ScreenLayout`, `resolve` (oito regras), serialização e versão desconhecida.
- [x] 0.4 Testes e código de D4 e D5: `pack` (seis regras, seis larguras, quatro escalas de texto) e a coluna lateral.
- [x] 0.5 Testes e código de D6 e D7: `LayoutStore`, adaptador local e de perfil, escrita por caminho de campo com `layout.v`, os sete pontos de `api.md`, `LayoutCubit`, cópia por titular, sobreposição na entrada, falha de escrita. Registro na DI e provimento em `lib/app/app.dart`.
- [x] 0.6 `CntArrange` em `lib/core/theme` e republicação do contrato visual (`flutter test tool/design/publish_tokens.dart`).
- [x] 0.7 Testes e código de D8 a D10: `ArrangeCubit` (rascunho, desfazer, restaurar, cancelar, concluir), `CntArrangeBoard`, barra do modo, confirmação ao sair com rascunho, arraste, marcador, rolagem nas bordas, alça de largura, háptica.
- [x] 0.8 Testes e código de D11: menu do bloco, teclado, `Semantics` e anúncios.
- [x] 0.9 Testes e código de D12: lista e linha de ocultos, bloco oculto alcançado por caminho, todos ocultos.
- [x] 0.10 Testes e código de D13 e D14: `order` nas abas e na faixa de KPIs, com o modo.
- [x] 0.11 `CntPageScaffold` com `arrange`, `blocks` e `tail`, mantendo `body`/`aside`/`after`.
- [x] 0.12 Encaixes: `lib/app/arrange.dart`, os `<feature>_surfaces.dart` vazios e as histórias `arrange_<feature>.dart` vazias.
- [x] 0.13 D0.5: Visão geral sobre o andaime novo, com `visao-geral` e `visao-geral.kpis`. Testes de ordem e de pares existentes passam sem mudar expectativa; imagens de referência iguais.
- [x] 0.14 D0.6: comando "Organizar esta tela" e resultado "Mostrar bloco".
- [ ] 0.15 Widgetbook de D0.4, nos dois temas. Aceite comum, com TalkBack e VoiceOver.
  Falta só TalkBack e VoiceOver, em aparelho. O resto está feito (`validacao.md`).

## 1. Onda 1 · Sete PRs em paralelo (depois da Onda 0)

Cada trilha segue o "Roteiro comum" de `design.md`, Onda 1, e a linha dela na tabela.

### 1A · Ativos

- [x] 1A.1 Inventário de blocos de Meus ativos e das quatro abas do Raio-X, por tipo de ativo, com `id`, título, larguras e `minWidth`. Registrar na descrição do PR.
- [x] 1A.2 Testes e código: superfície `ativos`, com o saldo fixo, alocação e último pregão como blocos e a lista como cauda.
- [x] 1A.3 Testes e código de D15: ordem das colunas, arraste no cabeçalho, seletor com alças, migração das chaves locais, coluna do ativo fixa.
- [x] 1A.4 Testes e código: `raio-x.abas` e as superfícies das abas, dentro do painel e na página; ativo sem visão; bloco ausente para o ativo.
- [x] 1A.5 Widgetbook e aceite comum.
- [x] 1A.6 Testes e código: com o Raio-X ao lado da Tabela, o botão do cabeçalho organiza a Tabela e o ícone do painel organiza o Raio-X.

### 1B · Proventos

- [x] 1B.1 Inventário de Proventos (análise, extrato, mapa) e Extrato.
- [x] 1B.2 Testes e código: `proventos.abas`, `proventos.analise`, `proventos.kpis`; `_Reflow` substituído por `pack` com o mesmo padrão.
- [x] 1B.3 Testes e código: `extrato`, com a tabela como cauda.
- [x] 1B.4 Widgetbook e aceite comum.

### 1C · Risco

- [x] 1C.1 Inventário das quatro abas.
- [x] 1C.2 Testes e código: `risco.abas`, `risco.kpis` e as superfícies das abas. Teste: mover um bloco com meta em edição não perde o texto. Indicador só se move dentro do grupo (decisão de 01/01/2027).
- [x] 1C.3 Widgetbook e aceite comum.

### 1D · Mercado

- [x] 1D.1 Inventário de Mercado (celular e desktop) e das abas do Panorama.
- [x] 1D.2 Testes e código: `mercado`, com padrões distintos em `phone` e `large`. Testes: as velas não recarregam ao mover; a ampliação se mantém; altura do gráfico quando não é o último da dobra.
- [x] 1D.3 Testes e código: `noticias.abas` e as superfícies das abas.
- [x] 1D.4 Widgetbook e aceite comum.

### 1E · Explorar

- [x] 1E.1 Inventário de Explorar, Independência e Imposto de Renda.
- [x] 1E.2 Testes e código: `explorar.abas` e as superfícies das abas.
- [x] 1E.3 Testes e código: `fire` sobre `_FireFrame`.
- [x] 1E.4 Testes e código: `ir`, com os passos em sequência. Teste: conferência em andamento não se perde.
- [x] 1E.5 Widgetbook e aceite comum.

### 1F · Travessia

- [x] 1F.1 Inventário das cinco abas da Travessia e de Pendências.
- [x] 1F.2 Testes e código: `travessia.abas` e as superfícies das abas, com `slivers`.
- [x] 1F.3 Testes e código: `pendencias`, itens em sequência.
- [x] 1F.4 Widgetbook e aceite comum.

### 1G · Navegação

- [x] 1G.1 Testes de D16: ordem dentro do grupo, barra inferior com "Início" fixo, Administração por último, destino desconhecido no arranjo, índices dos ramos inalterados, retorno da busca à origem.
- [x] 1G.2 Código: barra lateral, trilho, barra inferior e folha "Mais" lendo `layout.nav`; "Organizar menu". "Organizar esta tela" na folha "Mais" (D8).
- [x] 1G.3 Widgetbook e aceite comum.

## 2. Onda 2 · Fecho (sozinha, depois das sete trilhas)

- [x] 2.1 Testes e código: seção "Organização das telas" em Conta, com "Restaurar" por tela e "Restaurar tudo".
- [x] 2.2 Dica única do botão "Organizar" e, no celular, do toque longo.
- [ ] 2.3 Medição de quadros e `validacao.md`.
  Falta Android e iOS, em aparelho. Chrome está medido (`validacao.md`).
- [x] 2.4 Documentos listados em `design.md`, Onda 2, item 4.
- [x] 2.5 Limpeza: parâmetros e funções sem uso.
- [ ] 2.6 Roteiro manual completo: troca de titular, reabertura sem rede, dois aparelhos (celular e desktop) com arranjos diferentes, teclado e leitor de tela.
  Falta com a conta real, em dois aparelhos, e TalkBack e VoiceOver. O roteiro e o que foi feito no navegador estão em `validacao.md`.
- [x] 2.7 Testes e código: saída no roteador que pergunta antes de sair, com rascunho, no voltar do navegador e nos links da página (`design.md`, Onda 2, item 7).
- [ ] 2.8 `openspec validate organizar-telas --strict`, aceite comum e arquivamento.
  Validado. Arquivar só depois de 0.15, 2.3 e 2.6: `openspec archive organizar-telas --yes`.
- [x] 2.9 Decisões de 01/01/2027: ordem das abas no Mapa anual, "Sair da conta Google" pergunta com rascunho, ações do modo em uma linha no painel estreito.
- [x] 2.10 Largura escolhida vale exatamente (P5 revista em 01/01/2027; D4).
