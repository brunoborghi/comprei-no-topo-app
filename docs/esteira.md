# Esteira de CI e deploy

Para quem entrega código neste repositório ou em `comprei-no-topo-api`. Diz como medir a esteira, o que fazer quando a `main` quebra e quais são os números de partida da mudança `esteira-rapida`.

## Medir

```bash
node tool/ci/measure.cjs
node tool/ci/measure.cjs --repo brunoborghi/comprei-no-topo-api
```

Precisa do `gh` autenticado. Opções: `--workflow` (padrão `ci-pr.yml`), `--limit` (execuções lidas, padrão 100), `--jobs` (quantas delas têm os jobs lidos, padrão 30) e `--json`.

O que sai:

- execuções por conclusão, com a duração média;
- duração da execução aprovada: mediana, percentil 90 e máximo;
- execuções por ramo, que mostra quantas vezes um PR rodou a CI;
- espera por máquina: início do job menos criação do job;
- duração por job, e a diferença entre o grupo mais lento e o mais rápido da mesma execução;
- jobs com falha.

A espera é contada a partir da criação do job, não da execução. O job final só é criado quando os outros terminam; contar a partir da execução daria a ele a duração da CI inteira como espera.

## Quando a `main` quebra

Depois de cada merge, o deploy confere se o código é idêntico ao que a CI do PR aprovou. Se não for, roda a CI inteira antes de publicar.

- Se essa verificação falha, nada é publicado e o job `alert` abre uma issue com o rótulo `main-quebrada`, o commit e o link da execução. Se já houver uma aberta, ele comenta nela.
- Quando a verificação de um merge posterior passa, o mesmo job fecha a issue.
- Execução cancelada não muda nada.

Com a issue aberta: abrir a execução, achar o job que falhou e corrigir num PR. Enquanto ela estiver aberta, a produção continua na última versão verificada.

O aviso só age na `main`. A lógica está em `tool/ci/main-alert.cjs`, com teste. Foi provada em 02/01/2027 num ramo descartável, nos dois sentidos.

## Linha de base de 02/01/2027

Antes de qualquer mudança da `esteira-rapida`. 200 execuções de `ci-pr.yml` por repositório, jobs lidos de 120.

### App

| Medida | Valor |
|---|---|
| Aprovadas, com falha, canceladas | 135, 23, 41 |
| Execução aprovada | mediana 533 s, percentil 90 682 s, máximo 806 s |
| Execuções por ramo | mediana 2, percentil 90 5, máximo 6 |
| Espera por máquina | mediana 3 s, percentil 90 21 s, máximo 321 s |
| Diferença entre os grupos de teste | 85% |

| Job | Mediana | Percentil 90 | Máximo |
|---|---|---|---|
| Unit & Widget Tests (cada grupo) | 357 s | 547 s | 731 s |
| Android Widget Tests | 274 s | 341 s | 427 s |
| Typed Responses & Chrome | 112 s | 128 s | 169 s |
| Production Web Bundle | 109 s | 122 s | 130 s |
| Reference Images | 97 s | 139 s | 214 s |
| Contracts & Analyze | 63 s | 72 s | 85 s |

Jobs com falha, fora o job final: Reference Images 17, Contracts & Analyze 3, Unit & Widget Tests 3, Android Widget Tests 1.

### API

| Medida | Valor |
|---|---|
| Aprovadas, com falha, canceladas | 167, 6, 27 |
| Execução aprovada | mediana 322 s, percentil 90 428 s, máximo 734 s |
| Execuções por ramo | mediana 2, percentil 90 4, máximo 5 |
| Espera por máquina | mediana 6 s, percentil 90 19 s, máximo 272 s |

| Job | Mediana | Percentil 90 | Máximo |
|---|---|---|---|
| Build, Format & Unit Tests | 290 s | 404 s | 700 s |
| Integrations (cada grupo) | 220 s | 285 s | 428 s |

### Leitura

- A fila de máquinas não é gargalo: a espera é de segundos. A assinatura de um plano com mais jobs simultâneos não encurtaria o PR hoje.
- No app, o tempo do PR é o do grupo de teste mais lento.
- As imagens de referência respondem pela maior parte das falhas do app.

Conferido em 2027-01-02.
