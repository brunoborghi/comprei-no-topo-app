# Proposal: Textos na largura toda e Imposto de Renda alinhado

## Why

Todo texto corrido parava em 680 px. Em tela larga, um aviso ou uma nota que caberia em uma linha quebrava em duas ou três, ao lado de espaço vazio. No Imposto de Renda, o mesmo limite deixava os valores longe da borda do cabeçalho e abria um vão no resumo para a declaração.

## What Changes

- Aviso, ajuda, nota, explicação e frase de abertura usam a largura toda da área.
- A largura de leitura de 680 px fica só na leitura longa: análise e resumo da IA, carta, tese e resumo de notícia. Lista de caminhos, linha de marco e formulário de coluna única não mudam.
- Imposto de Renda: os valores de cada modalidade vão até a borda. O resumo para a declaração tem duas colunas completas. A marca de conferido fica na altura do cabeçalho do registro.
- `CntDisclosure` ganha `leading`, para um controle antes do botão que abre.
- A conferência das telas passa a acusar o texto curto preso na largura de leitura.

Decisão do responsável em 01/01/2027.

## Medição

Sem medição nova: a mudança é só de largura e alinhamento. Nenhuma tela, ação ou estado novo.

## Impact

- **App:** `lib/core/widgets/` e as telas que usavam `CntReadingWidth` em texto curto.
- **Contrato, API e dados:** nenhuma mudança. `readingMax` continua 680 em `design-tokens.json`.
