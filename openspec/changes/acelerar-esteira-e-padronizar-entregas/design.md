# Plano de qualidade · Flutter

## Decisão

Atacar o tempo do caminho mais lento sem retirar provas. Manter os nomes dos checks exigidos na main, a validação em todo PR e o fallback completo no deploy. Não confiar em binários enviados pelo PR para assinar ou publicar. O [guia de entrega](../../../CONTRIBUTING.md) vale também para correções pequenas e código gerado. As [tarefas](tasks.md) distinguem o que entra nesta entrega das próximas etapas.

## Diagnóstico de 31/12/2026

Primeira coleta de 100 execuções do repositório via GitHub Actions. Duração em segundos de `createdAt` a `updatedAt` de execuções concluídas com sucesso, em ordem crescente, posição `ceil(p × n)`. Cancelamentos, erros e execuções abertas ficam fora dos percentis. São execuções, não PRs únicos.

| Workflow | n | Mediana | p90 |
|---|---:|---:|---:|
| PR | 47 | 400 | 459 |
| Publicação Web | 31 | 142 | 160 |
| APK | 2 | 835 | 889 |

Nos [oito sucessos mais recentes](https://github.com/brunoborghi/comprei-no-topo-app/actions/runs/52972234610) da coleta, de 52957261164 a 52972234610, a mediana da soma dos tempos dos jobs foi 1.642 s. O grupo de unidade mais lento levou de 302 a 417 s. O Android só aparece em três dessas oito execuções, com 194, 294 e 318 s. As duas execuções de APK são indicativas. O build Web de PR e o publicado diferem pela configuração da API.

Na base `3edcc6e` há 788 arquivos Dart de lib, excluídos `.g.dart` e `.config.dart`. São 78 acima de 500 linhas e 12 acima de mil. Priorizar `cnt_chart_plot.dart` (1.489), `data_stories.dart` (1.414), `cnt_theme.dart` (1.315) e `portfolio_api_datasource.dart` (1.287). Contagem orienta revisão, sem corte artificial. A arquitetura monitorada e as dez categorias de literais fora do tema estão zeradas. Há 42 ocorrências no inventário Material, todas em Widgetbook, e 12 exceções no catálogo. Não confundir amostras com telas publicadas.

## O que muda na execução

- Os arquivos são descobertos em disco. Os 22 testes de arquivo mais demorados da execução local em `ca16eb5` recebem peso em [slow-tests.json](../../../tool/ci/slow-tests.json). Para recalibrar, associar `testStart.test.id` a `testDone.testID`, somar os intervalos dos testes visíveis por `suiteID` e arredondar segundos. Publicar apenas caminhos relativos e pesos. Os demais recebem peso 4, uma estimativa que inclui a carga de arquivo.
- Distribuir em ordem decrescente, sempre no grupo de menor soma. Em `3edcc6e`, os 399 arquivos se distribuem em 63, 65, 65, 68, 69 e 69. As somas ficam entre 403 e 406. São pesos para ordenar, sem previsão de duração no Linux. Testar cobertura exata e inclusão de novos arquivos. Descobrir também os três arquivos exclusivos do Chrome. Validar o fim, os resultados, a ausência de ignorados e a presença dos arquivos nos relatórios. Preservar o grupo de imagem e a execução das tags de integração.
- Reutilizar o lockfile em análise e builds, habilitar o cache de build nos testes Gradle e comparar as quantidades dos inventários visuais com a base do PR. As diferenças de imagem continuam com tolerância zero. Os seis avisos de texto extenso do OpenSpec foram resolvidos conservando os cenários.

Os dois repositórios conferem o índice contra nomes de arquivos sensíveis e marcadores de chave privada, executam OpenSpec 2.4.1 estrito e consultam em paralelo os metadados independentes da CI anterior. A verificação de árvore, atualização com a main e último resultado continua obrigatória para reaproveitar o PR. Erro de consulta exige nova verificação.

## Medição e reversão

Metas propostas para os próximos 20 PRs aprovados com a mesma matriz, mediana ≤ 320 s e p90 ≤ 390 s. Publicação com p90 no máximo igual ao inicial na Web. Medir mais APKs antes de fixar meta Android. Acompanhar também falhas, cancelamentos, fila do primeiro job e soma dos segundos em runner. A amostra de oito detalha o custo inicial, não o faturamento. Revisar a divisão se a mediana da soma crescer acima de 15% ou a fila anular o ganho.

```sh
gh run list --workflow ci-pr.yml --event pull_request --limit 100 --json databaseId,createdAt,startedAt,updatedAt,headSha,conclusion
gh run view <id> --json jobs
```

Comparar execuções com mesma revisão de workflow e identificar cache frio, novas suítes e concorrência. Uma execução verde comprova o funcionamento. Só a série permite concluir sobre tempo. Se houver perda de cobertura, bloquear o merge e corrigir. Se a divisão piorar, reduzir a matriz e manter a descoberta e os relatórios. Reverter via PR, sem tocar em produção, segredos ou banco.

## Primeira medição e ajuste do Android

A [primeira execução do PR](https://github.com/brunoborghi/comprei-no-topo-app/actions/runs/52993582794) foi aprovada em 386 s. O maior grupo de unidade terminou em 267 s. O Android levou 365 s, dos quais 316 s no Gradle e 17 s salvando um cache ausente. Soma de jobs de 2.165 s. Só três referências recentes incluem Android, com mediana da soma de 1.825 s. A diferença de 18,6% pede acompanhamento. A suíte passou com 7.467 testes de unidade e widgets, 312 de imagem, 8 de integração e 4 de navegador, além dos testes Kotlin.

O [isolamento do cache do GitHub](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#restrictions-for-accessing-a-cache) impede que um novo PR aproveite o cache salvo por outro. O [workflow Android](../../../.github/workflows/ci-android.yml) continua obrigatório em cada CI e usa execução paralela do Gradle. Também executa em push na main apenas ao mudar sua definição ou o build Gradle, para preparar o cache compartilhado sem credenciais de assinatura. Contabilizar esse custo separado. Nenhuma execução depende de acerto no cache. A segunda execução do mesmo PR pode reutilizar o cache privado. Medir também um PR novo após merge antes de atribuir ganho ao compartilhamento.

## Limite do controle

Uma regra no próprio repositório também pode ser editada por quem propõe o PR. Nomes de check estáveis não comprovam sozinhos o conteúdo executado. Revisar separadamente alterações em workflows, verificadores, referências, permissões ou exceções. Avaliar verificação gerenciada fora do ramo proposto com o mantenedor, sem impor um segundo revisor no fluxo individual. Um resultado sintético não encerra homologação em conta ou aparelho real.
