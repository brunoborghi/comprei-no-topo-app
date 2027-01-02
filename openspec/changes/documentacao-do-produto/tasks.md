# Tarefas

Nove ondas. A parte da API está na mudança `documentacao-do-produto` de `comprei-no-topo-api`. As decisões citadas (D, T) estão em [proposal.md](proposal.md). As seções citadas são de [design.md](design.md).

**Antes de começar qualquer onda:** `git fetch` e conferir a distância até `origin/main`.

**Toda onda termina com** `node tool/docs/links_check.cjs` verde e a geração do site em modo estrito sem erro.

**Regra de todas as ondas:** as regras de escrita da seção 3. Nenhum requisito, campo, rota ou token copiado de `openspec/`.

## Onda 1. Esqueleto, site e README (sozinha)

- **Arquivos:** `docs/**` (movidos), `docs/index.md`, `docs/site/**`, `README.md`, `AGENTS.md`, `.agents/rules/*.md` (só links), `tool/docs/links_check.cjs` e o teste, `.github/workflows/docs-site.yml`, `.github/workflows/ci-pr.yml`.
- **Saída:** a estrutura nova no lugar, com as páginas de hoje nos lugares novos; site no ar com o que já existe; README novo.

- [x] 1.1 Ler as referências da proposta (Diátaxis, arc42, C4, MADR, Standard Readme) e os quatro produtos de comparação. Anotar em `docs/decisoes/0000-como-documentamos.md` o que foi adotado de cada um e o que foi deixado de fora, em até uma página.
- [x] 1.2 Escolher o gerador do site (T2) pelos requisitos da seção 8, conferindo na documentação atual de cada candidato se está mantido. Registrar a escolha no mesmo arquivo da 1.1.
- [x] 1.3 Criar as pastas da seção 2 e mover os arquivos conforme a tabela, com `git mv`. Corrigir quem cita os caminhos antigos: `AGENTS.md`, `.agents/rules/`, `openspec/`, `test/`, `tool/`.
- [x] 1.4 `tool/docs/links_check.cjs` e `links_check.test.cjs` (seção 9). Acrescentar ao passo dos verificadores Node em `ci-pr.yml`. Se a onda 2 de `esteira-rapida` estiver aberta, esperar o merge dela antes de tocar o workflow.
- [x] 1.5 `docs/index.md`: um parágrafo e um caminho por leitor (seção 1).
- [x] 1.6 `README.md` novo (seção 7). O conteúdo de Render, keystore, SHA-1 e domínio de login vai para `docs/guias/publicar-web.md`, `publicar-android.md` e `login-na-web.md`, sem perder nenhuma instrução.
- [x] 1.7 Configuração do site em `docs/site/` e `docs-site.yml` (seção 8). Pedir ao titular para ligar o GitHub Pages no repositório (origem: GitHub Actions). Feito em 02/01/2027: configuração, `tool/docs/site_stage.cjs` e workflow; o site gera em modo estrito. O titular ligou o Pages no mesmo dia, e o site está em https://brunoborghi.github.io/comprei-no-topo-app/ com 21 páginas do app e 20 da API.
- [x] 1.8 Conferir o site publicado em 390 e em 1440 de largura: navegação, busca e um diagrama Mermaid. Conferido em 02/01/2027, em 375 e 1440: navegação e busca. O diagrama de contexto de `arquitetura/visao-geral.md` foi conferido no site publicado depois do merge da onda 2.
- [x] 1.9 Apagar `C:\Users\bruno\AGENTS.md` (T6, decisão do titular em 02/01/2027). Antes, mostrar ao titular o caminho e as primeiras linhas e conferir que é o arquivo desatualizado (cita Syncfusion e `google_fonts`). Não tocar no `AGENTS.md` de nenhum repositório.

## Onda 2. Arquitetura e decisões (paralela)

- **Arquivos:** `docs/arquitetura/**`, `docs/decisoes/0001` a `0012`.
- **Depende de:** onda 1.

