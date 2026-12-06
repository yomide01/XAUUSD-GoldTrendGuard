# GoldTrendGuard: XAUUSD trend-following EA for MT5

## What it trades (v1.11)
- **Regime filter (D1):**
  - Long only when the last daily close is above the SMA(200) and above the close 50 days earlier; short only when both are below.
  - **And** the daily trend must be strong enough: daily ADX(14) ≥ 23 (`Min Daily ADX`).
  - Otherwise it stays flat.
- **Entry (H1):**
  - A *fresh* Donchian(20) breakout in the regime direction, judged on closed bars only.
  - Optional tight-range filter (`Max Range Width (ATR)`): **off by default in v1.11**. Setting it to 3.3 gives v1.10's behaviour, which takes about 22 trades a year.
  - One position at a time, at most 2 entries a day.
- **Initial stop:** 2.5 × ATR(14). It has no fixed TP by default, so winners run.
- **Exits:**
  - Breakeven at **+0.75R, checked on every tick** (v1.00 used +1R, checked only at each H1 close).
  - A chandelier trail at 4 × ATR from the high (or low) since entry.
  - A close when the D1 regime flips.
  - A time stop after 600 H1 bars (about 25 trading days).
- **Risk:** 0.5% of equity per trade, sized with `OrderCalcProfit`. It never forces the broker's minimum lot and caps margin use.
- **Circuit breakers:**
  - A 2% daily loss stops trading and closes positions for the rest of the day.
  - A 15% drop from the equity peak closes everything and halts the EA.
  - Entries are blocked when the spread is wide, outside 01:00–22:00 server time, and late on Friday.
- **News filter:** no new entries from 30 minutes before to 30 minutes after a **high-impact USD event** in the MT5 economic calendar (NFP, CPI, FOMC, etc.).
  - Open trades are left alone; their stops still protect them.
  - The calendar isn't available in the Strategy Tester, so the filter only works on demo/live accounts. Backtest results are unchanged by it.
  - If the calendar can't load, entries continue unfiltered, and the dashboard shows **NO DATA**.
- **No grid, no martingale, no averaging down.** Every position has a server-side stop loss.

## Why this design
The research report ([reports/Gold EA strategy research.md](../reports/Gold%20EA%20strategy%20research.md)) found that daily-filtered trend following is the only gold timing approach with multi-decade evidence that survives a data-snooping correction. It also found that the gold EAs advertising "90% win rate, tiny drawdown" are typically grids that eventually blow up, as Quantum Queen did in Oct 2026.

**Expect a win rate of about 50%, and about 1 trade in 5 closing near breakeven. Don't expect an 80–90% win rate.**

## v1.26 (6 Dec 2026): fourth review fixes
**Restarts and terminal start-up:**
- **Daily loss after a restart:** the open loss carried in from yesterday is now saved per day. Before, a restart mid-day took the *current* open loss as "carried in", so a loss built up earlier today was forgotten and the 2% limit was effectively widened.
- **Start-up housekeeping waits for the connection:** the drawdown peak, offline deposit/withdrawal catch-up, halt reset and stale-key cleanup now run on the first connected tick. At terminal start-up the account, positions and history are not synced yet. Before, an open trade's breakeven data could be deleted, and an offline withdrawal could be missed for good.
- **Halt reset order:** offline balance operations are applied *before* `Reset Drawdown Halt On Start`, so a withdrawal is no longer subtracted twice.
- **Same breakout never taken twice:** if the EA is restarted within the hour after a trade was opened and stopped out, the same signal is not re-entered.
- **Input changes** now start from a clean internal state, and released indicator handles are cleared.
- Halt and daily-pause flags are written to disk immediately, so a terminal crash cannot lose them.

