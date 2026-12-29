# Cobertura e revisões · 23/12/2026

## Leitura sombra

Um único ticker sintético. A compra mais antiga tem ID zz-oldest, custa R$ 1.000 e é a última na ordem de ID. Cada outra compra custa R$ 10 por unidade. Para N positivo o oráculo independente é N unidades e 1.000 + 10 × (N − 1) reais. A coluna antiga simula Take(5000) sobre a mesma leitura ordenada. Não houve execução de escrita da versão anterior. A tolerância é zero para estes valores inteiros.

| Movimentos | Soma com corte em R$ | Investido integral em R$ | Unidades | Páginas do livro | Checagens entre páginas | JSON em bytes | ms locais |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 1 | 0 | 364 | 226.21 |
| 149 | 2480 | 2480 | 149 | 1 | 0 | 63049 | 120.74 |
| 150 | 2490 | 2490 | 150 | 1 | 0 | 63427 | 65.28 |
| 151 | 2500 | 2500 | 151 | 1 | 0 | 63791 | 43.29 |
| 249 | 3480 | 3480 | 249 | 1 | 0 | 101461 | 55.25 |
| 250 | 3490 | 3490 | 250 | 2 | 1 | 101843 | 70.71 |
| 251 | 3500 | 3500 | 251 | 2 | 1 | 102226 | 67.16 |
| 499 | 5980 | 5980 | 499 | 2 | 1 | 197459 | 92.58 |
| 500 | 5990 | 5990 | 500 | 3 | 2 | 197842 | 117.86 |
| 501 | 6000 | 6000 | 501 | 3 | 2 | 198207 | 111.10 |
| 4999 | 50980 | 50980 | 4999 | 20 | 19 | 1925526 | 1217.37 |
| 5000 | 50990 | 50990 | 5000 | 21 | 20 | 1925907 | 1147.09 |
| 5001 | 50000 | 51000 | 5001 | 21 | 20 | 1926290 | 1016.82 |
| 20000 | 50000 | 200990 | 20000 | 81 | 80 | 7685958 | 11148.63 |

Em 5.001, o recorte contém 5.000 unidades e perde R$ 1.000. Em 20.000, perde 15.000 unidades e R$ 150.990. O recorte depende da chave e do conjunto. Não presumir que o documento ignorado seja sempre o mais antigo.

## Transições verificadas no emulador

| Origem e ação | Revisão resultante | Projeção e efeito |
|---|---:|---|
| Sem documento de controle | 0 lógica | legacy. A leitura conta todos os registros e não cria estado na nuvem |
| Massa com revisão 17 e uma data vazia | 17 | 1 inválido em 5.001. A leitura integral falha. Nenhuma publicação |
| Correção da massa e reconcile | 18 | Resumo 18, 5.001 unidades, R$ 51.000 |
| Exclusão de compra de R$ 10 | 19 | Resumo 19, R$ 50.990. O reset baseado em 18 falha |
| Reinserção direta sem incrementar a revisão | 19 | Estado pendente. GET e reset da leitura anterior recusados |
| Nova conciliação | 20 | Projeção refeita antes de liberar o reset |
| Reset da massa sintética | 21 | Backup de 5.001 movimentos, carteira vazia, contador preservado |

O teste de fronteira troca a revisão 17 por 18 após o primeiro bloco de 250. Não requisita o segundo bloco. Um teste independente injeta livro 18 com projeção 17 e o leitor recusa. Esses dois casos usam simulação determinística. Os conflitos antes de gravar e a escrita direta foram exercitados no emulador.

## Custo e condições

[coverage.json](coverage.json) contém um GET por dimensão com relógio iniciado antes do caso de uso e encerrado após a serialização em UTF-8. Inclui chamadas gRPC ao emulador local, mapeamento, consolidação legada e JSON. Sem autenticação, HTTP externo, compressão ou renderização. Não interpretar como p95. A [linha de base 01](../2026-12-29-stage-2-01-contracts/medição-base.md) usa repositório em memória e outra distribuição de compras.

As páginas e verificações são derivadas da cardinalidade e do tamanho de página. Para N movimentos e demais coleções vazias, o modelo tem 3 leituras pontuais, 4 consultas vazias, floor(N/250)+1 consultas do livro e floor(N/250) verificações adicionais da revisão. Com 20 mil são 168 operações lógicas por varredura, sem tentativas adicionais. Uma escrita baseada em leitura completa repete a varredura para validar o conjunto antes de gravar. Contar também mutações de documentos, exclusões e dois documentos de controle/projeção quando aplicável. Não confundir operações com documentos faturados.

Cada GET direto dos clientes pode buscar um documento extra por coleção limitada para detectar excesso. Os limites de retorno permanecem iguais. Listeners podem gerar novas leituras. Não houve acesso ao banco de produção nem medição de faturamento.