- [x] 2.1 As seis páginas da seção 6, com os diagramas C4 de contexto, de contêineres e de componentes do app em Mermaid. Conferir cada caixa e cada seta contra o código: `lib/core/di/`, `lib/core/network/`, `tool/architecture/check.cjs` e os workflows.
- [x] 2.2 Dividir `docs/arquitetura-e-design.md` conforme a tabela da seção 2. O arquivo antigo fica como índice de links.
- [x] 2.3 Os doze ADRs da seção 6. Cada um cita a proposta arquivada ou o trecho de `AGENTS.md` de onde a decisão veio. Sem inventar motivo: o que não estiver escrito em lugar nenhum vira pergunta ao titular, em questionário.
- [x] 2.4 Se o relatório de `revisao-geral` já existir, `arquitetura/riscos.md` resume os achados de arquitetura em aberto. Se não, a página lista só as exceções dos inventários (`tool/architecture/baseline.json`, `tool/contracts/exceptions.json`, inventário de literais).

## Onda 3. Começar, guias e referência (paralela)

- **Arquivos:** `docs/comecar/**`, `docs/guias/**`, `docs/referencia/**`.
- **Depende de:** onda 1.

- [x] 3.1 `comecar/primeiro-dia.md`: do clone ao primeiro PR verde. Executar cada passo numa cópia limpa do repositório e corrigir o texto onde o passo falhar.
- [x] 3.2 Guias: `rodar.md`, `testar.md`, `entregar.md`, `nova-tela.md`, `novo-evento-de-medicao.md`, `imagens-de-referencia.md`, `mudanca-openspec.md`, `widgetbook.md`. Os de publicação vieram da onda 1.
- [x] 3.3 Referência: `contratos.md`, `verificadores.md` (um por linha: o que roda, o que garante, como atualizar o inventário), `variaveis.md` (`--dart-define`, variáveis e segredos dos workflows, só os nomes), `rotas-do-app.md`, `estrutura-de-pastas.md`.
- [x] 3.4 `verificadores.md` e `variaveis.md` são conferidos contra `tool/` e `.github/workflows/`: nenhum verificador ou variável fora da lista.

## Onda 4. Negócio (paralela)

- **Arquivos:** `docs/produto/**`.
- **Depende de:** onda 1.

- [x] 4.1 Levantar das fontes da seção 4 o que já está escrito sobre visão, público e rumo. O que faltar ou estiver contraditório vira um questionário ao titular, com a opção recomendada primeiro. Nada de visão ou de rumo é escrito sem resposta dele.
- [x] 4.2 `visao.md` e `publico.md`, em até uma tela cada.
- [x] 4.3 `capacidades.md`: gerar a tabela a partir de `openspec/specs/` dos dois repositórios e das mudanças abertas. Conferir que toda especificação aparece uma vez.
- [x] 4.4 `glossario.md`: todos os termos de `CntTerm` e os termos do produto da seção 4. Conferir contra o código que nenhum termo de `CntTerm` ficou de fora.
- [x] 4.5 `metricas.md` e `rumo.md`.
- [x] 4.6 Leitura final por alguém que não conhece o código: nenhuma palavra que peça o repositório aberto para entender. O verificador de links já barra caminho de `lib/`.

## Onda 5. Ajuda de quem usa (paralela)

- **Arquivos:** `docs/ajuda/**`.
- **Depende de:** onda 1.

- [x] 5.1 Listar as áreas do menu a partir do roteador e da barra lateral. Uma página por área em `ajuda/telas/`, no formato da seção 5.
- [x] 5.2 `como-calculamos/`: os oito temas da seção 5. Cada fórmula é conferida contra a especificação da API e contra um teste de domínio que a exercita; o exemplo usa números sintéticos.
- [ ] 5.3 Capturas pelo endereço das imagens geradas (D7, seção 12.5). Depende da tarefa 6.4. Onde não houver história de tela no catálogo, a página fica sem captura e a falta é listada no PR.
- [x] 5.4 `primeiros-passos.md` e `privacidade.md`. O texto de privacidade é conferido contra `.agents/rules/10-product-analytics.md` e contra a regra da máscara em `AGENTS.md`.

## Onda 6. Design System: base (sozinha)

- **Arquivos:** `tool/docs/ds_tokens.cjs`, `tool/docs/ds_check.cjs`, `tool/docs/ds-baseline.json` e os testes; `tool/docs/capture.dart`; `tool/design/catalog_check.cjs`; `docs/design-system/index.md`, `_modelo-componente.md`, `fundamentos/_gerado/**` e as três páginas-piloto; `docs/historico/design-system/**`; `docs/site/**`; `.github/workflows/docs-site.yml`; `.github/workflows/ci-pr.yml`; `AGENTS.md` e `.agents/rules/03` e `06` (só links).
- **Depende de:** onda 1.
- **Saída:** geradores, verificador, captura e catálogo publicado funcionando; modelo de página validado em três componentes.

