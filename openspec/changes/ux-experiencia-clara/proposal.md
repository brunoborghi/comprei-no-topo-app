# Experiência clara: linguagem, leitura e confiança na Web e no App

## Why

A auditoria de 27/12/2026 percorreu os 11 destinos do investidor em sete larguras. A base visual está madura: hierarquia tipográfica, temas, foco em números e refluxo a 200% funcionam. O que atrapalha o uso é a **leitura**.

- **A tela fala como o sistema.** "TWR diário · com RDB · Estimado", "Índice HHI 845" e "n=22" aparecem sem dizer o que significam nem se o resultado é bom.
- **Alguns estados afirmam o que o app não sabe.** Com o serviço fora do ar, o selo continua "Ao vivo (7s)". Uma classe sem preço mostra "R$ 0,00". Uma carteira vazia mostra "Concentração 0,0%" em verde.
- **A mesma ação tem vários nomes.** Lançar, Lançamento Rápido, Registrar Lançamento, Aportar e Novo lançamento abrem o mesmo formulário.
- **O dado principal disputa espaço com o secundário.** O patrimônio se repete na primeira tela, e a lista de ativos destaca a data da cotação acima do nome.

Evidências com arquivo e linha em [auditoria.md](auditoria.md). Textos propostos em [linguagem.md](linguagem.md).

## What Changes

- **Estados honestos** (P0). Vazio, parcial, falha e desatualizado ganham apresentação própria em todas as telas. "Ao vivo" passa a depender da última resposta válida.
- **Vocabulário único.** Um catálogo central (`CntTerm`) guarda nome, forma curta, termo técnico e explicação. O nome comum vem primeiro e o técnico continua visível na ajuda e pesquisável.
- **Ajuda no contexto.** Um componente explica cada indicador em até três frases: o que é, como ler e em que se baseia.
- **Mensagens de erro humanas.** Uma tradução única por tipo de falha. Nenhum texto do servidor, código HTTP ou nome de infraestrutura chega à tela.
- **Leitura por prioridade** em cada tela, com regras para celular, tablet e desktop.
- **Comparação justa entre anos** de proventos, pelos mesmos meses. É o único cálculo que muda.
- **Datas em português** nos gráficos e seletores ("dez/2026" no lugar de "2026-12").

Fora do escopo: cálculos financeiros, contratos da API, Firestore, rotas, ordem dos destinos, paleta e tipografia. Os textos que vêm prontos da API ficam registrados como dependência.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- `shell-and-design-system`: vocabulário, ajuda, erros, estados, datas, navegação e abas.
- `portfolio-overview`: quatro indicadores vigentes, ordem de leitura e bloco de mercado.
- `assets-and-custom-curves`: linha de posição, Raio-X e formulário de registro.
- `dividends-and-ledger`: resumo de proventos, comparação justa entre anos e extrato.
- `risk-and-cerrado`: risco lido por pergunta, com faixas em palavras.
- `live-market-and-news-focus`: selo de atualização, cabeçalho da cotação e resumo por IA.
- `explore-fire-and-tax`: independência financeira, ações nomeadas e contexto do imposto.

## Impact

- **Código:** apresentação em `lib/features/**/presentation`, componentes em `lib/core/widgets`, `lib/core/navigation/app_destination.dart` e um novo catálogo em `lib/core/copy`. Tradução de falhas em `lib/core/error`.
- **Testes:** buscas por texto precisam acompanhar os novos nomes. O Widgetbook ganha os casos novos.
- **Specs desatualizadas:** a especificação ainda exige um quarto indicador "Score Fundamentalista" que o app não mostra. Também descreve um tema claro em papel quente, mas os tokens publicam branco. Esta proposta alinha os textos ao produto.
- **Refatoração em curso:** `origin/refactor/architecture-hardening` altera 167 arquivos, 17 deles na apresentação de Explorar, FIRE e IR. A implementação começa depois dessa integração, conforme [tasks.md](tasks.md).

## Relação com propostas abertas

| Proposta | O que já cobre | O que esta acrescenta |
|---|---|---|
| `improve-portfolio-ux` | Envio de operação, estados DS03 e DS05, transferência | Texto e apresentação desses estados em cada tela |
| `ux-phase-1-transaction-integrity` | Integridade e reconciliação do envio | Nada muda nesse fluxo |
| `ux-phase-3-core-journeys` | Bases, cobertura e períodos corretos | Como esses dados são nomeados e explicados |
| `ux-phase-4-navigation` | Busca, retorno e hierarquia do menu | Só nomes. Ordem, grupos e rotas permanecem |
| `ux-phase-5-accessibility-quality` | Teclado, leitor de tela e aparelho físico | Reaproveita o roteiro e soma as tarefas de compreensão |

As pendências de validação dessas propostas continuam nelas. Não foram copiadas para cá.