**Signals and data:**
- **No lost hours:** if ATR or the daily data isn't ready on the first tick of a bar (common after a start or a data gap), the EA keeps trying for up to 60 s. Before, the whole hour was skipped, including trailing and regime-flip exits.
- **ADX not ready** now retries within the bar instead of dropping the signal.
- **Temporary order rejections** (requote, price changed, off quotes, connection, too many requests) retry within the bar. Timeouts don't, because the order may have filled.

**Money and bookkeeping:**
- **Broker credit and bonus** are treated like deposits/withdrawals, so a credit removal can no longer trip the drawdown halt.
- **Entry commission and fees** are now counted in today's P/L and the daily loss limit.
- A deal from just before midnight that arrives after the rollover is no longer counted in the new day.
- Trades per day counts positions, not deals, so a partially filled entry counts once.
- R (breakeven / lock) is measured from the actual fill price, not the requested price.
- If a trade's stored risk is missing, it is rebuilt from the stop instead of silently disabling breakeven and the profit lock.
- Lot size is re-rounded to the volume step after the Max Lot cap.

**Robustness and logging:**
- With Algo Trading off, the EA no longer sends (and logs) a failing stop change on every tick. After a rejected stop change it waits 10 s.
- The "signal waiting: news" message is printed once per bar instead of every 5 seconds.
- If the calendar fails to reload, the last good news list (up to 24 h old) is still used. The dashboard shows **NO NEWS DATA** when there is none.
- Invalid inputs are rejected at start (Max Lot ≤ 0, Max Drawdown ≥ 100, Start Hour = End Hour, negative values, and so on).
- Cosmetic: no more "-0.00" on the dashboard; unused variables removed (0 compiler warnings).

Regression (2015–2026, 1-minute data, $10k, 1% risk, 25% halt): **+$15,868.44, PF 1.46, DD 18.1%, 665 trades**. That is identical to v1.25, so the fixes change no backtest trade. They only matter for restarts, connection problems, broker credit and commission, none of which the tester simulates.

## v1.25 (5 Dec 2026): unused inputs and code removed
Removed (each was switched off by default or tested worse):
- **Timeframe:** fixed to H1, the only timeframe tested.
- **Order Comment:** fixed to "GTG".
- **Min ATR:** never used.
- **Max Range Width:** cut trading to about 22 trades a year.
- **Pullback Wait and all its code:** lost money on real ticks.
- **Take Profit:** fixed targets hurt this trend follower.
- **Close Trades Before Weekend and its hour:** cost about $4,400 over 2015–2026.
- **The entry-retry switch:** the retry is always on now.
- **The hourly breakeven check:** a duplicate of the every-tick one.

Regression (2015–2026, 1-minute data, $10k, 1% risk): **+$15,868, PF 1.46, DD 18.1%, 665 trades**, vs v1.24's +$15,904 with the same trades. The $36 gap comes from removing the duplicate breakeven check.

**Remaining inputs:**

| Group | Inputs |
|---|---|
| General | Magic Number, Trade Direction |
| Risk | Risk Per Trade, Max Lot Size, Max Margin Use, Daily Loss Limit, Max Drawdown, Max Trades Per Day |
| Trend Filter | SMA Period, Momentum Period, Min Daily ADX |
| Entry | Breakout Period, ATR Period |
| Exit | Stop Loss (ATR), Trailing Stop (ATR), Breakeven (R), Profit Lock Gap (R), Exit On Trend Reversal, Max Hold |
| Filters | Max Spread, Start/End Hour, Friday Filter, Friday Entry Cutoff Hour, Max Slippage, Reset Drawdown Halt |
| News | News Filter, Minutes Before/After, Currency |
| Dashboard | Show Dashboard, Position X/Y, Green/Red Candles, Show Watermark |

## v1.24 (5 Dec 2026): third review fixes
**Bugs fixed:**
- **Halt retry:** after a max-drawdown or daily-loss breach, the EA keeps trying every 10 s to close anything still open. Before, a failed close (market closed, request rejected) left the position unmanaged.
- **Daily loss counts only today:**
  - Trades closed today count, minus the open loss they already carried at the day start.
  - Any new open loss counts.
  - A loss carried in from yesterday no longer eats today's 2% budget.
  - Open profit given back while a trade is still in profit is still not counted (v1.21 behaviour).
