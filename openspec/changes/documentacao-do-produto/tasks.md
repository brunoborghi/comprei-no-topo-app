# Tarefas

Sete ondas. A parte da API está na mudança `documentacao-do-produto` de `comprei-no-topo-api`. As decisões citadas (D, T) estão em [proposal.md](proposal.md). As seções citadas são de [design.md](design.md).

**Antes de começar qualquer onda:** `git fetch` e conferir a distância até `origin/main`.

**Toda onda termina com** `node tool/docs/links_check.cjs` verde e a geração do site em modo estrito sem erro.

**Regra de todas as ondas:** as regras de escrita da seção 3. Nenhum requisito, campo, rota ou token copiado de `openspec/`.

## Onda 1. Esqueleto, site e README (sozinha)

- **Arquivos:** `docs/**` (movidos), `docs/index.md`, `docs/site/**`, `README.md`, `AGENTS.md`, `.agents/rules/*.md` (só links), `tool/docs/links_check.cjs` e o teste, `.github/workflows/docs-site.yml`, `.github/workflows/ci-pr.yml`.
- **Saída:** a estrutura nova no lugar, com as páginas de hoje nos lugares novos; site no ar com o que já existe; README novo.

- [ ] 1.1 Ler as referências da proposta (Diátaxis, arc42, C4, MADR, Standard Readme) e os quatro produtos de comparação. Anotar em `docs/decisoes/0000-como-documentamos.md` o que foi adotado de cada um e o que foi deixado de fora, em até uma página.
- [ ] 1.2 Escolher o gerador do site (T2) pelos requisitos da seção 8, conferindo na documentação atual de cada candidato se está mantido. Registrar a escolha no mesmo arquivo da 1.1.
- [ ] 1.3 Criar as pastas da seção 2 e mover os arquivos conforme a tabela, com `git mv`. Corrigir quem cita os caminhos antigos: `AGENTS.md`, `.agents/rules/`, `openspec/`, `test/`, `tool/`.
- [ ] 1.4 `tool/docs/links_check.cjs` e `links_check.test.cjs` (seção 9). Acrescentar ao passo dos verificadores Node em `ci-pr.yml`. Se a onda 2 de `esteira-rapida` estiver aberta, esperar o merge dela antes de tocar o workflow.
- [ ] 1.5 `docs/index.md`: um parágrafo e um caminho por leitor (seção 1).
- [ ] 1.6 `README.md` novo (seção 7). O conteúdo de Render, keystore, SHA-1 e domínio de login vai para `docs/guias/publicar-web.md`, `publicar-android.md` e `login-na-web.md`, sem perder nenhuma instrução.
- [ ] 1.7 Configuração do site em `docs/site/` e `docs-site.yml` (seção 8). Pedir ao titular para ligar o GitHub Pages no repositório (origem: GitHub Actions).
- [ ] 1.8 Conferir o site publicado em 390 e em 1440 de largura: navegação, busca e um diagrama Mermaid.
- [ ] 1.9 Apagar `C:\Users\bruno\AGENTS.md` (T6, decisão do titular em 02/01/2027). Antes, mostrar ao titular o caminho e as primeiras linhas e conferir que é o arquivo desatualizado (cita Syncfusion e `google_fonts`). Não tocar no `AGENTS.md` de nenhum repositório.

## Onda 2. Arquitetura e decisões (paralela)

- **Arquivos:** `docs/arquitetura/**`, `docs/decisoes/0001` a `0012`.
- **Depende de:** onda 1.

- [ ] 2.1 As seis páginas da seção 6, com os diagramas C4 de contexto, de contêineres e de componentes do app em Mermaid. Conferir cada caixa e cada seta contra o código: `lib/core/di/`, `lib/core/network/`, `tool/architecture/check.cjs` e os workflows.
- [ ] 2.2 Dividir `docs/arquitetura-e-design.md` conforme a tabela da seção 2. O arquivo antigo fica como índice de links.
- [ ] 2.3 Os doze ADRs da seção 6. Cada um cita a proposta arquivada ou o trecho de `AGENTS.md` de onde a decisão veio. Sem inventar motivo: o que não estiver escrito em lugar nenhum vira pergunta ao titular, em questionário.
- [ ] 2.4 Se o relatório de `revisao-geral` já existir, `arquitetura/riscos.md` resume os achados de arquitetura em aberto. Se não, a página lista só as exceções dos inventários (`tool/architecture/baseline.json`, `tool/contracts/exceptions.json`, inventário de literais).

## Onda 3. Começar, guias e referência (paralela)

- **Arquivos:** `docs/comecar/**`, `docs/guias/**`, `docs/referencia/**`.
- **Depende de:** onda 1.

