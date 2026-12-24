# Design: Conciliação administrativa de proventos por fonte

## Context

See `proposal.md` for motivation. Today `/admin` shows API health and `DumpsHubTab`. `GET /api/market/events` returns the merged cached series. `GetCorporateEventsAsync` writes Firestore on a cache miss. Interactive reads honor a 24h TTL, so a stale document can look empty. `sync-official` merges B3 when it returns events; if B3 is empty and the cache lacks `paymentDate`, it refreshes Yahoo/Brapi. Production currently fails the B3 supplement fetch, so the cache can stay Yahoo-only.

The shared document lives at `market/shared/corporateEvents/{ticker}` in the API Firestore `(default)`, not in the named app database. Saves keep at most 250 events. In-memory keys `events:{ticker}|{range}` last 6 hours. Reconcile loads events through `GetCorporateEventsBatchAsync` with a 4s per-ticker cap.

`Recalcular` sits on the `Evolução Patrimonial` card. On mobile, a rebalance pill replaces it. The user menu already has `Forçar sincronização de cotações`, which only refreshes live prices.

## Goals / Non-Goals

**Goals:**
- Read-only per-source diagnosis for one Brazilian listed ticker, including the real cache document.
- Two-step write: preview, then confirm, replacing only the cash window through today.
- Keep admin choice until B3 returns cash events with `paymentDate`.
- After confirm, invalidate memory cache and reconcile only the admin wallet.
- Move `Recalcular carteira` to the user menu.

**Non-Goals:**
- Repairing B3, Yahoo, Brapi or CVM collection. That data-quality work stays a later refinement.
- Batch ticker diagnosis, US stocks, crypto, or reconciling other investors' wallets.
- Pinning the admin source forever against a successful official sync.
- Changing dump ingest or snapshot refresh.

## Decisions

### 1. Dedicated admin read path, not `GetCorporateEventsAsync`
- **Decision:** Add admin endpoints that fetch each source independently and read the cache document with no 24h TTL and no write-on-miss. Suggested routes: `GET /api/v1/admin/market/dividends/{ticker}/sources`, `POST .../preview`, `POST .../confirm`.
- **Rationale:** The public events path merges, canonicalizes and persists. Diagnosis must show failure without mutating shared data.
- **Alternative considered:** Reuse `GET /api/market/events` with a debug flag. Rejected because that route is investor-facing and returns only the merged series.

### 2. Source fetchers return status, not only an empty list
- **Decision:** Each probe records HTTP/timeout/parse outcome, elapsed ms, event count, share of cash events with `paymentDate`, first and last `exDate`. CVM runs only for listed FII tickers. Dump overlay is shown as a separate column, not as a winning cache source.
- **Rationale:** Yahoo currently omits `paymentDate`; CVM uses approximate month-end and day-15 dates; B3 can stall with no body. The admin needs those facts before choosing.
- **Alternative considered:** Show only event tables. Rejected because an empty table does not distinguish timeout from a true empty series.

### 3. Window merge stays open through today
- **Decision:** Reuse the current sync cutoff: first incoming cash `exDate` minus 3 days, then replace later cash events through the present. Keep older cash, splits and bonuses. Preview lists removed events that the chosen source does not replace. Warn if the merged document would exceed 250 events.
- **Rationale:** Matches `MergeOfficialDividendHistory` and the decision to keep the window open like today's sync.
- **Alternative considered:** Close the window at the last event of the chosen source. Rejected by the agreed rule.

### 4. Admin choice is metadata, not a permanent pin
- **Decision:** On confirm, persist `chosenSource`, `chosenBy`, `chosenAt` on the cache document. `sync-official` may replace the window only when B3 returns cash events and none of those cash events lack `paymentDate`. Otherwise keep the document, even if some older cash events lack `paymentDate`.
- **Rationale:** The next successful official series should win. A failed B3 must not let Yahoo fallback undo a deliberate admin write.
- **Alternative considered:** Pin until the admin releases it. Rejected: the sync may replace the choice when the official flow works.

### 5. Confirm invalidates memory and reconciles only the admin
- **Decision:** After Firestore write, drop in-memory `events:{ticker}|*` entries. Then call reconcile for the authenticated admin `uid` only. Other investors pick up the new series when they run `Recalcular carteira` from the user menu.
- **Rationale:** Shared cache does not refresh every wallet. Batch reconcile is deferred.
- **Alternative considered:** Recalculate every user that holds the ticker. Deferred.

### 6. Recalcular moves to the account sheet
- **Decision:** Remove the pill from `portfolio_overview_page.dart`. Add `Recalcular carteira` to `AuthControlSheet`, calling `PortfolioReconcileRequested`. Keep live-quote refresh as a separate action. Admin confirm triggers the same portfolio reconcile after cache write.
- **Rationale:** Recalcular is a wallet operation, not a chart control, and on mobile it currently disappears behind `Rebalancear`.
- **Alternative considered:** Leave Recalcular on the overview header outside the chart. Rejected: the agreed place is the user menu.

## Risks / Trade-offs

- [B3 probe still times out] → Show the timeout; B3 cannot be chosen while empty; admin can still compare Yahoo, Brapi, CVM and cache.
- [Short source erases later months] → Preview lists exits that the chosen source does not replace, before confirm.
- [250-event cap drops history] → Preview warns; confirm refuses or truncates only with an explicit warning, never silently.
- [CVM dates are approximate] → Label CVM coverage as monthly estimate in the diagnosis table.
- [Admin reconcile uses 4s per ticker] → After confirm, reconcile the admin wallet with the fresh Firestore document; if a ticker times out, surface the failure instead of reporting success.
- [Named app DB is not the API cache] → Admin reads and writes only the API shared market store.

## Migration Plan

1. Deploy API routes and the stricter sync gate.
2. Deploy Flutter `/admin` diagnosis, user-menu Recalcular, and removal of the chart button.
3. Rollback: hide the new admin panel and restore the chart button; cache documents remain readable by the current merge path. Extra metadata fields are ignored by current readers.

## Open Questions

- Exact confirmation copy on the admin write can follow the explicit two-step pattern already used by `Zerar Carteira`, without changing the window rules.
- Data-source reliability (B3 reachability, Yahoo `paymentDate`, CVM lag) remains a separate refinement after this instrument exists.