- **Entry retry:** if spread, news or trading-disabled blocks a breakout on the first tick of the bar, the EA retries every 5 s for the rest of that bar instead of dropping the signal.

**Broker and usability:**
- **Spread and slippage in cents:** `Max Spread` and `Max Slippage` are now in cents of price, so 2- and 3-digit gold brokers behave the same. The dashboard shows the spread in cents.
- **Friday inputs:** `Friday Entry Cutoff Hour` is renamed, since it only stops new entries. The new `Close Trades Before Weekend` option (off by default) closes everything at `Friday Close Hour`. Tested: +$11,543 instead of +$15,904, so it costs money and stays off.
- **Halt reset:** `Reset Drawdown Halt On Start` (off by default) clears a halt from the inputs window, with no F3 global-variable editing.

**Housekeeping:**
- Per-trade stored values are now keyed by account.
- Leftovers from trades closed while the EA was off are cleaned up at start.
- Chart scroll and zoom no longer force a full dashboard redraw.
- The header comment is rewritten.

**Results** (2015–2026, 1-minute data, $10k, 1% risk, 25% halt):

| Version / direction | Net | PF | Max DD | Trades |
|---|---|---|---|---|
| v1.23 | +$14,752 | 1.43 | 18.1% | 664 |
| **v1.24** | **+$15,904** | **1.46** | **18.1%** | 665 |
| v1.24 longs only | +$9,255 | 1.44 | 15.5% | 454 |
| v1.24 shorts only | +$3,009 | 1.33 | 19.5% | 211 |

Both directions are profitable on their own, so the result is not just long bias from the gold bull market. Longs do carry most of the profit.

**Real ticks** (Jun 2023 – Nov 2026):
- Retry on: +$8,126, PF 1.98, DD 10.1%
- Retry off: +$8,321, PF 2.08, DD 8.8%
- v1.23: +$9,186, PF 2.20, DD 8.7%

Real-tick runs use random execution delay, so identical settings vary by roughly $500–1,000 between runs. These gaps are within that noise. The retry stays on (input `Retry Blocked Entry Within Bar`) because it is a correctness fix and helps on the 12-year test.

## v1.23 (4 Dec 2026)
- First run on an account now starts the balance-operation record immediately, so a withdrawal during a crash before the first clean shutdown is still caught.

## v1.22 (4 Dec 2026): second review fixes
- **Short Only bug:** with both regime filters switched off, "Short Only" blocked every trade. The direction limits now live in one place, so it works.
- **Offline withdrawals:** deposits or withdrawals made while MT5 was closed or the EA was off are picked up from the account history at the next start, and the drawdown baseline is adjusted.
- **Independent inputs:** `Green/Red Candles` and `Show Watermark` work even when `Show Dashboard` is off.
- **Cleanup:** removed unused code (`ClosedTodayPL`, `NewsNext`, `ShortText`, `FmtCountdown`).
- **Unchanged trading:** the 2015–2026 regression test is identical to v1.21 (+$14,751.52, 664 trades).

## v1.21 (4 Dec 2026): fixes from an external code review
**Bug fixes:**
- **Deposits and withdrawals** no longer trip the drawdown halt or the daily loss limit. Balance operations shift both baselines.
- **Daily loss limit:**
  - Now = trades closed today + current open P/L, measured against the day-start balance.
  - A winning trade that gives back some of yesterday's open profit is no longer force-closed.
- **Restarts:**
  - Today's trade count and closed P/L are rebuilt from the account history.
  - The "paused for today" flag is saved, so a restart, VPS reboot or input change can't reset the daily limits.