- [ ] 3.1 `comecar/primeiro-dia.md`: do clone ao primeiro PR verde. Executar cada passo numa cópia limpa do repositório e corrigir o texto onde o passo falhar.
- [ ] 3.2 Guias: `rodar.md`, `testar.md`, `entregar.md`, `nova-tela.md`, `novo-evento-de-medicao.md`, `imagens-de-referencia.md`, `mudanca-openspec.md`, `widgetbook.md`. Os de publicação vieram da onda 1.
- [ ] 3.3 Referência: `contratos.md`, `verificadores.md` (um por linha: o que roda, o que garante, como atualizar o inventário), `variaveis.md` (`--dart-define`, variáveis e segredos dos workflows, só os nomes), `rotas-do-app.md`, `estrutura-de-pastas.md`.
- [ ] 3.4 `verificadores.md` e `variaveis.md` são conferidos contra `tool/` e `.github/workflows/`: nenhum verificador ou variável fora da lista.

## Onda 4. Negócio (paralela)

- **Arquivos:** `docs/produto/**`.
- **Depende de:** onda 1.

- [ ] 4.1 Levantar das fontes da seção 4 o que já está escrito sobre visão, público e rumo. O que faltar ou estiver contraditório vira um questionário ao titular, com a opção recomendada primeiro. Nada de visão ou de rumo é escrito sem resposta dele.
- [ ] 4.2 `visao.md` e `publico.md`, em até uma tela cada.
- [ ] 4.3 `capacidades.md`: gerar a tabela a partir de `openspec/specs/` dos dois repositórios e das mudanças abertas. Conferir que toda especificação aparece uma vez.
- [ ] 4.4 `glossario.md`: todos os termos de `CntTerm` e os termos do produto da seção 4. Conferir contra o código que nenhum termo de `CntTerm` ficou de fora.
- [ ] 4.5 `metricas.md` e `rumo.md`.
- [ ] 4.6 Leitura final por alguém que não conhece o código: nenhuma palavra que peça o repositório aberto para entender. O verificador de links já barra caminho de `lib/`.

## Onda 5. Ajuda de quem usa (paralela)

- **Arquivos:** `docs/ajuda/**`.
- **Depende de:** onda 1.

- [ ] 5.1 Listar as áreas do menu a partir do roteador e da barra lateral. Uma página por área em `ajuda/telas/`, no formato da seção 5.
- [ ] 5.2 `como-calculamos/`: os oito temas da seção 5. Cada fórmula é conferida contra a especificação da API e contra um teste de domínio que a exercita; o exemplo usa números sintéticos.
- [ ] 5.3 Capturas de `test/golden/` para `docs/ajuda/img/` (T4). Onde não houver imagem de referência da tela, a página fica sem captura e a falta é listada no PR.
- [ ] 5.4 `primeiros-passos.md` e `privacidade.md`. O texto de privacidade é conferido contra `.agents/rules/10-product-analytics.md` e contra a regra da máscara em `AGENTS.md`.

## Onda 6. Fecho (sozinha)

- **Depende de:** ondas 2 a 5 e a onda 2 da API.

- [ ] 6.1 Navegação do site e `docs/index.md` com todas as páginas entregues.
- [ ] 6.2 Conferência cruzada: termos do glossário usados do mesmo jeito em `produto/` e `ajuda/`; nenhum fato repetido em duas páginas com texto diferente.
- [ ] 6.3 `AGENTS.md`: a seção 5 aponta para `docs/index.md` e para os guias. Nenhuma regra removida.
- [ ] 6.4 Modelo de PR: a linha "documentação atualizada ou não se aplica".
- [ ] 6.5 Conferir com o titular o endereço final do site (o do GitHub Pages ou um domínio próprio). É o padrão de `HELP_URL` na onda 7.

## Onda 7. Item "Ajuda" no app (sozinha)

- **Arquivos:** `lib/core/config/env_config.dart`; o menu de Minha conta e o menu Mais; o arquivo de textos; `openspec/contracts/analytics-events.json` e o Dart gerado; `tool/analytics/coverage.json` se pedir; Widgetbook; `test/` e `test/golden/`; `.github/workflows/deploy-web-render.yml` e `build-android-apk.yml` (só se o endereço não for o padrão).
- **Depende de:** onda 6; onda 1 de `medicao-de-produto` na `main`.
- **Requisitos:** "Ajuda acessível pelo menu" (delta em `shell-and-design-system`).
- **Saída:** quem usa o app chega à ajuda em dois toques.

- [ ] 7.1 `EnvConfig.helpUrl` (seção 10) e o teste dele.
- [ ] 7.2 Evento `help_open` no catálogo, com `source` e os dois valores. `node tool/analytics/generate.cjs --update` e `node tool/analytics/check.cjs` verdes.
- [ ] 7.3 Os dois itens "Ajuda", conforme a seção 10. Testes de widget.
- [ ] 7.4 História no Widgetbook e imagens de referência dos dois menus, nos dois temas. Capturas em 390 e 1440 no PR.
- [ ] 7.5 Conferir em Web e Android que o site abre fora do app e que o evento chega com o `source` certo.
- [ ] 7.6 Aplicar os deltas em `openspec/specs/repo-governance-and-cicd/spec.md` e `openspec/specs/shell-and-design-system/spec.md` e arquivar.

**A onda 7 termina com** `flutter analyze`, `flutter test --exclude-tags integration`, `flutter test --tags golden test/golden`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs` e os verificadores de medição, tudo verde.
