# 10. Medição de produto (Google Analytics 4)

Vale desde 01/01/2027 para toda entrega nova. O desenho completo está em `openspec/changes/medicao-de-produto/` (depois de arquivada, em `openspec/specs/product-analytics/spec.md`) e o guia de uso em `docs/guias/medicao.md`, criado na onda 1 daquela mudança.

## Regra

Nenhuma entrega que crie ou mude tela, camada, ação da pessoa ou Bloc está pronta sem a medição dela.

## Na proposta

Toda `proposal.md` em `openspec/changes/<id>/` tem a seção `## Medição`, com:

1. A pergunta de produto que a entrega quer responder e o número que se espera ver mudar.
2. As telas, camadas, eventos e propriedades que acrescenta ou altera, com os parâmetros.
3. Ou a frase `Sem medição nova:` seguida do motivo, quando nada que a pessoa vê ou faz muda.

## No código

1. O evento entra em `openspec/contracts/analytics-events.json` na mesma mudança, com `capability` e `since`. O Dart é gerado: `node tool/analytics/generate.cjs --update`. Nunca escreva nome de evento, de parâmetro ou de tela à mão.
2. Rota nova entra em `screens`. Painel, folha, diálogo e página sobreposta recebem `surface`. `CntSegmentedTabs` recebe `track`. Bloc ou Cubit novo entra em `tool/analytics/coverage.json` como medido ou dispensado, com o motivo.
3. Resultado de ação sai do tradutor da área (`lib/features/<área>/presentation/analytics/`), pelo `MeasureObserver`: um evento quando conclui, outro de nome diferente quando falha, uma vez por tentativa. Ação sem Bloc mede no ponto da ação.
4. Mudança de estado que não veio de uma escolha da pessoa não gera evento de ação.
5. Controle local novo (período, ano, ordenação, escala) ganha o próprio evento, `<controle>_change`, só com o parâmetro `value`.
6. O que a API faz para uma conta sem o app aberto (aviso, conteúdo gerado) é evento de origem `server` no mesmo catálogo, enviado pela API.
7. O tradutor e o teste dele, com `RecordingAnalytics`, vão no mesmo PR da funcionalidade.

## Nunca

- Valor em dinheiro, quantidade, preço, peso da posição, rentabilidade, texto digitado, mensagem de erro, URL, e-mail ou nome em qualquer evento, parâmetro ou propriedade. Contagens vão em faixas. Falha vai pelo tipo.
- `package:firebase_analytics` e `package:firebase_crashlytics` fora de `lib/core/analytics/data/`.
- Mensagem de erro no Crashlytics: o relatório leva o tipo e o rastro. Nada de `log()` com texto livre nem chave com valor.
- Medição em `domain/`, em `data/` ou dentro de `Widget.build()`.
- Medição ligada em desenvolvimento, teste, Widgetbook ou CI de PR. Só os builds de produção passam `--dart-define=ANALYTICS=on`.
- Parâmetro novo quando um existente serve. O GA4 tem 50 dimensões de evento e 25 propriedades de usuário.

## Antes do PR

```text
node tool/analytics/generate.cjs
node tool/analytics/check.cjs
```

Os dois comandos existem a partir da onda 1 de `medicao-de-produto`. Até lá, a seção "Medição" da proposta e a revisão cobram a regra.

## Depois do deploy

Conferir o evento no DebugView. Registrar no GA4 a dimensão nova que `node tool/analytics/check.cjs --console` listar. Marcar o evento-chave, se for um. Voltar ao relatório de Adoção duas e quatro semanas depois e anotar o que o número mostrou.
