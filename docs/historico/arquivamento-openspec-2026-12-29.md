# Arquivamento das mudanças OpenSpec em 29/12/2026

Foram arquivadas 70 mudanças em `openspec/changes/archive/2026-12-29-<nome>/`. Arquivar encerra o acompanhamento da mudança. Não aprova homologação: as caixas abertas continuam abertas nos `tasks.md` arquivados.

## Onde ficou o que falta

- `openspec/changes/homologacao-financeira-fiscal/`, em `comprei-no-topo-api`: carteira real, documentos independentes, custo, reversão e fiscal.
- [homologacao-carteira-real](../../openspec/changes/homologacao-carteira-real/tasks.md): Travessia, tela e CSV com a carteira real.
- [acessibilidade-em-aparelho](../../openspec/changes/acessibilidade-em-aparelho/tasks.md): aparelho, leitor de tela e pessoas.

## Separação por repositório

No mesmo dia, o OpenSpec passou a ser um por repositório. A regra está em [project.md](../../openspec/project.md), seção 2. As especificações `portfolio-api-and-persistence`, `market-data-pipeline`, `dividend-coverage`, `domestic-reconciliation`, `international-income` e `financial-acceptance` foram para a API. O que nelas era do app está em `portfolio-client`. Os arquivos das mudanças antigas continuam aqui e citam os nomes da época.

## Requisitos ajustados antes de arquivar

O app mudou depois que algumas mudanças foram escritas. O texto original está no histórico do git.

| Mudança | Ajuste | Motivo |
|---|---|---|
| `stage-2-07-admin-dividends` | Arquivada sem aplicar o requisito | A E03 encerrou a prévia e a confirmação de proventos: a API responde 410 |
| `improve-portfolio-ux`, `ux-phase-3-core-journeys` | Saíram a revisão e a gravação global pela administração | Mesmo motivo |
| `improve-portfolio-ux` | Abas em uma linha com rolagem; temas grafite sóbrio e claro neutro | `ux-experiencia-clara` e `ds-cume` |
| `stage-2-24-integrated-closure` | Patrimônio e rentabilidade em blocos separados | `ds-cume` e `termos-de-mercado` |
| `portfolio-profitability-twr-engine` | Nomes "Resultado" e "Rentabilidade"; origem do número segue as mudanças de rentabilidade | `rentabilidade-estimada-por-ativo` e `paridade-rentabilidade` |
| `retornos-cripto-e-desdobramentos` | O bloqueio por lançamento sem evento vale dentro da faixa coberta pelo feed | `paridade-rentabilidade` |
| `rentabilidade-estimada-por-ativo` | "Origem da rentabilidade por ativo" entra como requisito novo | Não existia na especificação principal |
| `paridade-rentabilidade` | Atualiza também o requisito antigo do cabeçalho de classe | Os dois se contradiziam |
| `ux-experiencia-clara` | Saíram os temas e o menu de preferências | A especificação principal já tem texto mais novo |
| `ux-experiencia-clara` | Saiu "Correlação sob demanda" | A matriz aparece aberta no app |
| `ux-experiencia-clara` | Navegação, Magic Number, Simulador FIRE e faixa de indicadores com os nomes atuais | `termos-de-mercado` e a página Travessia |

## Limites desta revisão

Foram comparados com o app os requisitos que se contradiziam entre si ou citavam nomes, temas e telas que mudaram. Os demais requisitos das 34 mudanças antigas entraram como estavam escritos, sem conferência um a um com o código. Se um deles divergir do app, vale abrir uma correção da especificação.

## Arquivos locais fora do git

O git move só o que está versionado. Quem tem evidências financeiras locais em `openspec/changes/stage-2-14*/` continua com elas na pasta antiga. O `.gitignore` protege os dois caminhos. Para os scripts de conferência voltarem a encontrá-las, mova os arquivos para a pasta arquivada correspondente.
