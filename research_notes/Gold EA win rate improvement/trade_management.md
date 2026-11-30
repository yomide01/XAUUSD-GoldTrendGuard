# Trade management vs win rate and expectancy (trend-following / breakout, XAUUSD H1 focus)

Context: GoldTrendGuard, XAUUSD H1. Entry is a Donchian(20) breakout with a D1 trend filter. Initial stop 2.5×ATR(14) = 1R. Breakeven (+spread) at +1R. Chandelier trail 4×ATR from the highest high. No TP. Exits on regime flip or after 600 bars. 2022–2026 baseline: about 42% winners, PF about 1.57. The owner wants a 55–60% win rate at no loss of expectancy.

Evidence labels used below:
- [MATH]: proof or algebra.
- [PEER]: peer-reviewed.
- [BT+costs] or [BT costs?]: a backtest whose costs are included or not stated.
- [OPINION]: practitioner opinion with no data.
- [SNIPPET]: seen only in a search-result summary; the page itself was not fetched.
- [SIM]: my own Monte Carlo on synthetic paths, described under Q7. It is illustrative and is NOT gold data.

**Overall evidence quality.** I found no peer-reviewed or cost-inclusive study of exit-management rules specific to XAUUSD H1. The strongest evidence is, in order:
1. Mathematics: the optional-stopping theorem and Wald's identity.
2. One peer-reviewed stop-loss paper on futures (Kaminski & Lo).
3. A few cost-inclusive equity trend-following backtests.
4. My synthetic simulation.

---

## Q1. Partial profit taking ("scaling out" 30–50% at +0.5R / +0.75R / +1R)

### Takeaway
Scaling out reliably raises the per-position win rate. It also lowers per-trade volatility and drawdown.

Its effect on expectancy depends on the market:
- **Driftless random walk:** it is expectancy-neutral (zero before costs).
- **Trending market (persistent drift):** it is expectancy-negative.
- **Mean reversion after the partial level:** only here is it expectancy-positive.

The only trend-following backtest with a full parameter sweep found that every partial-profit combination lowered return. Every combination also lowered drawdown, and risk-adjusted return (MAR) was equal or worse.

