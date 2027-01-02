# Criar um evento de medição

Para quem entrega tela, camada, ação ou Bloc novo. Ao fim, o evento está no catálogo, sai do app uma vez por ação e tem teste.

A regra é a [10](../../.agents/rules/10-product-analytics.md). Os dados da propriedade do Google Analytics estão em [Medição](medicao.md).

## Pré-requisito

- A pergunta de produto que o evento responde, escrita na seção `## Medição` da [mudança](mudanca-openspec.md).
- Nenhum dado proibido. Dinheiro, quantidade, preço, peso, rentabilidade, texto digitado, mensagem de erro, URL, e-mail e nome nunca saem do aparelho. Contagem vai em faixa. Ticker e classe do ativo podem sair.

## Passos

1. Procure no [catálogo](../../openspec/contracts/analytics-events.json) um evento ou parâmetro que já sirva. O GA4 limita o número de dimensões.
2. Acrescente o evento ao catálogo, com `name`, `capability`, `since`, `status`, `origin`, `when` e `params`. Use os vizinhos como modelo.

   | Novo | Onde entra |
   |---|---|
   | Rota | `screens` |
   | Painel, folha, diálogo ou página sobreposta | `surfaces` |
   | Bloc ou Cubit | [coverage.json](../../tool/analytics/coverage.json), como medido ou dispensado, com o motivo |

3. Gere o código. Os arquivos `.g.dart` não se editam à mão:

   ```bash
   node tool/analytics/generate.cjs --update
   ```

4. Traduza a ação em evento num arquivo de `lib/features/<área>/presentation/analytics/`. O modelo é [landing_measures.dart](../../lib/features/auth/presentation/analytics/landing_measures.dart): recebe a ação da tela e devolve um `CntEvents`, sem enviar nada.
5. Escreva o teste do tradutor com `RecordingAnalytics`. O modelo é [landing_measures_test.dart](../../test/features/auth/presentation/analytics/landing_measures_test.dart). Prove que sai um evento por ação, e nenhum quando o estado muda sem a pessoa.
6. Confira:

   ```bash
   node tool/analytics/generate.cjs
   node tool/analytics/check.cjs
   ```

Não chame `firebase_analytics` na tela. Só `lib/core/analytics/data/` conhece o SDK. Nada se mede em `domain/`, em `data/` nem dentro de `build()`.

## Depois do deploy

1. Liste o que falta registrar no Google Analytics:

   ```bash
   node tool/analytics/check.cjs --console
   ```

2. Registre as dimensões no console e anote em [registered.json](../../tool/analytics/registered.json).
3. Confira a chegada no [DebugView](medicao.md#ver-no-debugview). Se for evento-chave, marque-o no console.

## Como conferir

`check.cjs` termina com `Medição em dia`. No DebugView, o evento aparece uma vez por ação e só com os parâmetros do catálogo.

Conferido em 2027-01-02.