- **Regime switch:** setting both regime filters off (SMA period and momentum = 0) now allows both directions instead of disabling all trading.
- **Per-trade stored values** (risk and best price) are deleted when the trade closes.
- **Pullback mode (off by default):**
  - It uses the cached daily bias instead of recalculating every tick.
  - It cancels if price slices more than 0.5R through the level.

**Exit settings re-tested** (2015–2026, 1-minute data, $10k, 1% risk):

| Setting | Net | PF | Max DD | Win % |
|---|---|---|---|---|
| **Default: breakeven 0.75R + lock 1.5R** | +$14,752 | 1.43 | 18.1% | 50% |
| Breakeven off | +$17,558 | 1.44 | 22.4% | 41% |
| Breakeven 1.25R | +$16,669 | 1.44 | 22.0% | 43% |
| Lock 2.0R | +$16,333 | 1.49 | 18.6% | 50% |
| No lock | +$11,885 | 1.41 | 21.3% | 50% |
| No breakeven, no lock | −$261 (halted) | 0.98 | 25% | 36% |

**Real ticks** (Jun 2023 – Nov 2026):
- Default: **+$9,186, PF 2.20, DD 8.7%**
- Lock 2.0R: +$8,536, PF 2.16, DD 6.9%

**Decision:** the defaults are kept.
- Lock 2.0R led on 1-minute data, while 1.5R led on real ticks.
- Turning breakeven off adds profit but raises drawdown by about 4 points.

## v1.20 (2 Dec 2026): profit lock, clearer Day P/L

**Profit lock (`Profit Lock Gap (R)` = 1.5):**
- Breakeven still triggers at +0.75R.
- After that, the stop follows the best price reached, 1.5 × the initial risk behind it, checked every tick.
- Example: a trade that reached +2R locks +0.5R; one that reached +3R locks +1.5R.
- Before v1.20, profits were only protected by the 4×ATR trail, which barely moves until a trade has gone a long way.

**Pullback entry (`Pullback Wait (Bars)`):**
- Waits for price to come back to the broken level instead of buying the breakout candle.
- **Off by default.** It looked good on 1-minute data but lost on real ticks.

**Dashboard:**
- "Day P/L" is now **"Closed Today"**: profit from trades actually closed today, including swap.
- The old figure was equity change since midnight, which mixed in open trades from the day before.

**Results** ($10k, 1% risk, 25% halt, random delay):

| Data | v1.11 | **v1.20 (lock on)** | v1.20 + pullback |
|---|---|---|---|
| 1-minute, 2015–2026 | +$11,885, PF 1.41, DD 21.3% | **+$14,240, PF 1.42, DD 18.1%** | +$11,503, PF 1.41, DD 16.3% |
| Real ticks, Jun 2023 – Nov 2026 | +$7,899, PF 2.10, DD 6.9% | **+$8,475, PF 2.12, DD 8.7%** | +$3,741, PF 1.47, DD 8.3% |

Tighter locks (0.5R and 0.75R) cut winners and lost money.

## Defaults (1 Dec 2026): 1% risk per trade, 25% max-drawdown halt
- Same v1.11 strategy, with the defaults changed from 0.5% risk / 15% halt.
- Test: Headway-Demo 2015.01.01 – 2026.11.27, 1-minute OHLC + random delay, $10k, halt on.

**Result:** **+$11,884 (+119%), PF 1.41, max equity drawdown 21.2%, 639 trades, 50.7% win.** The halt never triggered.

| Year | 2015 | 2016 | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | 2026 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Net $ | +1,431 | +225 | −280 | −493 | −299 | +1,594 | −1,292 | +1,250 | +22 | +1,433 | +3,501 | +4,790 |

**Reading it honestly:**
- 4 of 12 years lost money, and about two-thirds of the profit came from the 2024–26 gold rally.
- Expect drawdowns of about 20% to be normal at this risk level.
- To go back to the lower-risk profile (+$4,216, 11% DD), set Risk Per Trade = 0.5 and Max Drawdown = 15.

