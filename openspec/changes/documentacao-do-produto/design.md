# Desenho: Documentação do produto

## 1. Leitores e o que cada um procura

| Leitor | Pergunta | Onde acha |
|---|---|---|
| Sócio ou investidor | O que é, para quem, o que já faz, para onde vai | `produto/` |
| Quem usa o app | Como faço isto, o que este número significa | `ajuda/` |
| Dev que chega | Como rodo, testo e entrego; como o sistema é montado | `comecar/`, `guias/`, `arquitetura/` |
| Titular e agentes | Qual é a regra, onde está, por que foi decidido assim | `referencia/`, `decisoes/`, `openspec/`, `AGENTS.md` |

## 2. Estrutura de `docs/` no app

```text
docs/
├── index.md                  # porta de entrada: um parágrafo e um caminho por leitor
├── produto/                  # negócio, sem termo técnico
│   ├── visao.md              # problema, proposta, o que o produto é e o que não é
│   ├── publico.md            # para quem, em que situação, o que a pessoa quer resolver
│   ├── capacidades.md        # mapa do que o produto faz, por área, com o estado de cada item
│   ├── glossario.md          # termos de mercado e do produto
│   ├── metricas.md           # o que é medido e que pergunta cada medida responde
│   └── rumo.md               # o que está em andamento e o que vem depois
├── ajuda/                    # quem usa
│   ├── primeiros-passos.md
│   ├── telas/<area>.md       # uma página por área do menu
│   ├── como-calculamos/<tema>.md
│   └── privacidade.md        # valores ocultos, medição, o que sai do aparelho
├── comecar/                  # Diátaxis: tutorial
│   └── primeiro-dia.md       # do clone ao primeiro PR verde
├── guias/                    # Diátaxis: guia (uma tarefa por página)
├── referencia/               # Diátaxis: referência (consulta)
├── arquitetura/              # Diátaxis: explicação, com arc42 e C4
├── decisoes/                 # ADR no formato MADR
├── design-system/            # reescrito (seção 12)
├── historico/                # documentos de etapa, sem edição de conteúdo
└── site/                     # configuração do gerador
```

A API usa o mesmo esqueleto, sem `produto/`, `ajuda/` e `site/`.

### Para onde vai cada arquivo de hoje (app)

| Hoje | Depois |
|---|---|
| `docs/arquitetura-e-design.md` | Dividido: as seções de limite e dependência vão para `arquitetura/`; "Do pedido ao teste" e "Aceite" vão para `guias/entregar.md`; o arquivo antigo vira um índice com links, para não quebrar `AGENTS.md` |
| `docs/e05-autoridade.md` | `arquitetura/autoridade-financeira.md` |
| `docs/e06-leituras.md` | `arquitetura/leituras-da-carteira.md` |
| `docs/hardening-ciclo-de-vida.md` | `arquitetura/ciclo-de-vida.md` |
| `docs/e10.md`, `docs/arquivamento-openspec-2026-12-29.md` | `historico/` |
| `docs/esteira.md` (de `esteira-rapida`) | `guias/esteira.md` |
| `docs/medicao.md` (de `medicao-de-produto`) | `guias/medicao.md` |
| `tool/contracts/README.md` | Fica; `referencia/contratos.md` aponta para ele |
| README: Render, keystore, SHA-1, domínio de login | `guias/publicar-web.md`, `guias/publicar-android.md`, `guias/login-na-web.md` |

Todo arquivo movido usa `git mv`, e quem o cita (`AGENTS.md`, `.agents/rules/`, `openspec/`, testes) é corrigido no mesmo PR. O verificador de links prova.

## 3. Regras de escrita

