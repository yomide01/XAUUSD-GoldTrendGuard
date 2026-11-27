# GoldTrendGuard: XAUUSD trend-following EA for MT5

## What it trades
- **Regime filter (D1):** it trades long only when the last daily close is above the SMA(200) and above the close 50 days earlier. It trades short only when both are below. Otherwise it stays flat.
- **Entry (H1):** a *fresh* Donchian(40) breakout in the regime direction, judged on closed bars only. It holds one position at a time and opens at most 2 entries a day.
- **Initial stop:** 2.5 × ATR(14). It has no fixed TP by default, so winners run.
- **Exits:**
  - Breakeven at +1R.
  - A chandelier trail at 3 × ATR from the high (or low) since entry.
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

**Expect a moderate win rate (about 35–50%) with winners larger than losers. Don't expect an 80–90% win rate.**

## Backtest results (Headway-Real, XAUUSD H1, real ticks, random delay, $10k, 0.5% risk)
Test period: 2022.01.01 – 2026.11.20, default inputs (Donchian 20, Trail 4×ATR, BE 1R). Full report: `GoldTrendGuard_XAUUSD_Report.htm`.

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

To re-run: `ExpertParameters=GTG_default.set` pins the inputs. Without it the tester reuses the inputs from its last run. Copy the `.set` files to `MQL5\Profiles\Tester` first.

## Walk-forward test (anchored, out-of-sample)
`walkforward.ps1` chooses the best of the 18 grid combinations using only earlier data (1-minute OHLC), then tests that choice once on the following unseen year (real ticks, random delay, $10k, 0.5% risk). Outputs are in `walkforward\`.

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

## Re-validation (27 Nov 2026, `validate.ps1`, outputs in `validation\`)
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
   - Range: 2022 to today
   - You can also use `backtest_XAUUSD_H1.ini` with the terminal closed.
2. Compare results before and after 2024. Gold's 2024–2025 bull run flatters any long-biased system.
3. Run a forward test in the tester: Forward = 1/3, and optimise only a few inputs (Donchian 20–55, SL ATR 2–3, Trail ATR 2.5–4).
4. **Run it on a demo account for at least 3 months before going live.**

This EA is a tool. It carries no profit guarantee, and the past backtest results don't predict live results.