**Also tried and rejected on 1 Dec 2026** (see `lab/batch8_mr.ps1`, `lab/batch9_d1trend.ps1` and `research_notes/Gold EA consistent edge/`):
- **Mean-reversion sleeves (H1/H4/D1):** lost money in 2015–2021.
- **v1.11 on silver:** PF 0.69.
- **A long-hold daily trend position:** swap costs (−$1,348 on one 2018–2023 position) cancelled its price gains.

## Real-tick validation (2 Dec 2026, Headway-Real ticks, shipped defaults: 1% risk, 25% halt, $10k, random delay)
Headway's real-tick history starts in June 2023, so every test below falls inside Jun 2023 – Nov 2026. Script: `lab/batch11_realtick.ps1`.

| Test | Period | Net | PF | Max DD | Trades | Win % |
|---|---|---|---|---|---|---|
| In-sample | 2023.06 – 2025.06 | +$1,837 | 1.35 | 6.9% | 132 | 52.3% |
| Out-of-sample | 2025.07 – 2026.11 | +$4,526 | 3.77 | 4.5% | 65 | 66.2% |
| Whole real-tick period | 2023.06 – 2026.11 | +$7,899 | 2.10 | 6.9% | 197 | 57.4% |

**Walk-forward:** each window optimises Donchian {15, 20, 25, 30} × Min Daily ADX {20, 23, 26} on the previous 12 months, then runs once on the next 6 months. The defaults are shown alongside for comparison.

| Window | Chosen | OOS net (chosen) | PF | DD | OOS net (defaults) | PF |
|---|---|---|---|---|---|---|
| 2024 H2 | 15 / 20 | +$1,727 | 1.93 | 5.8% | +$981 | 1.78 |
| 2025 H1 | 20 / 20 | +$926 | 1.75 | 4.1% | +$662 | 1.59 |
| 2025 H2 | 20 / 20 | +$1,407 | 2.35 | 4.1% | +$1,401 | 2.34 |
| 2026 to Nov | 20 / 20 | +$3,120 | 9.25 | 2.9% | +$2,979 | 7.60 |

Every real-tick window was profitable. This whole period sits inside gold's 2023–26 bull run, so it does not test sideways years. Those are covered by the 1-minute 2015–2026 tests above, where 2017–2019 and 2021 lost money.

**Visual replays** (real ticks, one week each):

| Week | Result | What happened |
|---|---|---|
| 17–21 Mar 2025 | −$165 | 4 buys during a $70 rally: two pullback stop-outs and two breakeven scratches |
| 29 Sep – 3 Oct 2025 | −$14 | A +$141 trend winner, cancelled out by three losing breakouts |
| 6–10 Jul 2026 | (replayed on screen) | Daily bias SHORTS ONLY: sells were taken, and one moved to breakeven at +0.75R |

## v1.11: strategy changes (1 Dec 2026)
v1.10 cut trading to about 22 trades a year, which was too few. v1.11 keeps the two changes that don't cost much frequency:
- the daily ADX ≥ 23 filter
- breakeven at **+0.75R, checked every tick**

The tight-range filter is switched off.

**Test conditions:**
- Headway-Demo history with the 1-minute OHLC model and random execution delay
- $10k deposit, 0.5% risk per trade

**Results:**

| | v1.00 | **v1.11** | v1.10 |
|---|---|---|---|
| Trades per year | ~67 | **~53** | ~22 |
| 2015–2026 with the shipped 15% DD halt | **Halted Feb 2020**, −$565 | **+$4,216 (+42%), PF 1.34, max DD 11.0%, 636 trades, 50.5% win** | +$2,876, PF 1.70, DD 6.5% |
| 2015–18 (halt off) | +$9, PF 1.00 | +$504, PF 1.12, DD 7.4% | +$468, PF 1.32 |
| 2019–21 (halt off) | −$88, PF 0.98 | −$32, PF 0.99, DD 7.7% | +$508, PF 1.66 |
| 2022–26 (halt off) | +$4,203, PF 1.61 | +$3,705, PF 1.71, DD 4.8% | +$1,832, PF 2.08 |