1. **Uma fonte por fato.** Requisito mora em `openspec/specs/`. Contrato mora em `openspec/contracts/`. A documentação explica e aponta. Nunca repete a lista de campos, de rotas ou de tokens.
2. **Cada página diz no topo para quem é e o que a pessoa sai sabendo**, em até duas linhas.
3. **Guia é uma tarefa:** título com verbo, pré-requisito, passos numerados, como conferir.
4. **Referência é gerada quando der:** a lista de rotas vem do `openapi.yaml`; a de verificadores, de `tool/`; a de variáveis, de `EnvConfig` e dos workflows.
5. **Negócio e ajuda sem termo de código.** Nome de classe, arquivo ou pacote não aparece em `produto/` nem em `ajuda/`.
6. **Repositório público:** exemplos com números e códigos sintéticos.
7. **Página com data de conferência** no rodapé (`Conferido em AAAA-MM-DD`), para saber o que está velho.

## 4. Negócio (`produto/`)

Fontes, para não escrever de memória:

- `visao.md` e `publico.md`: `openspec/project.md`, seção 1; as propostas de `bussola`, `travessia`, `modo-rua` e `medicao-de-produto`; as frases de abertura em `cnt_leads.dart`. O que faltar vira pergunta ao titular (tarefa 4.1), em questionário.
- `capacidades.md`: uma linha por capacidade de `openspec/specs/` do app e da API, agrupadas por área do menu, com estado (em produção, em andamento, planejada) e o link da especificação.
- `glossario.md`: os termos de `CntTerm`, com o nome de mercado, o nome leigo e a definição. Mais os termos do produto: Bússola, Travessia, Cerrado, Raio-X, Visões, Tabela, Magic Number, Modo rua.
- `metricas.md`: as perguntas de produto de `openspec/changes/medicao-de-produto/painel.md` e o que cada Exploração responde. Sem número de uso.
- `rumo.md`: as mudanças abertas em `openspec/changes/` dos dois repositórios, agrupadas em agora, em seguida e depois. A ordem é do titular (tarefa 4.1).

## 5. Ajuda (`ajuda/`)

- `telas/`: uma página por área do menu do app. A lista sai do roteador e da barra lateral no momento da escrita. Cada página: para que serve, o que aparece, o que dá para fazer, perguntas comuns.
- `como-calculamos/`: preço médio, rentabilidade, proventos e DY, imposto de renda, risco e Cerrado, FIRE, Magic Number, eventos corporativos. A fonte é a especificação da API de cada tema. Fórmula em palavras e um exemplo com números sintéticos.
- Capturas: geradas na montagem do site (seção 12.5), das histórias de tela do catálogo, tema claro, largura de 390 e de 1440. As imagens de `test/golden/` não servem: desenham o texto como blocos.
- `privacidade.md`: o que a máscara cobre, o que a medição envia e não envia, como desligar.

## 6. Arquitetura e decisões

`arquitetura/` segue seções do arc42, só as que têm conteúdo:

| Página | Seção do arc42 | Conteúdo |
|---|---|---|
| `visao-geral.md` | 1, 3 | Objetivos de qualidade; diagrama C4 de contexto (pessoa, app, API, Firebase, fontes de mercado, IA, GA4) |
| `conteineres.md` | 5 | Diagrama C4 de contêineres: Flutter Web, Android, iOS, widget Android, API no Cloud Run, Firestore nomeado, rotinas agendadas, Render |
| `app.md` | 5 | Componentes do app: `app`, `core`, `shared`, `features`; as três camadas; o que o verificador de arquitetura proíbe |
| `sessao-e-dados.md` | 6, 8 | Login, allowlist, ciclo da sessão, cache, escrita com revisão |
| `qualidade.md` | 10 | Os verificadores e o que cada um garante |
| `riscos.md` | 11 | Riscos e dívidas conhecidas; recebe o resumo de `revisao-geral` |

Diagramas em Mermaid, dentro do Markdown. O GitHub e o site desenham.

ADRs retroativos (`decisoes/NNNN-titulo.md`, formato MADR: contexto, opções, decisão, consequências), só de decisões em vigor:

