## 1. API e contrato

- [x] 1.1 Testar a consulta com relógio fixo e fonte controlada, cobrindo titular, revisão, filtros, lacunas e cursores.
- [x] 1.2 Extrair handler e porta preservando cálculo, leitura e respostas HTTP.

## 2. Flutter

- [x] 2.1 Separar filtros, página, repositório, CSV e gravação.
- [x] 2.2 Ligar LedgerBloc ao painel com cancelamento e isolamento por sessão.
- [x] 2.3 Validar respostas atrasadas, cursor, privacidade, navegação e equivalência do CSV.

## Evidência local

Na revisão da E04, 22 testes .NET selecionados de consulta, contrato e acesso passaram em Release. O teste HTTP confirmou identidade, filtros inválidos, cache privado, exportação e o retorno 409 para um cursor de outra consulta.

Passaram 38 testes Flutter de `ledger_bloc_test.dart`, `ledger_panel_test.dart` e `stage23_acceptance_test.dart` com as amostras sintéticas da E01. Eles exercitam filtros fora de ordem, cursor concorrente, perda de sessão, troca de máscara, fechamento do painel, teclado, CSV e restauração. Os cenários responsivos foram exercitados em 360, 390, 768, 1.200 e 1.440 px nos dois temas. A análise estática e a validação estrita do OpenSpec passaram.

As evidências do ciclo integrado e da publicação são registradas no plano central.