**Reading it honestly:**
- v1.11 survives the whole 12 years with the halt on, and v1.00 does not.
- 2019–21 was still about break-even. The strategy needs trending gold to make money.
- About 19% of trades are breakeven scratches, which MT5 counts as wins.
- To get v1.10's behaviour back, set `Max Range Width (ATR)` = 3.3 and `Breakeven (R)` = 0.5.

## v1.10 improvement study (30 Nov 2026)
Goal: raise the win rate toward 55–60% without lowering profit factor or raising drawdown.

**How it was tested:**
- A research build, `lab/GoldTrendGuardLab.mq5`, logs every trade with about 20 measurements: entry hour, daily ADX, range width, breakout size, how far the trade went for and against, and so on. It also has switchable experimental filters and exits.
- About 50 backtests on the **Headway-Demo** history with the 1-minute OHLC model, 2015–2026. That's 12 years, including 2015–2021, which the Real-server data does not cover.
- Three periods:
  - **2015–18:** used to choose the filters.
  - **2019–21:** untouched validation.
  - **2022–26:** the period the v1.00 settings were tuned on.
- Literature review: [reports/Gold EA win rate improvement.md](../reports/Gold%20EA%20win%20rate%20improvement.md).
- Scripts and trade logs are in `lab/`: `LabRunner.ps1`, `batch*.ps1`, `analyze.py` and `runs/*.csv`.

**Key discovery:** v1.00 was **flat from 2015 to 2021**:
- 2015–18: PF 1.00
- 2019–21: PF 0.98

All of its profit came from the 2022–26 trend. The diagnosis:
- Losing trades clustered in **weak daily trends** (low daily ADX) and in breakouts out of **wide, already-volatile ranges**.
- **42% of losing trades had been +0.5R in profit** before reversing. The +1R breakeven was only checked at each H1 close, so it often missed.

**What changed in v1.10 (all switchable inputs):**

| Change | Input | Default | Why |
|---|---|---|---|
| Skip weak daily trends | `Min Daily ADX` | 23 (0 = off) | Lowest-ADX third of trades was the worst third in every period |
| Tight-range breakouts only | `Max Range Width (ATR)` | 3.3 (0 = off) | Tightest-range third was the best third in 2015–18 and held in both later periods |
| Earlier breakeven, every tick | `Breakeven (R)` | 0.5 (was 1.0) | Converts "was +0.5R, ended −1R" trades into scratches |

**Results:**
- Production EA, $10k, 0.5% risk, 1-minute OHLC + random execution delay.
- The max-drawdown halt was off, so whole periods were measured. With the shipped 15% halt on, the full-period run is identical.

| Period | v1.00 strategy | v1.10 |
|---|---|---|
| 2015–18 | +$9, PF 1.00, DD 9.8%, 261 trades, 44.8% win | +$468, PF 1.32, DD 5.2%, 89 trades, 57.3% win |
| 2019–21 | −$88, PF 0.98, DD 10.4%, 195 trades, 33.3% win | +$508, PF 1.66, DD 4.0%, 46 trades, 50.0% win |
| 2022–26 | +$4,203, PF 1.61, DD 7.5%, 354 trades, 45.5% win | +$1,832, PF 2.08, DD 3.8%, 131 trades, 61.1% win |
| **2015–26** | +$4,084, PF 1.24, DD 12.6%, 810 trades, 42.2% win | **+$2,876, PF 1.70, DD 6.5%, 266 trades, 57.9% win** |

