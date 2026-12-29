# E07 · Consulta fiscal por sessão

Preservar as quatro operações de [OpenAPI](../../../contracts/openapi.yaml), valores, nulos, máscara, exercícios, ajustes, simulação, exportação e reconciliação. O servidor mantém a autoridade sobre a apuração. O app usa o mesmo cliente HTTP autenticado e um repositório por sessão.

- Ao mudar o ano durante uma leitura ou reconciliação, cancelar a requisição substituída e descartar a resposta tardia, inclusive em erro.
- Conferir ano, exercício, revisão, corte e sequência dos períodos. Uma divergência torna indisponível o relatório completo.
- A reconciliação fica vinculada ao ano e à revisão abertos e envia o conteúdo original. A falha não reaproveita o relatório anterior.
- Uma simulação não grava. Um ajuste em voo não é repetido, e sua resposta não altera uma nova consulta. Conflito de versão exige recarga.
- Ao sair ou trocar a sessão, invalidar dados e ações pendentes. Não expor resultado ou erro privado ao próximo titular.

## Verificação

| Caso | Evidência esperada |
|---|---|
| [Concorrência e sessão](../../../../test/features/explore_fire_tax/tax_report_bloc_test.dart) | Consulta substituída cancelada, painel antigo inerte, estado descartado na revogação, ajuste tardio sem confirmação e resposta inválida indisponível |
| [Informe e valores](../../../../test/features/monthly_sales_band_test.dart) | Corpo original no POST, inclusive espaços, e nulos preservados nos limites de vendas |
| [Tela e documentos](../../../../test/features/tax_workspace_test.dart) | Leitura anual e mensal, máscara, PDF, simulação e ajustes em 320, 390, 800 e 1.280 px |
| [Amostra da API](../../../../test/features/e01_contract_test.dart) | Ano incompleto até março, três períodos e modelo vinculado à mesma revisão |

A [regra de arquitetura](../../../../docs/arquitetura-e-design.md#consulta-fiscal-da-e07) descreve o limite de cada camada. A [verificação conjunta](../../../../tool/contracts/README.md) usa dados sintéticos. Para reverter só este recorte, retornar ao app `bbf2ede`. Não há conversão de dados.

## Resultado local em 26/12/2026

Foram aprovados 66 testes focados. A análise estática terminou sem apontamentos. Na suíte completa passaram 1.390 testes unitários e de widgets e oito integrações. As oito integrações passaram tanto com os exemplos versionados quanto com as capturas novas da API. Os testes focados e as duas execuções não são somados aos totais.

A comparação HTTP confirmou 86 rotas e 58 operações públicas. Os 11 testes do comparador passaram. A referência perdeu apenas a dependência fiscal de Dio na apresentação. O aceite geral da E07 permanece aberto.