1. Flutter único para Web, Android e iOS
2. API .NET 10 no Cloud Run como única porta para mercado e IA
3. Firestore nomeado e sessão por titular
4. Login obrigatório com allowlist, sem modo visitante
5. `flutter_bloc` e Clean Architecture por funcionalidade
6. Contratos num lugar só, conferidos contra a captura da API
7. Um OpenSpec por repositório
8. Contrato visual gerado do tema
9. TradingView local no mercado ao vivo e `fl_chart` no resto
10. O cálculo acha e a IA narra
11. Medição sem valor, quantidade nem texto
12. Dois repositórios com CI seletiva e merge sem ramo atualizado

Os ADRs 2, 3, 4 e 6 têm par na API, com o mesmo número e o ponto de vista dela. Decisão nova, a partir desta mudança, nasce com ADR.

## 7. README

Os dois seguem a ordem do Standard Readme, em até 120 linhas:

1. Nome e uma frase.
2. Selos: CI e deploy.
3. O que é, em um parágrafo, com uma captura (app) ou o diagrama de contexto (API).
4. Como rodar, em até cinco comandos.
5. Como validar.
6. Mapa da documentação: quatro links, um por leitor.
7. Como entregar: link para `guias/entregar.md`.
8. Licença (T8).

Tudo o que hoje é configuração de Render, keystore, domínio de login, WIF e segredos sai para `guias/`.

## 8. Site

- Fonte: `docs/` do app na raiz do site; `docs/` da API montado em `desenvolvimento/api/`.
- Navegação de topo: Produto, Ajuda, Design System, Desenvolvimento (App, API), Decisões.
- O catálogo Widgetbook é publicado em `/catalogo` e as imagens geradas em `/img` (seção 12).
- `docs/historico/` fica fora da navegação e fora da busca.
- `openspec/` não entra no site; as páginas apontam para o GitHub.
- Workflow `docs-site.yml` no app: dispara em `push` na `main` com `docs/**` alterado, uma vez por dia (para pegar mudança da API) e à mão. Faz checkout dos dois repositórios, monta, gera e publica no GitHub Pages pelo artefato de Pages, sem ramo novo.
- O gerador roda em modo estrito: link interno quebrado falha a geração.
- Gerador (T2): conferir na tarefa 1.2 qual está mantido. Requisitos: Markdown comum, Mermaid, busca sem serviço externo, navegação por arquivo de configuração, modo estrito.

## 9. Verificador de links

`tool/docs/links_check.cjs`, no passo dos verificadores Node de `ci-pr.yml`:

- todo link relativo em `*.md` de `docs/`, `README.md`, `AGENTS.md` e `.agents/` aponta para arquivo que existe;
- toda âncora (`#secao`) existe no arquivo de destino;
- nenhuma página de `produto/` ou `ajuda/` cita caminho de `lib/`.

Links externos não são conferidos na CI: falham por motivo de fora.

A API recebe a cópia em `tools/docs/`.

## 10. Item "Ajuda" no app (onda 9)

- **Onde:** um item "Ajuda" no menu de Minha conta e outro no menu Mais do celular. Quem executa localiza os dois menus no código no momento da onda; os widgets de conta estão em `lib/features/auth/presentation/widgets/` e o shell em `lib/core/widgets/`.
- **O que faz:** abre o site na página `ajuda/primeiros-passos`, fora do app, por `lib/core/utils/external_url_helper.dart`, que já abre os links externos.
- **Endereço:** `EnvConfig.helpUrl`, com `--dart-define=HELP_URL` e o endereço do GitHub Pages como padrão. Nenhuma URL escrita em widget.
- **Desenho:** o mesmo componente dos outros itens de cada menu, com ícone `lucide_icons_flutter`. Nenhum componente novo, nenhum literal novo.
- **Texto:** "Ajuda", no arquivo de textos da área. Rótulo de leitor de tela: "Ajuda, abre o site em outra janela".
- **Medição:** `help_open` com `source` (`account` ou `more_menu`), pelo evento gerado do catálogo.
- **Sem rede:** o item aparece sempre; abrir o site é do navegador.
- **Provas:** teste de widget dos dois itens (toque abre o endereço de `EnvConfig` e envia o evento certo), história no Widgetbook, imagens de referência dos dois menus nos dois temas.

