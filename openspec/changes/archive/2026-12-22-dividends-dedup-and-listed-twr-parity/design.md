# Design: Deduplicação de Proventos e Paridade de Rentabilidade TWR das Classes Listadas

## Context

See `proposal.md` for motivation. The BFF already builds `dividendsSummary` and listed-class TWR from corporate events cached in `market_corporate_events/{ticker}`. Three gaps remain:

1. `MarketProxyService.GetCorporateEventsAsync` merges Yahoo, Brapi and B3 with key `kind_exDate_amount`. A one-day `exDate` drift keeps both copies.
2. FII cross-source cleanup only drops CVM when another source shares the same `exDate` month. CVM uses month-end of the reference date; B3 uses `lastDatePrior`. When those months differ, both events survive.
3. `ReplayDividendsAndEntry` (asset TWR) sums every corporate event and never calls the FII month filter used by the ledger and by `ComputeListedClassTwrPct`.

On the Flutter side, `DividendsLedgerCubit` maps every BFF entry to `status: 'Pago'`. The page then cannot separate `Anunciado` from `Recebido`. The 21/12/2026 screenshot shows `Anunciado R$ 0,00` while PETR4 December `1.210` matches an Investidor 10 `A Receber` dividend.

Renda Fixa and Previdência already sit close to the reference wallet. Listed-class `Rent.` does not. FIIs at **+61%** vs **+20%** is consistent with monthly yield counted twice inside the TWR quota.

## Goals / Non-Goals

**Goals:**
- One canonical cash-event series per ticker, used by cache write, cache read, ledger and TWR.
- Preserve BFF `Pago` / `A Receber` through the Flutter ledger.
- Recompute listed-class `profitabilityPct` only after the canonical series is in place.
- Validate the real wallet against the Investidor 10 class headers and 2026 dividend CSV.

**Non-Goals:**
- Importing Investidor 10 dividend CSVs. Proventos continue to be derived from trades plus market events.
- Changing Renda Fixa daily TWR, Previdência curve TWR or Tesouro PU TWR, unless validation shows a regression.
- Matching Investidor 10 to the cent on Stocks EUA before PTAX, withholding and monthly closes are confirmed on the same reconcile.
- Replacing the monthly listed TWR with a full daily TWR.

## Decisions

### 1. Canonical event identity lives in the domain, not only at merge time
- **Decision:** Introduce a pure canonicalizer that receives the raw event list of one ticker and returns one event per economic payment.
  - Cash kinds: `dividend` and `jcp`.
  - Source rank: `b3` > `brapi` > `yahoo` > `cvm`.
  - Stocks/BDRs: same `kind` and `exDate` within 3 calendar days, and `amountPerShare` within 1% or R$ 0.01, collapse to the higher-ranked source. Distinct amounts on the same day stay distinct, because `B3SA3` can pay two JCP legs together. Distinct `paymentDate` values also stay distinct, because `PETR4` can pay two equal JCP installments from the same `exDate`. The ledger date and `Pago`/`A Receber` status use `paymentDate` when the official B3 supplement provides it.
  - FIIs: collapse to one rendimento per competence. Competence is the `paymentDate` month when present, otherwise the `exDate` month. If two amounts differ, keep the B3 amount.
- **Rationale:** The cache can already contain duplicates written before this change. Canonicalizing on read and again inside consolidation repairs stale documents without waiting for TTL expiry.
- **Alternative considered:** Only tighten the merge key in `MarketProxyService`. Rejected because reconcile can still consume a 24h cache written by the old key, and asset TWR would keep summing duplicates.

### 2. Apply the canonicalizer at write, read and replay
- **Decision:**
  - Persist the canonical list in `market_corporate_events/{ticker}` after merge and after the admin CVM merge.
  - Canonicalize again when `GetCorporateEventsAsync` returns a cached list.
  - `BuildDividendsConsolidatedSummary`, `ComputeListedClassTwrPct` and `ReplayDividendsAndEntry` all consume the canonical list. Remove the asset-level exception that replays raw events.