### Cited Findings
- [BT costs?; ASX stocks; vendor author] Adrian Reid (Mar 2026) tested a long-term trend system on liquid ASX stocks. — [Enlightened Stock Trading](https://enlightenedstocktrading.substack.com/p/is-taking-partial-profits-in-trend)
  - Entry: a new 200-day highest close. Exit: a 25% trailing stop from the highest price.
  - Base case: 21.6% rate of return, 41.7% max drawdown, MAR 0.52, 1,432 trades.
  - Sweep: profit target from 25% to 150% of entry price, and position reduction of 0–100%, in 25% steps.
  - Every combination lowered return. Every combination reduced max drawdown.
  - MAR was equal to or worse than the base in all cases except one isolated outlier: a 75% target with 100% reduction. The author rejects it because it does not hold across a parameter range.
  - Per-variant numbers are only in charts. The test period, sizing and costs were not stated.
  - The author's explanation: "the big winners pay for all the small losses", so scaling out cuts exposure to them. He sees partials as mainly an emotional comfort.
- [OPINION, second-hand] A NinjaTrader forum summary of Van Tharp's *Trade Your Way to Financial Freedom* says Tharp is "adamantly against scaling out profits with multiple exits". It says Tharp believes scaling out goes against cutting losses short and letting profits run, and that he prefers exiting the whole position with a trailing or ATR stop. I could not check this against the book. — [NinjaTrader forum](https://forum.ninjatrader.com/forum/ninjatrader-7/platform-technical-support/355-best-way-to-take-profits)
- [OPINION][SNIPPET] LuxAlgo: partial exits "reshape the outcome distribution; they do not improve it for free". Treat the question as empirical, and replay past trades in R under all-out and laddered exits. — [LuxAlgo: Scaling Out](https://www.luxalgo.com/library/concept/scaling-out/)
- [OPINION; no data] Scaling out raises the effective win rate but shrinks the average win, because part of the position is sold before the full move. Partial fills should be logged as one trade: "Track partial fills as one trade in your journal, not three." — [StickyTrades (Sep 2026)](https://stickytrades.com/post/scaling-out-vs-all-out-exits-what-partial-profit-taking-really-does-to-your-expectancy)
- [MATH] Optional stopping theorem: the expected value of a martingale at a stopping time equals its initial value. So "on average, nothing can be gained by stopping play based on the information obtainable so far." Any partial-exit rule applied to a driftless price therefore has zero expected gross P&L. — [Wikipedia: Optional stopping theorem](https://en.wikipedia.org/wiki/Optional_stopping_theorem)
- [PEER] Kaminski & Lo (2014), on stop-loss overlays (a related exposure-cutting rule). — [RePEc abstract](https://ideas.repec.org/p/hhs/sifrwp/0063.html); [MIT DSpace](https://dspace.mit.edu/handle/1721.1/114876)
  - Under the Random Walk Hypothesis the "stopping premium" is always negative.
  - With momentum or regime switching, stop-loss rules can add value.
  - This is the same logic that applies to any rule that cuts exposure.

### Inferences
- [MATH] **Mechanism (Wald's identity, a standard result; no source was fetched).** If price has drift μ per bar in the trade direction, expected gross P&L = μ × E[size-weighted time in the market]. Scaling out cuts the size-weighted holding time of the trades that run furthest. So under persistent drift it cuts expectancy roughly in proportion. My simulation matches this closely: E_net ≈ 0.008R/bar × size-weighted bars − 0.02R cost.
- [SIM] Results for partial variants, relative to the baseline rules. All other rules unchanged. "BE" means the stop moves to breakeven after the partial.

| Variant | TREND model | MIX model |
|---|---|---|
| Baseline | WR 53.4%; PF 1.67; E +0.304R; median 300-trade DD 13.8R; return/DD 6.6 | PF 1.75; E +0.354R |
| 50% @ +0.5R + BE | WR 70.7%; PF 1.39; E +0.116R (−62%); DD 9.3R; return/DD 3.7 | E −63% |
| 50% @ +0.75R + BE | WR 62.4%; PF 1.43; E −46%; DD 10.0R | E −50% |
| 50% @ +1R + BE | WR 55.3%; PF 1.45; E +0.199R (−35%); DD 11.1R; return/DD 5.4 | E −40% |
| 33% @ +1R + BE | WR 55.3%; PF 1.53; E +0.232R (−24%); DD 11.5R; return/DD 6.1 | E −27% |
| 30% @ +0.5R + BE | WR 70.7%; PF 1.49; E −52% | E −50% |

  - **Random-walk model:** every partial variant had expectancy equal to minus the cost (−0.015 to −0.021R, SE ≤0.014). Meanwhile the win rate ranged from 49% to 67% per position, and 66–80% when counted MT5-style.
  - **Equity smoothness:** SD per trade fell from 1.89R to 0.98–1.47R, and skew fell from 2.5 to about 1.2–1.8. Drawdown fell less than expectancy, so return/DD got worse.
- [SIM] **Combining a small partial with a wider trail can reach a 55% win rate without lowering expectancy versus today's baseline.** The gain comes from the wider trail, not from the partial.
  - 33% at +1R + BE with a 6-ATR chandelier: WR 56.2% / 54.7% (TREND/MIX); PF 1.78 / 1.77; E +15% / +1% versus baseline.
  - The same 6-ATR trail without the partial gives E +60% / +43%. So the partial still costs about 28–29% of expectancy relative to its own trail.
  - The wider-trail benefit comes from the model's assumption that trends persist. It must be confirmed on gold ticks.
- **When partials could help gold.** If gold H1 breakouts tend to mean-revert after +0.5–1R, partials or targets at that level add value. The Q6 test checks this: with the stop at breakeven, is P(reach 2R | reached 1R) < 0.5? I found no evidence either way for gold.
- **The MT5 report will overstate the win-rate gain of any partial-exit variant** (see Q8). In the simulation, 50% at +1R lifts the per-position win rate to about 55%, but the deal-counted rate to about 71%.
- **Test grid for H1 gold:**
  - Close fraction: {0, 25%, 33%, 50%}.
  - Trigger: {+0.5, +0.75, +1.0, +1.5, +2.0R}.
  - With and without moving to BE after the partial.
  - Remainder exit: chandelier {4, 5, 6} ATR.
  - Judge on per-position expectancy (R), net profit, return/max drawdown, and out-of-sample (OOS) walk-forward. Do not judge on the report's win rate.

### Gaps
- I could not access the primary texts of Tharp, Kaufman, Carver, Clenow or Davey on scaling out. Tharp's position is second-hand only.
- I found no gold- or FX-specific backtest of scaling out on a breakout system that includes costs.
- Reid's per-variant numbers (win rate, PF, drawdown) appear only in unreadable charts.

---

## Q2. Breakeven stops: trigger at +0.5R vs +1R vs +1.5R

### Takeaway
The available evidence says early breakeven hurts trend followers. That evidence is one cost-inclusive stock trend-system sweep, plus theory and simulation.
- Any trigger below 2R reduced returns, with the worst at 1R.
- Triggers above 3R made no difference.
- Very early triggers only slightly reduced drawdown.

Whether breakeven raises the *reported* win rate depends on whether a breakeven exit nets slightly positive or slightly negative after costs. That is an accounting effect, not an edge.

### Cited Findings
- [BT+costs for baseline; TSX stocks; vendor author] Adrian Reid tested a long-term trend-following system on TSX stocks (wide volatility-based initial stop, wide trailing stop). — [Enlightened Stock Trading: "Trading Folklore…"](https://enlightenedstocktrading.substack.com/p/trading-folklore-that-is-quietly)
  - Baseline, with slippage and commissions: CAGR 29%, max drawdown 28%, MAR 1.04.
  - Breakeven at 1R: CAGR "just under 26%", max drawdown 29% (29.5% in another passage), MAR 0.88.
  - The win rate *fell* from 47.5% to 45.9%.
  - A sweep from 0.25R to 5R showed:
    - Any trigger below 2R reduced returns; the worst was at 1R.
    - Above 3R, results "flatlined".
    - A small bump near 2.25R was judged unstable.
    - Very small triggers slightly reduced drawdown.
  - Author's conclusion: "breakeven stops do not meaningfully improve long term results".
- [Small sample; low quality] A 100-trade test of a trend strategy found the breakeven version made less money. It mainly saved losses when the trend was slow. — [TradingRush](https://tradingrush.net/i-tested-breakeven-stoploss-100-times-but-this-happened/)
- [Existence only] Kevin Davey's *Algo Traders Toolkit* has a section titled "ARE BREAKEVEN STOPS WORTH THE EFFORT?" (p. 58). Its findings were not accessible. — [Scribd listing](https://www.scribd.com/document/352693109/Algo-Trader-Toolkit)
- [Gold microstructure] XAUUSD spreads are normally $0.15–$0.30 but can exceed $3.00 on high-impact news. Some retail feeds reach $2–$5 at rollover. This is the earlier project research, citing fxnx. — [fxnx](https://fxnx.com/en/blog/xauusd-contract-specifications-mt5-every-field-explained)

### Inferences
- **This EA's geometry limits what breakeven can do.**
  - 1R = 2.5 ATR. The chandelier stop is HH − 4 ATR, so it rises above a +spread breakeven level once MFE > about 4.08 ATR ≈ **1.63R**.
  - So breakeven at 1R only changes outcomes for trades whose maximum favorable excursion peaks between +1.0R and about +1.63R.
  - Without breakeven, those trades would exit at the chandelier, between about −0.6R and 0R. With breakeven they exit at about 0R.
  - Any breakeven trigger ≥ about 1.6R is redundant with a 4-ATR trail. In the simulation, breakeven at 1.5R ≈ no breakeven, and breakeven at 2R was identical to no breakeven.
  - With a 5-ATR trail the threshold rises to about 2.03R; with 6 ATR, to about 2.43R.
- [SIM] **Breakeven variants, TREND model** (MIX in brackets):

| Variant | WR (net > 0) | WR excl. scratches | Payoff | PF | E | DD |
|---|---|---|---|---|---|---|
| No breakeven | 39.4% | 37.5% | 2.56 | 1.66 | +0.328R (+8% vs base) [+5%] | 14.0R |
| Breakeven at 1R (base) | 53.4% | 34.3% | 1.46 | 1.67 | +0.304R | 13.8R |
| Breakeven at 0.5R | 68.2% | 24.3% | 0.77 | 1.65 | +0.210R (−31%) [−25%] | 12.7R |

  - With breakeven at 0.5R, 44% of trades are scratches.
  - Under a random walk all breakeven variants had expectancy ≈ −cost, while the win rate ranged from 32% to 64%.
- **Win-rate accounting.**
  - In my simulation the breakeven stop nets +0.01R, so scratches count as wins. Breakeven at 1R then lifts the win rate by about 14 points while the share of genuine wins falls.
  - In Reid's cost-inclusive test the win rate *fell* with breakeven, presumably because scratches netted slightly negative.
  - The EA's real 42% may or may not include breakeven scratches as wins. Check this in the deal list: count exits with |profit| < 0.1R.
- **Gold-specific risk.** A breakeven + spread stop on a long position triggers on the bid. Spread spikes at news and at rollover (23:00–00:05 server time) can therefore turn breakeven scratches into small losses. The EA's news filter blocks new entries only, so open positions remain exposed to this.
- **Breakeven variants that raise the win rate least destructively:**
  - "Lock" breakeven: move the stop to +0.1R or +0.2R instead of +spread.
  - Trigger on a bar close beyond +xR rather than on a tick.
  - [SIM] Breakeven at 0.75R locking +0.1R, with a 5-ATR chandelier: WR 60.5% / 58.8% (TREND/MIX); PF 1.81 / 1.92; E +8% / +9% versus today's baseline. That is still −19% / −13% versus the 5-ATR trail without it.
- **Test grid for H1 gold:**
  - Trigger: {off, 0.5, 0.75, 1.0, 1.25, 1.5R}.
  - Lock: {+spread, +0.1R, +0.2R}.
  - Trigger type: tick vs H1 close.
  - Trail: {4, 5, 6} ATR.

### Gaps
- Davey's breakeven results were not accessible.
- I found no gold-specific breakeven study.
- Reid's exact numbers per trigger are only in charts.
- My simulation does not model spread spikes or news gaps.

---

## Q3. Trailing-stop choices (chandelier ATR multiple, Donchian exit, Parabolic SAR, moving-average exit)

### Takeaway
Trail distance is the main lever on the win-rate versus payoff trade-off:
- A tighter trail creates more small wins and scratches but a lower average win.
- A wider trail creates fewer, larger wins.

With persistent trends, a wider trail raises expectancy. Comparative evidence between trail families is thin and comes only from equities:
- Lowest-low (Donchian) channel exits beat close-only channel exits.
- The shortest channels were worst.
- Plain time exits beat every channel exit in one large test.

I found no comparative data on Parabolic SAR or moving-average exits for gold.

### Cited Findings
- [BT+costs; Russell 1000; long-only; paywalled, partial data] SetupAlpha (Aug 2026): 105,708 trades over 26 years. — [SetupAlpha](https://setup4alpha.substack.com/p/trailing-stop-vs-fixed-stop-tested)
  - Entry: a close back above the 200-day average. Each stop was layered on top of a 200-day-average exit. Results are per trade after commission and slippage.
  - Give-back-of-profit exit: −0.02% per trade at the middle setting; −0.14% per trade at the tightest (t = −3.6). The worst exit won 47% of its trades.
  - Close-only channel: +0.17% per trade at the middle setting. The shortest setting was worst, at −0.17% per trade, and it ended two-thirds of trades.
  - Lowest-low (Donchian) channel: +0.24% per trade at the middle setting. It beat the close-only channel at every lookback, by about 0.1% per trade.
  - Time-based exit: 126 bars gave +0.52% per trade; 12 months gave +1.03%, beating every channel setting.
  - The author's conclusion: the value of these exits "doesn't come from detecting trend endings". The two trailing-stop families were behind the paywall.
- [BT, $10 commission, no slippage; US stocks] Arthur Hill (StockCharts, 2017) tested an EMA-crossover trend system on S&P 1500 stocks from 1997 to 2017. — [StockCharts](https://articles.stockcharts.com/article/articles-arthurhill-2017-05-systemtrader---trailing-stops-versus-profit-targets-for-a-moving-average-crossover-system)
  - Chandelier(22, 4) trailing stop: compound annual return "fell below 7%".
  - 8×ATR profit target: 8.99% CAR, with a "much higher" win rate.
  - Trailing stop combined with the target: the worst results.
  - 20% target: about 9.5% CAR, about 19.5% average drawdown, about 54% win rate.
  - Author's conclusion: "the profit target works better than the stop-loss" for this system.
- [OPINION/analysis][SNIPPET] Rob Carver: "Adding dynamic stop losses increases positive skew, but drastically reduces SR". His initial stop is about 0.5× annual standard deviation, and he notes that if you adjust vol, you must adjust the stop. — [qoppac: Dynamic trend following](https://qoppac.blogspot.com/2020/12/dynamic-trend-following.html)
- [OPINION][SNIPPET] Carver: trend following's positive skew shows up at horizons matching the holding period. — [qoppac: Skew and trend following](https://qoppac.blogspot.com/2019/02/skew-and-trend-following.html)
- [Interview][SNIPPET] Andreas Clenow: "In trend trading I'm happy winning 30% to 40% of the time." Counter-trend strategies have higher win rates but smaller wins. — [Opalesque](https://www.opalesque.com/OFI1356/Quantitative_Modeling_Expert_Lays_Bare_Trend_Following_Mathematical356.html)
- [Vendor blog; methodology unclear; NQ futures][SNIPPET] Trailing-stop variants on NQ. — [Proptradingvibes](https://proptradingvibes.com/blog/trailing-stop-loss-strategy)
  - Fixed 20-tick trail: 42% win rate, PF 1.1.
  - 1.5×ATR trail: 48%, PF 1.6.
  - Manual structure trail: 51%, PF 1.8.

### Inferences
- [SIM] **Chandelier multiples, with breakeven at 1R** (TREND; MIX in brackets):

| Trail | WR (net > 0) | WR > +0.1R | PF | E vs base | Bars held |
|---|---|---|---|---|---|
| 3 ATR | 47.8% | 37.9% | 1.48 | −35% [−38%] | 27 |
| 4 ATR (base) | 53.4% | 34.3% | 1.67 | — | 40 |
| 5 ATR | 54.8% | 30.0% | 1.88 | +34% [+25%] | 52 |
| 6 ATR | 54.8% | 26.7% | 2.06 | +60% [+43%] | 63 |

  - Drawdown rose only slightly: 12.5R, 13.8R, 14.6R and 14.8R from 3 ATR to 6 ATR.
  - Under a random walk all trails had expectancy ≈ −cost.
  - The monotonic gain from wider trails reflects the persistent drift assumed by the models (Wald's identity). In real gold, trends end and give-back grows with trail width, so the optimum is empirical.
- **Trail width shifts the breakeven threshold.** A wider trail extends the MFE range over which the breakeven rule binds (Q2).
- **Test grid for H1 gold:**
  - Chandelier: {3, 3.5, 4, 4.5, 5, 6} ATR; ATR period {14, 22}; anchor = highest high vs highest close; also an ATR(D1)-based chandelier.
  - Donchian exit on the opposite channel: {10, 20, 40, 80, 120} H1 bars. Twenty H1 bars is about one gold trading day.
  - Moving-average exit: H1 close beyond EMA {50, 100, 200}.
  - Parabolic SAR: (0.02, 0.2) and a slower (0.01, 0.1).
  - Ratchet: 4–5 ATR tightening to 2.5–3 ATR after +3R.
  - Pure time exits (e.g., 120, 240 or 480 bars) as a control.

### Gaps
- No comparative evidence found for Parabolic SAR or moving-average exits.
- SetupAlpha's trailing-stop results are paywalled.
- All family comparisons are on stocks; none on gold or FX intraday.

---

## Q4. Time stops: exit trades that have not reached +X R after N bars

### Takeaway
A time stop raises expectancy per trade only if trades that have stalled at bar N have lower expected outcomes than their value at the exit. In other words, stalled trades must tend to drift on to the stop. Otherwise a time stop only shortens holding time, which pays only if the freed time or capital is reused for new trades.

Its effect on win rate is small or negative, because dead trades are usually closed at small losses. The evidence is thin: one small worked example, plus equity studies of time exits used as primary exits.

### Cited Findings
- [Worked example, small sample][SNIPPET] A 3×ATR trailing-stop system, 69 trades. — [Optinod](https://optinod.com/en/learn/exit-design-time-stops/)
  - Adding a 10-bar time stop barely changed results; only 3 trades closed by time.
  - A 5-bar time stop closed 18 of 69 trades.
  - Total result rose from +37.1R to +39.8R, and average holding fell from 15.6 to 12.4 bars.
- [BT+costs; stocks] Time-based full exits (126 bars, 12 months) beat every channel exit per trade in the 105,708-trade Russell 1000 test. — [SetupAlpha](https://setup4alpha.substack.com/p/trailing-stop-vs-fixed-stop-tested)
- [OPINION][SNIPPET] Time exits of 20, 50 or 100 bars are useful as a secondary exit, not the main profit capture. — [Algomatic Trading](https://algomatictrading.substack.com/p/11-essential-exits-for-trend-following)
- [OPINION] Timeout-at-N-bars exits are proposed as a control for testing whether an entry signal has any edge. — [EliteTrader thread](https://www.elitetrader.com/et/threads/anyone-do-any-backtesting-on-time-based-exits-ie-stops.175068/)

### Inferences
- [SIM] **Time-stop variants** (TREND; MIX in brackets). In MIX, 70% of trades are failed breakouts with a slight adverse drift.

| Time stop | WR | PF | E vs base |
|---|---|---|---|
| Below +0.5R at bar 24 | 52.8% | 1.63 | −16% [−10%] |
| Below +0.5R at bar 48 | 53.5% | 1.66 | −3% [−1%] |
| Below 0R at bar 12 | 45.1% (−8 pts) | 1.66 | −15% [−12%] |

  - Expectancy per 100 bars in the market rose only slightly in MIX (+4% to +5%), and fell or stayed flat in TREND.
  - A time stop is therefore not a win-rate tool. It is an efficiency tool that needs measured evidence that stalled gold breakouts underperform.
- **Objective test from the trade log.** For each candidate (N, X), compare:
  - E[final R | trade below X at bar N] with
  - E[R at bar N | the same trades].
  - Adopt the time stop only if the first is clearly lower out of sample.
- **Test grid for H1 gold:**
  - N: {6, 12, 24, 48, 72, 120} bars.
  - Condition: close < 0R, close < +0.25R, or MFE < +0.5R.
  - Optional "no new high in N bars" rule.
  - Max hold: {240, 360, 600} bars.

### Gaps
- I found no gold or FX evidence on dead-trade time stops.
- The Optinod example could not be fetched for verification, and its sample is small.
- I found no study separating the efficiency gain (freed capital) from the per-trade effect for a single-position EA.

---

## Q5. Fixed take-profit targets (1R, 1.5R, 2R, 3R) vs no target

### Takeaway
A fixed target always raises the share of trades closed in profit compared with a trailing exit. But for a trend follower it removes the right tail that pays for the losses.

Under a random walk, the win rate a target buys is exactly the break-even rate SL/(SL+TP):

| Target | Break-even win rate |
|---|---|
| 1R | 50% |
| 1.5R | 40% |
| 2R | 33% |
| 3R | 25% |

Equity evidence is mixed. Wide targets (8×ATR or 20%) beat a 4-ATR chandelier in one stock trend system, but tight targets are the most expectancy-destructive option in simulation.

### Cited Findings
- [MATH] For a fair random walk stopped at 0 or m from start a, P(reach m first) = a/m. With the stop 1R below entry and the target k·R above, P(target first) = 1/(1+k), which is exactly the break-even win rate for a k:1 payoff. — [Wikipedia: Optional stopping theorem](https://en.wikipedia.org/wiki/Optional_stopping_theorem)
- [BT, $10 commission, no slippage; stocks] An 8×ATR target (CAR 8.99%) and a 20% target (about 9.5% CAR, about 54% win rate) beat a Chandelier(22, 4) trail (CAR below 7%). Using both together was worst. — [StockCharts / Arthur Hill](https://articles.stockcharts.com/article/articles-arthurhill-2017-05-systemtrader---trailing-stops-versus-profit-targets-for-a-moving-average-crossover-system)
- [UNVERIFIED][SNIPPET] "We tested 288 versions of the gold breakout strategy on 18 years of data" (MQL5 blog, Oct 2026). The fetch returned a blog index, so I could not verify any of this. — [MQL5 blog 777728](https://www.mql5.com/en/blogs/post/777728)
  - Grid reportedly covered: ATR stops; a 2R target vs none; breakeven at 1R vs none; trailing vs none; 24-hour vs 120-hour exits; with and without a 200 EMA filter.
  - Reportedly, only 14 of 288 versions were profitable in both halves.
  - The best in-sample versions (9.5–11.8% a year) all lost money out of sample.
  - No per-component effects were available.
- [OPINION][SNIPPET] Trailing stops typically reduce the win rate compared with fixed targets. — [Proptradingvibes](https://proptradingvibes.com/blog/trailing-stop-loss-strategy)

### Inferences
- [SIM] **Target variants, with breakeven at 1R kept** (TREND; MIX in brackets):

| Target | WR (net > 0) | PF | E vs base | Return/DD |
|---|---|---|---|---|
| None (base) | 53.4% (34.3% genuine) | 1.67 | — | 6.6 |
| 1R | 55.3% (all genuine) | 1.23 | −67% [−79%] | 2.9 |
| 1.5R | 53.4% | 1.31 | −54% [−70%] | 3.3 |
| 2R | 53.4% | 1.38 | −44% [−59%] | 4.0 |
| 3R | 53.4% | 1.48 | −29% [−43%] | 5.1 |

  - Under a random walk all targets had expectancy ≈ −cost.
  - Targets were the worst way to buy win rate in every drifting model.
- **For this EA, any target below about 3R almost certainly lowers expectancy and PF.**
  - A wide "tail cap" (4–6R, or 8–10 ATR ≈ 3.2–4R) can only help if gold H1 trends often exhaust and give back much of their peak after reaching that level.
  - Measure that give-back first: among trades with MFE ≥ kR, what share of peak MFE is given back?
  - Then test targets on the remainder only (after a partial), not on the whole position.

### Gaps
- The gold 288-variant study is unverified, and has no per-rule breakdown.
- I found no futures or FX trend-follower target study with full numbers. Hill's per-variant tables are images.

---

## Q6. MFE/MAE analysis (Sweeney; Davey; Build Alpha; edge ratio) to set breakeven, partial and target levels objectively

### Takeaway
Use per-position MFE and MAE in R and ATR units, measured at several horizons, to replace opinion with measured conditional probabilities:
- **Stop:** compare winners' MAE with losers' MAE.
- **Partial or target at xR:** keep scaling out only if continuation after xR is *worse* than the random-walk benchmark.
- **Time stop:** use MFE-by-bar.

MT5 already plots MFE and MAE per position. Caveats: stops truncate observed MAE; percentiles need hundreds of trades; distributions are regime-dependent.

### Cited Findings
- John Sweeney (Technical Editor, *Technical Analysis of Stocks & Commodities*) introduced MAE to set stops from historical testing. Sources conflict on the book: *Campaign Trading* (1996) or *Maximum Adverse Excursion: Analyzing Price Fluctuations for Trading Management* (Wiley, 1997). Core idea: winners rarely go far against the entry, while losers often do. — [NexusFi: MAE](https://nexusfi.com/a/risk-management/maximum-adverse-excursion-mae)
- [OPINION][SNIPPET] LuxAlgo on reading MFE and MAE distributions. — [LuxAlgo: MAE/MFE distributions](https://www.luxalgo.com/library/concept/mae-mfe-distributions/)
  - Use MFE percentiles (50th, 75th, 90th) for multi-level targets.
  - If winners' MFE gap is wide and right-skewed, replace the fixed target with a trailing or time exit.
  - Fixed exits cap what you can observe: a trade stopped at 1R cannot show MAE much beyond 1R.
- [Tool article with one XAUUSD example] MQL5 article 23245 (Silvina Duarte, Jul 2026) builds an MAE/MFE analyzer. — [MQL5 article 23245](https://www.mql5.com/en/articles/23245)
  - Method: groups deals by position ID; measures MAE and MFE from M1 bars.
  - Stop rule: "beyond winners p90 MAE". Target rule: "near winners median MFE".
  - XAUUSD example: 1,382 trades, 55% winners.
    - Winners' MAE: median 218, p90 1,090 points.
    - Winners' MFE: median 442, p90 1,871 points.
    - Exit efficiency: 33% of the move kept.
    - Losers' MAE: median 419, p90 2,248 points. Losers' MFE: median 122 points.
  - Caveat: "Reliable percentiles need a few hundred trades".
- Edge ratio (E-ratio), first described by Curtis Faith in *Way of the Turtle*: average ATR-normalised MFE ÷ average ATR-normalised MAE over N bars. — [StrategyQuant](https://strategyquant.com/blog/edge-ratio-and-true-out-of-sample-analysis/)
  - StrategyQuant found that in-sample edge ratio correlates with out-of-sample edge ratio, but correlates weakly with out-of-sample net profit.
  - Random entries give about 1.0 (an example: R5 = 1.01). — [MoneyShow](https://www.moneyshow.com/articles/daytraders-42522/)
- The MT5 tester report plots positions on MFE–Profit and MAE–Profit charts. Holding time is measured to complete closing and "does not take into account partial closing". — [MT5 Help: Testing report](https://www.metatrader5.com/en/terminal/help/algotrading/testing_report)
- [OPINION][SNIPPET] Put the first target where 70–80% of trades reach, and take 50–75% there. This is a day-trading rule of thumb that contradicts the trend-following evidence in Q1. — [NexusFi: MFE](https://nexusfi.com/a/risk-management/maximum-favorable-excursion-mfe)

### Inferences
**Recipe for GoldTrendGuard.** Log these in the Lab EA, per position:
- R result
- MFE_R and MAE_R
- MFE and MAE at bars 6, 12, 24, 48 and 120
- the bar at which MFE occurred
- give-back = MFE − final
- exit reason
- a scratch flag

Then:
1. **Stop (Sweeney).** If p90 of the MAE (before +1R) of eventual ≥2R winners is well inside 1R (2.5 ATR), test a tighter initial stop. If it is near 1R, the stop is not too wide.
2. **Breakeven at x.** From a *no-breakeven* run, sum two quantities:
   - (a) the R lost by trades that reached +x, fell back below entry, and finished below 0. This is the loss breakeven would avoid.
   - (b) the R earned by trades that reached +x, dipped to entry, then finished ≥ +1R. This is the profit breakeven would cut.
   - Breakeven at x is justified only if (a) > (b) out of sample.
3. **Partial or target at x.** Use the martingale benchmark [MATH from the a/m result]: with the stop at entry, P(reach kR before 0 | at +xR) = x/k. For example, P(2R before BE | at 1R) = 0.50, and P(3R before BE | at 1R) = 0.33.
   - Empirical rate *above* the benchmark → persistence → do not scale out at x.
   - Empirical rate *below* the benchmark → reversion → a partial or target at x adds value.
   - The chandelier makes this approximate. Run it on the no-breakeven, wide-trail variant.
4. **Time stop (N, X).** Exit stalled trades only if E[final R | below X at N] < E[R at N | the same trades] (Q4).
5. **Edge-ratio curve.** Compute E-ratio(N) for N = 6…240 bars, normalised by ATR(14) at entry.
   - Rising with N → trend edge persists → avoid early partials or targets.
   - Peaks early, then decays → earlier exits are justified.
- Choose levels from coarse grids and confirm on the existing anchored walk-forward. With a few hundred trades, percentile estimates are noisy.

### Gaps
- I could not access Sweeney's book, Davey's MFE/MAE chapters, or a Build Alpha-specific MFE/MAE article (search found only Build Alpha's settings guide).
- I found no published gold-H1 continuation-probability statistics.

---

## Q7. The mathematics: expectancy, break-even win rate, and what 55–60% with PF ≥ 1.6 requires

### Takeaway
- Exits cannot create edge under a martingale. They only slide the system along the break-even curve b = (1 − W)/W.
- With persistent drift, they cut expectancy in proportion to the exposure they remove.
- Holding expectancy fixed while raising the win rate requires a *higher* PF: about 1.74 at 55% and about 1.83 at 60%, with the average loss unchanged. PF 1.6 at 55% or 60% means 18% or 27% *lower* expectancy per trade than today.

### Cited Findings
- Expectancy = (win rate × average win) − (loss rate × average loss). — [StickyTrades](https://stickytrades.com/post/scaling-out-vs-all-out-exits-what-partial-profit-taking-really-does-to-your-expectancy)
- Profit Factor = gross profit / gross loss. — [MT5 Help: Testing report](https://www.metatrader5.com/en/terminal/help/algotrading/testing_report)
- [MATH] Optional stopping theorem: nothing can be gained on average by stopping play using information so far. Random-walk barrier result: P(reach m before 0 | start a) = a/m. — [Wikipedia](https://en.wikipedia.org/wiki/Optional_stopping_theorem)
- [PEER] A stop-loss overlay has a negative stopping premium under a random walk, and can add value under momentum or regime switching. Empirically, on index futures, some stop-loss rules raised return and cut volatility at longer frequencies. The 2008 working paper reports +50 to 100 bp per month during stop-out periods. — [Kaminski & Lo, J. Financial Markets 18 (2014) 234–254](https://ideas.repec.org/p/hhs/sifrwp/0063.html)
- Typical trend-following win rates:
  - Clenow is "happy winning 30% to 40%". — [Opalesque](https://www.opalesque.com/OFI1356/Quantitative_Modeling_Expert_Lays_Bare_Trend_Following_Mathematical356.html)
  - [SNIPPET] Quantified Strategies cites a typical 20–40%, usually below 50%. — [Quantified Strategies](https://www.quantifiedstrategies.com/?p=1175294)

### Inferences
**Identities** [MATH; W = win rate, b = average win / average loss, AL = average loss]
- PF = W·b / (1 − W)
- Break-even win rate W* = 1/(1 + b)
- **E = (PF − 1)·(1 − W)·AL**
- So PF = 1 + E / ((1 − W)·AL): at fixed E and AL, a higher W *requires* a higher PF.

**Baseline.** With W = 0.42 and PF = 1.57: b = 2.17, E = 0.33·AL, break-even win rate 31.6%.
- The owner's "average win ≈ 2× average loss" is slightly inconsistent with PF 1.6 at 42%; that combination would need b ≈ 2.2.

**Targets.** Computed with `exit_sim2.py` (algebra), assuming an unchanged average loss:

| Target win rate | PF to keep E | Payoff to keep E | Payoff needed for PF 1.6 | E at PF 1.6 (vs baseline) |
|---|---|---|---|---|
| 50% | 1.66 | 1.66 | 1.60 | 91% |
| 55% | 1.74 | 1.42 | 1.31 | 82% |
| 60% | 1.83 | 1.22 | 1.07 | 73% |
| 65% | 1.95 | 1.05 | 0.86 | 64% |

**Why exits that raise the win rate lower the payoff** [MATH].
- Under a martingale, E = 0, so W·AW = (1 − W)·AL exactly. Any rise in W must cut b to (1 − W)/W.
- With drift μ, Wald's identity gives E[gross] = μ·E[size-weighted bars in the market]. Exits that raise W (early breakeven, partials, targets, tight trails) shorten the exposure of the right tail, so they cut E.
- An exit can raise W *and* E only where the data show adverse conditional drift: stalled or failed breakouts, or reversion after a given R level.

**Simulation design** [SIM]. Scripts: `exit_sim2.py` and `exit_sim3.py` in the session scratchpad (`C:\Users\you\AppData\Local\Temp\claude\ee5901f3a0c8dd3c\431e62e6-336d-49d1-849c-b829d793f605\scratchpad\`). The scratchpad is temporary.
- **Paths:** Gaussian price paths in ATR units, 4 sub-steps per bar, bar σ = 0.625 ATR.
- **Exits:** exact Brownian-bridge barrier detection with fills at the barrier (continuous monitoring, like real ticks).
- **Rules modelled:** stop 2.5 ATR = 1R; breakeven to +0.03R gross (+0.01R net); chandelier 4 ATR from the highest high, updated at bar close; 600-bar cap; cost 0.02R round trip; no regime-flip exit.
- **Sample:** 12,000 trades per model, with common random numbers across variants. Standard error of E is about 0.01–0.02R. Drawdown is the median max drawdown over blocks of 300 trades, in R.
- **Models:**
  - RW: no drift.
  - TREND: constant drift 0.02 ATR per bar.
  - MIX: 30% of trades are trends with drift 0.08 ATR per bar over an exponential duration (mean 120 bars); 70% are failed breakouts with drift −0.01 ATR per bar for 48 bars.
  - TREND and MIX drifts were calibrated so the baseline PF is about 1.6–1.75.
- **Limits:** no fat tails, no volatility clustering, no news or rollover spread spikes, constant ATR per trade.
- The simulated baseline wins 52–53% because about 18–19% of trades are +0.01R breakeven scratches counted as wins. Only 33–34% of trades are wins above +0.1R. This compares with 42% in the real EA.

**Condensed simulation results.** E change is versus each model's own baseline. RW expectancy was ≈ −0.02R (−cost) for every row.

| Rule (else baseline) | RW win rate | TREND win rate per position (MT5 deals) | TREND PF | TREND E | MIX PF / E |
|---|---|---|---|---|---|
| Baseline | 47.1% | 53.4% | 1.67 | +0.304R | 1.75 / +0.354R |
| No breakeven | 32.1% | 39.4% | 1.66 | +8% | 1.73 / +5% |
| Breakeven 0.5R | 63.6% | 68.2% | 1.65 | −31% | 1.77 / −25% |
| 50% @ 1R + breakeven | 49.1% (65.9%) | 55.3% (71.2%) | 1.45 | −35% | 1.46 / −40% |
| 33% @ 1R + breakeven | 49.1% (65.9%) | 55.3% (71.2%) | 1.53 | −24% | 1.57 / −27% |
| TP 2R | 47.1% | 53.4% | 1.38 | −44% | 1.31 / −59% |
| Time stop: below +0.5R at bar 24 | 47.4% | 52.8% | 1.63 | −16% | 1.76 / −10% |
| Chandelier 5 ATR | 48.3% | 54.8% | 1.88 | +34% | 1.92 / +25% |
| Breakeven 0.75R locking +0.1R + chandelier 5 | 54.8% | 60.5% | 1.81 | +8% | 1.92 / +9% |
| 25% @ 0.75R + breakeven + chandelier 5 | 57.1% (72.7%) | 62.4% (76.8%) | 1.71 | −11% | 1.75 / −15% |
| 33% @ 1R + breakeven + chandelier 6 | 50.0% (66.6%) | 56.2% (71.9%) | 1.78 | +15% | 1.77 / +1% |

- **Reading the table:**
  - A 55–60% win rate is reachable with *zero edge*: breakeven at 0.75R locking +0.1R wins 54.8% on a random walk. Win rate is not evidence of edge.
  - In the drifting models, the only rows that keep or raise expectancy versus today's baseline pair a win-rate-raising rule with a *wider* trail.
  - Compared with that same wider trail on its own, the win-rate-raising part still costs 13–33% of expectancy.
- **Implication.** The owner's target is achievable only if one of three things holds:
  1. Gold H1 shows measurable reversion after about 0.75–1R, which the Q6 continuation test can detect.
  2. A wider trail genuinely adds expectancy on gold ticks, funding a modest partial or lock.
  3. Entry filters remove losing trades. This is outside this note's scope.

#### Suggested test matrix (MT5, real ticks, 2022–2026, anchored walk-forward; rank on per-position E in R and return/max DD)
1. Baseline with per-position logging and the scratch count (Q6, Q8).
2. Trail width: chandelier {4, 5, 6} ATR.
3. Breakeven: {off, 0.75, 1.0, 1.25R} × lock {+spread, +0.1R, +0.2R}.
4. Partial: {0, 25%, 33%} × {0.75R, 1R}, with breakeven after the partial.
5. Time stop: {24, 48} bars × condition {below 0R, below +0.5R}.
6. TP on the runner only: {none, 4R, 6R}.

Accept a variant only if all of the following hold:
- Per-position E and return/DD are not worse in-sample.
- The variant holds in each out-of-sample year.
- Results are stable across neighbouring parameter values.

### Gaps
- The drift hitting-probability formula and Wald's identity are standard results that I did not fetch from a source. The simulation reproduces both numerically: RW expectancy ≈ −cost for every rule, and E ≈ μ × size-weighted bars − cost.
- I found no published gold H1 estimates of conditional drift after breakouts. The models' drift values are assumptions.

---

## Q8. How MT5's Strategy Tester counts "Profit Trades (% of total)" with partial closes

### Takeaway
MetaQuotes defines Total Trades as "deals resulted in fixing a profit/loss", and Profit Trades (% of total) as the share of those trades. A partial close is an exit deal that fixes P/L, so each partial close should count as its own "trade". The report's win rate, Expected Payoff (per deal) and average trade figures then differ from per-position statistics.

I found no explicit MetaQuotes sentence about partial closes, nor about whether commission or swap is included when classifying a deal. Verify both with a test.

### Cited Findings
- Verbatim definitions. — [MT5 Help: Testing report](https://www.metatrader5.com/en/terminal/help/algotrading/testing_report)
  - Total Trades: "the total number of trades (deals resulted in fixing a profit/loss)".
  - Total Deals: "the total number of deals".
  - Profit Trades (% of total): "the amount of profitable trades and their percentage in the total trades".
  - Expected Payoff: "the average return of one deal".
  - Average profit trade: "the total of profits divided by the number of winning trades".
  - Exit diagrams count "market exit deals (closure, partial closure and reversal of positions)".
  - Holding time "does not take into account partial closing or position reversal".
  - MFE and MAE charts plot positions.
- An example report shows "Total Deals is 1,222 (entry + exit per trade)" alongside "Total Trades is 611". This is consistent with trades = exit deals when there are no partial closes. — [MQL5 blog, P. Bertram, Jun 2026](https://www.mql5.com/en/blogs/post/770779)
- [SNIPPET] Partial closes and volume increases add deals to one position, so averages should be rebuilt from closed trades, not deals. — [PineConnector](https://www.pineconnector.com/blogs/pico-blog/mt5-strategy-tester-report-explained)
- Per-position statistics can be rebuilt by grouping deals by position ID. The MQL5 MAE/MFE analyzer does exactly this. — [MQL5 article 23245](https://www.mql5.com/en/articles/23245)
- [OPINION] Log partial fills as one trade, not several. — [StickyTrades](https://stickytrades.com/post/scaling-out-vs-all-out-exits-what-partial-profit-taking-really-does-to-your-expectancy)

### Inferences
- **The win-rate inflation can be large** [SIM, TREND model]:

| Variant | Per-position win rate | Deal-counted win rate |
|---|---|---|
| 50% @ +1R + breakeven | 55.3% | 71.2% |
| 50% @ +0.5R + breakeven | 70.7% | 82.8% |
| 25% @ +0.75R + breakeven + chandelier 5 | 62.4% | 76.8% |

  - A "55–60%" goal could appear met in the report while true expectancy fell 30–60%.
- **Other report statistics are also per deal:**
  - Expected Payoff and average profit or loss trade shrink as the number of deals grows.
  - Consecutive wins and losses count deals.
  - PF can drift toward 1 if the remainder closes at a loss after a profitable partial, because both gross profit and gross loss grow.
- **Breakeven + spread scratches with tiny positive P/L count as profit trades.** Whether commission and swap enter that classification is unverified, so the EA's current 42% may include such scratches. Count exits with |net| < 0.1R.
- **Verification and fix:**
  1. Run a short test with a forced partial close. Check that Total Trades = positions + partial closes, where positions = the number of entry deals.
  2. Add an OnTester() routine that:
     - selects history with HistorySelect;
     - sums DEAL_PROFIT + DEAL_COMMISSION + DEAL_SWAP per DEAL_POSITION_ID;
     - reports the per-position win rate, the scratch share, the average win and loss in R, and expectancy in R, through Print, a file, or the custom optimisation criterion.

### Gaps
- No MetaQuotes source states explicitly that each partial close is a separate trade. The inference rests on the definition text and the 2-deals-per-trade example.
- It is not confirmed whether the profit/loss classification uses deal profit alone or profit + commission + swap.
- Behaviour for close-by operations was not checked.