## 11. Paralelo

- Onda 1: sozinha. Move arquivos e cria o esqueleto; é dona de `README.md`, `AGENTS.md` e da configuração do site.
- Ondas 2 a 5: em paralelo, cada uma numa pasta: 2 `arquitetura/` e `decisoes/`; 3 `comecar/`, `guias/` e `referencia/`; 4 `produto/`; 5 `ajuda/`. Nenhuma edita `README.md`, `AGENTS.md`, `docs/index.md` nem a configuração do site: cada uma entrega a lista das suas páginas no PR, e a onda 8 põe na navegação.
- A API roda em paralelo com as ondas 2 a 5.
- Onda 6: sozinha, depois da 1. Base do Design System: geradores, verificador, captura, catálogo publicado e páginas-piloto. É dona de `docs-site.yml` e de `ci-pr.yml` enquanto aberta.
- Onda 7: seis sessões em paralelo, depois da 6, uma por pasta de `docs/design-system/` (seção 12.8).
- Onda 8: sozinha. Navegação, índice e conferência cruzada.
- Onda 9: sozinha, depois da 6 e da onda 1 de `medicao-de-produto`. É a única que toca `lib/`.

## 12. Design System

### 12.1 O que existe e o que muda

Hoje `docs/design-system/` tem `tokens.md`, `componentes.md` (76 KB, 85 componentes em oito famílias), `graficos.md`, `padroes.md`, `acessibilidade.md`, `pendencias.md` e `marca/`. O texto foi escrito como plano da mudança `ds-cume`: componentes marcados "Novo" e "Refino", ondas, inventários a zerar. O código já passou dessa fase.

A documentação nova descreve o que existe, conferido contra `lib/core/theme`, `lib/core/widgets`, as histórias de `lib/widgetbook` e `openspec/contracts/design-tokens.json`. O texto antigo é fonte, não base.

### 12.2 Estrutura

```text
docs/design-system/
├── index.md                       # o que é, os princípios, como navegar
├── fundamentos/
│   ├── cor.md  tipografia.md  espaco.md  raio-e-traco.md
│   ├── profundidade.md  movimento.md  icones.md  marca.md
│   └── _gerado/                   # tabelas e amostras, saídas de ds_tokens.cjs
├── componentes/
│   └── <familia>/<componente>.md  # acoes, entrada, navegacao, dados, superficie, retorno, camadas, marca
├── graficos/
│   ├── gramatica.md               # anatomia, escala, cor, rótulos, interação, estados
│   └── <grafico>.md
├── padroes/                       # pagina, estados, formularios, numeros-e-texto, tabela-e-lista, filtros
├── conteudo/                      # vocabulario (CntTerm), tom, frases de abertura e caminhos
├── acessibilidade.md              # o piso e o roteiro por tela
├── contribuir.md                  # componente novo, variante, token, retirada, quem decide
└── pendencias.md                  # só o que continua aberto
```

As famílias e os nomes são os de hoje. A marca traz os SVG de `docs/design-system/marca/`, que ficam onde estão.

### 12.3 Página de componente

O modelo segue a anatomia das páginas do Carbon e do Material (uso, estilo, código, acessibilidade), numa página só:

1. **Para que serve**, em até duas frases.
2. **Imagem** nos dois temas e o link **Abrir no catálogo**.
3. **Anatomia:** as partes, numeradas.
4. **Variantes** e quando escolher cada uma.
5. **Estados:** repouso, foco, pressionado, desabilitado, carregando, erro, os que o componente tiver.
6. **Quando usar e quando não usar**, com o componente a usar no lugar.
7. **Conteúdo:** regra do texto que vai nele.
8. **Acessibilidade:** teclado, leitor de tela, alvo de toque, contraste.
9. **Tokens** que ele consome, com link para o fundamento.
10. **Código:** o arquivo em `lib/core/widgets`, a história em `lib/widgetbook` e um exemplo de até dez linhas.
11. **Relacionados.**