**Reading it honestly:**
- **About 29% of v1.10's trades are breakeven scratches**: closed near $0 after the stop moved to entry. MT5 counts them as wins.
  - Real wins are about 28% of trades, scratches about 29%, losses about 42%.
  - The meaningful improvement is the profit factor (1.24 → 1.70), the halved drawdown, and making money in every period.
- **v1.10 takes about a third as many trades** (about 22 a year). At the same 0.5% risk it earns less in strong trend years: 2022–26 made +$1,832 against +$4,203.
- **Compared at equal drawdown:**
  - v1.10 at 1% risk made **+$6,835 (+68%) with a 12.6% max drawdown**. That's the same drawdown as v1.00 at 0.5% risk (+41%).
  - At 0.75% risk it made +$4,561 with a 9.6% drawdown.
  - Choosing the risk level is up to you. The default stays 0.5%.
- **Robustness:**
  - Every neighbouring setting stayed profitable: range width 3.0/3.6/4.0, ADX 20/26, breakeven 0.4/0.6/0.75, trail 3/5 and Donchian 15. PF ranged 1.35–2.20.
  - MT5's "every tick" model gave the same result (PF 1.63 vs 1.68).
- **What did *not* help:**
  - Partial profit-taking at +0.5R, +0.75R or +1R raised the reported win rate (up to 74% of MT5 deals) but cut profit 30–50%.
  - A 10-bar time stop changed nothing.
  - A session filter (skipping 05:00–08:59 server time) only helped in 2022–26.
- **Limits:**
  - Not real-tick data; the Real-server tick history only starts in 2023.
  - The demo history's 2015–16 spreads are unrealistically small.
  - About 35 variants were tried, so some selection bias remains.
  - Fewer trades means results vary more from year to year.

## v1.00 backtest results (Headway-Real, XAUUSD H1, real ticks, random delay, $10k, 0.5% risk)
Test period: 2022.01.01 – 2026.11.20, default inputs (Donchian 20, Trail 4×ATR, BE 1R). (The report files were removed in the Dec 2026 cleanup; they remain in git history.)

| Metric | Value |
|---|---|
| Net profit | +$4,127 (+41.3%) |
| Profit factor | 1.57 |
| Recovery factor | 5.40 |
| Max equity drawdown | 7.30% |
| Sharpe (MT5) | 2.85 |
| LR correlation | 0.89 |
| Trades / win rate | 341 / 42.2% |
| Avg win / avg loss | $78.61 / −$36.51 |
| Largest loss | −$64.84 |

Profit by year: 2022 +$267, 2023 +$204, 2024 +$658, 2025 +$1,613, 2026 +$1,385.

**Caveats:**
- The Donchian and trail settings were chosen from an 18-run sensitivity sweep on this same 2022–2026 data, so the results are in-sample. All 18 runs were profitable (PF 1.24–1.63), and that stability across settings is the main evidence of robustness.
- The data is 70% real ticks.
- Most of the profit came in the 2025–26 bull market.

Note for automated runs: always pass a full `.set` file via `ExpertParameters`, or the tester reuses the inputs from its last run. `lab/LabRunner.ps1` does this for you.

## v1.00 walk-forward test (anchored, out-of-sample)
The (since removed) walk-forward script chose the best of the 18 grid combinations using only earlier data (1-minute OHLC), then tests that choice once on the following unseen year (real ticks, random delay, $10k, 0.5% risk). Results are summarised below; the raw reports are in git history.

| Fold | Chosen on | Params (Donchian/Trail/BE) | OOS year | OOS net | PF | RF | Eq DD | Trades | Win % |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2022–23 | 20 / 3 / 1 | 2024 | +$145 | 1.08 | 0.46 | 3.11% | 98 | 38.8% |
| 2 | 2022–24 | 20 / 4 / 0 | 2025 | +$1,506 | 2.11 | 4.90 | 2.81% | 77 | 46.8% |
| 3 | 2022–25 | 20 / 4 / 0 | 2026 (to Nov 20) | +$1,417 | 5.94 | 7.54 | 1.79% | 29 | 65.5% |