- **Rationale:** Ledger, class TWR and asset TWR must move together. A heatmap that looks right while `Rent.` stays inflated would hide the bug.
- **Alternative considered:** Deduplicate only in the Flutter cubit. Rejected because the BFF TWR would remain wrong and the cubit is skipped when `dividendsSummary.entries` is populated.

### 3. Flutter trusts BFF status and does not re-derive income when the ledger exists
- **Decision:** Map `ConsolidatedDividendEntry.status` into the ledger transaction. `computeSummary` and the heatmap include only `Pago` rows dated on or before today. `A Receber` feeds `Anunciado` and future estimated bars. Keep the events fallback only when the BFF ledger is absent; that fallback must use the same FII competence collapse and must not mark future payments as `Pago`.
- **Rationale:** The screenshot bug is a client status overwrite, independent of source duplication.
- **Alternative considered:** Hide future months only in the KPI formula. Rejected because the heatmap would still show unpaid PETR4/BTLG11 as received.

### 4. Listed-class TWR is recalibrated after dividends, not before
- **Decision:** After canonical dividends land, reconcile the real wallet and compare `FIIs`, `Ações BR` and `Stocks EUA` `Rent.` with the Investidor 10 headers. Only then adjust monthly closes, split detection, PTAX or class cash-flow handling if a residual gap remains. Keep `variationPct` as the simple return on remaining cost.
- **Rationale:** A large part of the FII gap is expected to disappear with dividend dedup. Tuning TWR first would bake the duplicate yield into the formula.
- **Alternative considered:** Switch listed classes to Modified Dietz immediately. Rejected because the product already committed to TWR with reinvested dividends, and Dietz would not explain the 2x heatmap.

### 5. Acceptance uses the real wallet, with two tiers
- **Decision:**
  - Hard checks after reconcile: no FII ticker-month near 2x (`HGRU11` Jun–Dec 2026 = `361`, not `722`); `Recebido 2026` excludes `A Receber`; `VGIP11` remains aligned.
  - Soft checks: class `Rent.` for FIIs, Ações BR and Stocks moves toward the Investidor 10 headers. Remaining Stocks/Ações gaps are recorded with the residual cause (missing event, close series, FX) instead of forcing a numeric match in the first patch.
- **Rationale:** Investidor 10 is the user's comparison baseline, but its class TWR internals are not fully specified. Dividend identity is objectively testable from quantity × official amount.

## Risks / Trade-offs

- **[Two legitimate FII payments in the same competence]** → Collapse only cash rendimentos of FIIs. Amortization or extraordinary distributions with a different `kind`/label stay separate. If a real double payment appears, the B3 payload remains the source of truth and the competence rule can be relaxed for that label.
- **[Stale Firestore cache after deploy]** → Canonicalize on read and on reconcile, then rewrite the cache. Do not rely on the 24h TTL alone.
- **[Flutter fallback still used if `entries` is empty]** → Keep fallback, but apply the same competence collapse and status rule. Prefer making reconcile always persist a non-empty ledger for a wallet with listed positions.
- **[Ações/Stocks `Rent.` still diverge after dividend repair]** → Treat as a follow-up measurement in the validation task, not as a reason to delay the dividend fix.
- **[`entries` capped at 500]** → Out of scope unless the real ledger truncates 2026 rows. Validation should confirm the 2026 heatmap tickers are present in `entries`.

## Migration Plan

1. Ship API canonicalizer, replay unification and tests.
2. Ship Flutter status mapping and received/announced split.
3. Run official market sync for the wallet tickers, then `POST /api/v1/portfolio/reconcile`.
4. Compare class headers, `Recebido 2026`, and heatmap rows for `HGRU11`, `VISC11`, `XPLG11`, `VRTA11`, `BTLG11`, `VGIP11`, `PETR4`, `VALE3`, `TRXF11`, `GARE11`.
5. Rollback is the previous API/app revision plus a new reconcile. Cached events can be resynced; user transactions are untouched.

## Open Questions

- After dividend repair, how much of the Ações BR and Stocks EUA `Rent.` gap remains? That answer belongs to the real-wallet validation task and does not block the dividend identity work.