Seção sem conteúdo é omitida, menos as quatro primeiras, a 6 e a 8. O modelo fica em `docs/design-system/_modelo-componente.md`.

A página de gráfico usa o mesmo modelo, com os conjuntos de dados de teste no lugar das variantes: normal, um ponto, com lacuna, plano, com negativo, muitos pontos, valores ocultos, vazio, carregando.

### 12.4 Tokens gerados

`tool/docs/ds_tokens.cjs` lê `openspec/contracts/design-tokens.json` e grava em `fundamentos/_gerado/`:

- uma tabela por grupo do contrato (`palette`, `color`, `data`, `typography`, `space`, `radius`, `stroke`, `size`, `elevation`, `motion`, `opacity`, `chart`, `density`, `breakpoint`), com nome, valor no tema escuro e no claro;
- uma amostra SVG por cor, em `_gerado/amostras/`. SVG em arquivo, porque o GitHub remove estilo embutido do Markdown.

Sem `--update`, o script compara e falha se o gerado divergir do contrato. Roda no passo dos verificadores Node. As páginas de `fundamentos/` incluem as tabelas por link e trazem à mão só a explicação: para que serve cada papel e quando usar.

### 12.5 Imagens

`tool/docs/capture.dart`, executado com `flutter test tool/docs/capture.dart` (como `tool/design/publish_tokens.dart`), desenha as histórias do catálogo com as fontes do produto e grava em `build/docs-img/`:

- componentes e gráficos: `<familia>/<componente>-claro.png` e `-escuro.png`;
- telas, para a ajuda: `telas/<area>-390.png` e `-1440.png`, tema claro.

Fica fora de `test/` para não entrar nos grupos de teste da CI. Roda só no workflow do site, que copia a pasta para `/img`. As páginas citam o endereço do site; no GitHub aparece o link, não a imagem.

### 12.6 Catálogo publicado

`docs-site.yml` ganha um passo: `flutter build web -t widgetbook/main.dart` com o endereço-base de `/catalogo`, e a saída entra no mesmo artefato do site.

Antes de publicar, conferir no código e na aba de rede do navegador: o catálogo não inicia o Firebase, não chama a API e não mede. Ele usa `lib/widgetbook/catalog_*` e os dados de `lib/shared/showcase/`.

O link **Abrir no catálogo** usa o endereço da história. O formato é conferido na tarefa 6.5 e fica numa função só de `ds_check.cjs`, que também confere que a história existe.

### 12.7 Verificador

`tool/docs/ds_check.cjs`, no passo dos verificadores Node:

- todo `Cnt*` público com história (a lista de `tool/design/catalog_check.cjs`, que passa a exportá-la) tem exatamente uma página em `componentes/` ou `graficos/`;
- toda página cita um componente que existe;
- todo identificador `Cnt*` citado em `docs/design-system/` existe em `lib/`;
- toda página de componente tem as seções obrigatórias do modelo;
- nenhuma página fora de `docs/historico/` traz os marcadores do plano antigo ("— Novo", "— Refino").

Durante a onda 7, a primeira regra usa um inventário que só diminui (`tool/docs/ds-baseline.json`), zerado no fecho da onda.

### 12.8 Divisão da onda 7

| Sessão | Pasta | Volume |
|---|---|---|
| 7A | `fundamentos/` e `index.md` | 8 páginas e a marca |
| 7B | `componentes/acoes`, `entrada`, `navegacao` | cerca de 31 |
| 7C | `componentes/dados` | cerca de 26 |
| 7D | `componentes/superficie`, `retorno`, `camadas`, `marca` | cerca de 33 |
| 7E | `graficos/` | a gramática e uma página por gráfico do inventário |
| 7F | `padroes/`, `conteudo/`, `acessibilidade.md`, `contribuir.md`, `pendencias.md` | cerca de 15 |

O volume é o do índice de `componentes.md` de hoje. O número final é o da lista do verificador no dia da onda. Nenhuma sessão edita `ds-baseline.json`: a onda 8 o zera e confere.