Reading:
- All 3 unseen years were profitable.
- The parameter choice was stable: Donchian 20 every time, and Trail 4 in 2 of the 3 folds.
- 2024 was only break-even (PF 1.08).
- 2026's PF of 5.94 rests on just 29 trades, so treat it as luck plus a trend year, not as an expectation.
- Expect a PF of roughly 1.1–2 in normal conditions.

## v1.00 re-validation (27 Nov 2026; raw reports in git history)
OOS tests use real ticks, random delay, $10k and 0.5% risk. Settings were picked from the 18-combo grid using in-sample (IS) data only.

| Test | Out-of-sample period | Params | Net | PF | RF | Eq DD | Trades | Win % |
|---|---|---|---|---|---|---|---|---|
| A Full period (defaults, in-sample) | 2022.01 – 2026.11 | 20/4/1 | +$4,157 | 1.58 | 5.48 | 7.26% | 342 | 41.8% |
| B Single split (IS 2022.01–2024.06) | 2024.07 – 2026.11 | 20/3/1 | +$2,919 | 2.07 | 9.75 | 2.67% | 178 | 49.4% |
| C Anchored WF | 2024 | 20/3/1 | +$176 | 1.10 | 0.56 | 3.10% | 98 | 39.8% |
| C Anchored WF | 2025 | 20/4/0 | +$1,505 | 2.11 | 4.93 | 2.79% | 77 | 46.8% |
| C Anchored WF | 2026 | 20/4/0 | +$1,467 | 6.09 | 7.72 | 1.81% | 30 | 66.7% |
| D Rolling WF (2-yr IS) | 2024 | 20/3/1 | +$166 | 1.10 | 0.53 | 3.13% | 98 | 40.8% |
| D Rolling WF (2-yr IS) | 2025 | 20/4/0 | +$1,493 | 2.10 | 4.87 | 2.80% | 77 | 46.8% |
| D Rolling WF (2-yr IS) | 2026 | 20/3/1 | +$1,271 | 4.29 | 6.71 | 1.81% | 35 | 60.0% |

Verdict:
- **Every out-of-sample period was profitable**, and the chosen parameters barely changed (Donchian 20 every time).
- The edge depends on gold trending. In the choppier 2022 – mid-2024 data, only 5 of the 18 settings were profitable, and 2024 OOS was close to break-even (PF 1.10).
- Most of the profit comes from the 2025–26 bull run.
- Buy-and-hold gold roughly doubled over the same period (~$1,830 → ~$3,680), with much deeper drawdowns. The EA's return is far lower because it risks only 0.5% per trade.
- Real-tick coverage is only 70% (real ticks start 2023.06), and no gold bear market is in the data.

## Install
1. The compiled EA is already in place at `MQL5\Experts\GoldTrendGuard\GoldTrendGuard.ex5` in the Headway data folder.
2. In MT5, open Navigator → Expert Advisors → GoldTrendGuard and drag it onto an **XAUUSD H1** chart.
3. Enable Algo Trading.

## Validate before risking money
1. **Strategy Tester:**
   - Model: "Every tick based on real ticks"
   - Delay: Random
   - Symbol and period: XAUUSD, H1
   - Range: 2022 to today on the Real server (real ticks), or 2015 to today on the Demo server (use "1 minute OHLC"; its intraday history starts in 2015)
   - For scripted runs (terminal closed), use the functions in `lab/LabRunner.ps1`.
2. Compare results before and after 2024. Gold's 2024–2025 bull run flatters any long-biased system.
3. Run a forward test in the tester: Forward = 1/3, and optimise only a few inputs (Donchian 20–55, SL ATR 2–3, Trail ATR 2.5–4).
4. **Run it on a demo account for at least 3 months before going live.**

This EA is a tool. It carries no profit guarantee, and the past backtest results don't predict live results.