- [x] 6.1 Ler como Carbon, Material 3, Polaris e GOV.UK Design System organizam fundamentos, componentes, padrões e conteúdo, e a anatomia da página de componente de cada um. Acrescentar a `docs/decisoes/0000-como-documentamos.md` o que foi adotado e o que ficou de fora.
- [x] 6.2 Criar a estrutura da seção 12.2. Mover `tokens.md`, `componentes.md`, `graficos.md`, `padroes.md`, `acessibilidade.md` e `pendencias.md` para `docs/historico/design-system/` com `git mv`. Corrigir quem os cita: `AGENTS.md`, `.agents/rules/`, comentários de `tool/design/`, `docs/`. `marca/` fica.
- [x] 6.3 `tool/docs/ds_tokens.cjs` e o teste (seção 12.4). Gerar `fundamentos/_gerado/`. Acrescentar o modo de comparação ao passo dos verificadores Node.
- [x] 6.4 `tool/docs/capture.dart` (seção 12.5). Conferir três imagens geradas abrindo o arquivo: texto legível, fontes do produto, os dois temas.
- [x] 6.5 Build do catálogo em `docs-site.yml`, publicado em `/catalogo`, e a cópia das imagens para `/img` (seção 12.6). Conferir no navegador que o catálogo abre sem conta e que a aba de rede não mostra chamada à API, ao Firebase nem ao Google Analytics. Anotar o formato do endereço de uma história.
- [x] 6.6 `tool/design/catalog_check.cjs` exporta a lista de componentes, sem mudar o que verifica. `tool/docs/ds_check.cjs`, o inventário e o teste, com um caso de falha por regra (seção 12.7).
- [x] 6.7 `_modelo-componente.md` (seção 12.3) e três páginas-piloto completas: `CntButton`, `CntAmount` e um gráfico. Conferir cada afirmação contra o arquivo do componente e a história. Ver as três no site em 390 e 1440 e ajustar o modelo antes da onda 7.
- [x] 6.8 Medir o passo dos verificadores Node antes e depois. Se `ds_tokens` e `ds_check` somarem mais de 10 s, dizer no PR.

Endereços para as ondas 5 e 7, sob `https://brunoborghi.github.io/comprei-no-topo-app/`:

- Imagem de componente: `img/<família>/<nome>-claro.png` e `-escuro.png`. Exemplo: `img/acoes/cnt-button-claro.png`. Com `#only-light` e `#only-dark` no fim, o site mostra a do tema em uso.
- Imagem de tela, no tema claro: `img/telas/<área>-390.png` e `-1440.png`. As áreas estão em `_screens`, em `tool/docs/capture.dart`. O gráfico do TradingView não sai na imagem.
- História: `catalogo/#/?path=componentes%2Fa%C3%A7%C3%B5es%2Fcntbutton%2Festados`. O caminho de cada uma está em `build/docs-img/catalogo.json`, e `storyUrl`, em `tool/docs/ds_check.cjs`, calcula o endereço. `&theme={name:Claro}` abre no tema claro.

O que mudou em relação ao plano:

- Há uma página por história. As peças que a história cobre (`covers`) são citadas nessa página, sem página própria. São 179 páginas, e não as contagens da seção 12.8.
- Entraram dois arquivos fora da lista: `tool/docs/catalog_stage.cjs`, que fecha o catálogo publicado à própria origem, e `widgetbook/main.dart`, que não inicializava as datas nem pintava o fundo das telas.
- Falta conferir depois do merge: os endereços no ar, porque o site só é publicado a partir de `main`.

## Onda 7. Design System: conteúdo (seis sessões em paralelo)

- **Arquivos:** uma pasta de `docs/design-system/` por sessão, conforme a seção 12.8.
- **Depende de:** onda 6.
- **Saída:** todo componente e todo gráfico com página; fundamentos, padrões, conteúdo e acessibilidade escritos.

**Regra de todas as sessões:** o código vale mais que o texto antigo. Cada página é escrita com o arquivo do componente e a história abertos. Onde `docs/historico/design-system/` disser uma coisa e o código outra, a página descreve o código e a divergência entra numa lista no PR. Nenhuma sessão muda código, tema ou história.

