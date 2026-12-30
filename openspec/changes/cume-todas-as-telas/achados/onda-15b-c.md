# Achados da onda 15b, frente C (telas)

30/12/2026.

## Conferir

- **DY na lista, nos fundos e nos filtros (15b.13).** Esses três já usavam uma casa antes da onda 10, como `onda-10.md` diz. Só o comparador usava duas. A tarefa pede duas nos quatro, e foi o que entrou. Se a intenção era só desfazer a onda 10, bastam duas casas no comparador: saem `this == dy` em `explore_asset_list.dart` e `CntFormat.percent` no DY de `explore_filters.dart`.
- **Valor de mercado.** Está só no comparador. São duas casas, com a unidade automática da onda 10: "R$ 233,09 bi", e "R$ 4,20 mi" abaixo de um bilhão. Antes da onda 10 era sempre "bi", e uma empresa pequena aparecia como "0,00 bi".
- **Liquidez** no comparador continua com uma casa: R-06 não a cita.

## Para o núcleo

- **`ScreenFactory.fireProjectionService`**, em `lib/core/di/injection.dart`, ficou sem uso. A página lê a projeção do `FireSimulatorCubit`.
- **Duas casas em valor compacto.** `CntFormat.brlCompact` só tem uma. `exploreMarketCap`, em `explore_page_comparison_metrics.dart`, cobre a falta.

## Fora desta tarefa

- "neste dispositivo" continua em `lib/features/ai_import_export/presentation/widgets/smart_import_tab.dart`, em dois textos. A resposta R-03 cita só a conta.
- As boas-vindas paradas com movimento reduzido continuam em `auth_welcome_overlay.dart`, para o catálogo. O app não chega mais a elas.
- `FireSimulatorPage` ainda soma o saldo dos ativos no `build` quando a carteira não traz o resumo. Não é projeção nem Magic Number.
- As alturas 460, 540 e 380 das velas seguem escritas na tela (ME-11).