- [ ] 7.1 **7A.** `index.md` e as oito páginas de `fundamentos/`: cada uma inclui as tabelas geradas e explica os papéis. `marca.md` reúne o símbolo, os quatro pesos, a cor, as assinaturas e onde não usar, a partir de `marca/README.md` conferido contra `CntBrandMark` e `CntPinChart`.
- [ ] 7.2 **7B.** Componentes de Ações, Entrada e Navegação.
- [ ] 7.3 **7C.** Componentes de Dados.
- [ ] 7.4 **7D.** Componentes de Superfície, Retorno, Camadas e Marca.
- [ ] 7.5 **7E.** `graficos/gramatica.md` e uma página por gráfico, com os conjuntos de dados de teste. O gráfico do TradingView tem página própria, que explica a ponte e o que o tema controla nele.
- [ ] 7.6 **7F.** `padroes/` (página e primeira dobra, estados, formulários, números e texto, tabela que vira lista, filtros), `conteudo/` (vocabulário de `CntTerm`, tom seco e descontraído, frases de abertura e caminhos, valores ocultos), `acessibilidade.md` e `contribuir.md`.
- [ ] 7.7 **7F.** `pendencias.md` (T14): conferir contra o código cada item aberto de `docs/historico/design-system/pendencias.md`. O que foi resolvido sai; o que continua entra na página nova, com uma linha cada.
- [ ] 7.8 Cada sessão roda `node tool/docs/ds_check.cjs` e `node tool/docs/links_check.cjs` e lista no PR as divergências entre o texto antigo e o código.

## Onda 8. Fecho (sozinha)

- **Depende de:** ondas 2 a 5, onda 7 e a onda 2 da API.

- [ ] 8.1 Navegação do site e `docs/index.md` com todas as páginas entregues.
- [ ] 8.2 Conferência cruzada: termos do glossário usados do mesmo jeito em `produto/` e `ajuda/`; nenhum fato repetido em duas páginas com texto diferente.
- [ ] 8.0 Zerar `tool/docs/ds-baseline.json` e conferir que `ds_check.cjs` passa sem ele. Juntar as listas de divergência da onda 7 e levar ao titular as que pedem decisão: corrigir o código, ou aceitar o que o código faz.
- [ ] 8.3 `AGENTS.md`: a seção 5 aponta para `docs/index.md` e para os guias. Nenhuma regra removida.
- [ ] 8.4 Modelo de PR: a linha "documentação atualizada ou não se aplica".
- [ ] 8.5 Conferir com o titular o endereço final do site (o do GitHub Pages ou um domínio próprio). É o padrão de `HELP_URL` na onda 9.

## Onda 9. Item "Ajuda" no app (sozinha)

- **Arquivos:** `lib/core/config/env_config.dart`; o menu de Minha conta e o menu Mais; o arquivo de textos; `openspec/contracts/analytics-events.json` e o Dart gerado; `tool/analytics/coverage.json` se pedir; Widgetbook; `test/` e `test/golden/`; `.github/workflows/deploy-web-render.yml` e `build-android-apk.yml` (só se o endereço não for o padrão).
- **Depende de:** onda 8; onda 1 de `medicao-de-produto` na `main`.
- **Requisitos:** "Ajuda acessível pelo menu" (delta em `shell-and-design-system`).
- **Saída:** quem usa o app chega à ajuda em dois toques.

- [ ] 9.1 `EnvConfig.helpUrl` (seção 10) e o teste dele.
- [ ] 9.2 Evento `help_open` no catálogo, com `source` e os dois valores. `node tool/analytics/generate.cjs --update` e `node tool/analytics/check.cjs` verdes.
- [ ] 9.3 Os dois itens "Ajuda", conforme a seção 10. Testes de widget.
- [ ] 9.4 História no Widgetbook e imagens de referência dos dois menus, nos dois temas. Capturas em 390 e 1440 no PR.
- [ ] 9.5 Conferir em Web e Android que o site abre fora do app e que o evento chega com o `source` certo.
- [ ] 9.6 Aplicar os deltas em `openspec/specs/repo-governance-and-cicd/spec.md` e `openspec/specs/shell-and-design-system/spec.md` e arquivar.

**A onda 9 termina com** `flutter analyze`, `flutter test --exclude-tags integration`, `flutter test --tags golden test/golden`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs` e os verificadores de medição, tudo verde.
