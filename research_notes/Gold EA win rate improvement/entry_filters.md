# Entry Filters for Reducing False Breakouts in Donchian / Channel-Breakout Trend Entries (XAUUSD H1 focus, as of Nov 2026)

System being improved: XAUUSD H1. Entry on a fresh close beyond the 20-bar Donchian high/low, only in the direction of a D1 regime (close vs SMA200 AND vs close 50 days earlier). Stop 2.5 x ATR(14,H1), breakeven at +1R, 4 x ATR chandelier, exit on regime flip. Backtest 2022-2026: about 42% win rate (WR), profit factor (PF) about 1.6, average win about 2x average loss.

Evidence grades used below:
- **A**: peer-reviewed, or multi-market and multi-decade, cost-inclusive, with significance or out-of-sample (OOS) testing.
- **B**: careful practitioner study with costs and an explicit control (random baseline, year split, or rolling OOS windows).
- **C**: practitioner or vendor backtest that is in-sample, single-market, unclear on costs, or partly unverifiable.
- **D**: rule of thumb or claim with no data.

Tags: [gold] = XAUUSD/GC evidence. [FX], [futures-D1], [equities] = borrowed from another market or timeframe. [bull] = the sample includes the 2024-2026 gold bull market or a mostly rising window, which inflates long-side breakout results.

**Overall finding: no entry filter was found with gold-specific, cost-inclusive, OOS evidence of raising breakout win rate.**

---

## Q1. Trend-strength filters: ADX (level and slope, H1 vs D1), efficiency ratio, R-squared / regression slope

### Takeaway
None of the tests below are on gold. ADX level filters cut trade counts by roughly 35-60% but did not reliably raise breakout win rate or expectancy out-of-sample:
- In a 2026 cost-inclusive FX study, ADX filters reduced the number of robust settings, and filtered trade sets behaved like random removal.
- In a 2016-2026 test on 12 daily futures, the best breakouts came from **low**-ADX conditions.

No usable evidence was found for efficiency-ratio or R-squared filters on breakouts.

### Cited Findings
- **Formiq, ADX filters on USD/JPY** [B, FX, M15/H1/H4, 2024-2025, costs included]. Published 10 Sep 2026. — [Formiq, "Do Trend Filters Remove False Signals? 1,596 Backtests"](https://formiq.jp/blog/false-signal-filters)
  - Design: six filters (ADX >= 20/25/30, +DI > -DI, 50-bar MA rising, 200-bar MA rising) were added as entry-only filters to 38 published rule sets. Exits were unchanged.
  - Costs and fills: 0.3-pip spread, fills at the signal-bar close, no slippage.
  - Control: each filtered set was compared with 1,000 random draws of the same number of trades.
  - Settings profitable in both 2024 and 2025:

    | Timeframe | No filter | ADX >= 20 | ADX >= 25 | ADX >= 30 |
    |---|---|---|---|---|
    | H1 | 27 | 18 | 10 | 12 |
    | H4 | 16 | 14 | 11 | 12 |
    | M15 | 13 | 6 | 4 | 7 |

  - All nine ADX cells fell below the unfiltered count.
- **Same study, worked example: MACD(12,26,9) on H1 with ADX >= 25.** — [Formiq](https://formiq.jp/blog/false-signal-filters)

  | Year | Trades | Win rate | Pips/trade | Annual pips |
  |---|---|---|---|---|
  | 2025 unfiltered | 451 | 38.58% | +4.93 | +2,223.6 |
  | 2025 ADX >= 25 | 204 | 40.69% | +2.21 | +451.0 |
  | 2024 unfiltered | 423 | 39.95% | +7.45 | +3,152.1 |
  | 2024 ADX >= 25 | 168 | 46.43% | +8.03 | +1,349.2 |

  - The 247 trades the filter removed in 2025 averaged +7.18 pips at a 36.84% win rate. They had a lower win rate but **higher** expectancy than the trades it kept.
- **Same study, overall:** — [Formiq](https://formiq.jp/blog/false-signal-filters)
  - Across 1,348 filter-vs-random comparisons, the kept trades beat the full set on pips/trade in 52.4% of cases.
  - 72 comparisons fell outside the random 95% band, versus about 67 expected by chance.
  - One exception: on H4 in 2025, ADX 25 improved 29 of 38 settings (10 of 38 in 2024).
  - The author concludes that ADX as an entry filter "did not work here", and that a direction filter does "not avoid false signals".
- Per a search snippet of the same article: ADX >= 30 on H4 in 2025 raised the median win rate from 42.05% to 44.00% while cutting trades from 4,660 to 847. — [Formiq](https://formiq.jp/blog/false-signal-filters) (snippet; not visible in the fetched summary)
- **Tradeify, ADX at signal on 12 futures** [C, futures-D1, Nov 2016-Nov 2026, in-sample, commissions excluded from these figures, bull]. — [Tradeify, trend-following guide](https://tradeify.co/education/trend-following)
  - Rules: close beyond the 50-session high/low, entry next open, 2 x ATR(14) stop, exit on a close beyond the 25-session opposite channel.

    | ADX(14) at signal | Trades | WR | Total | PF | Max DD |
    |---|---|---|---|---|---|
    | No filter | 504 | 27.8% | +64.7R | 1.19 | 56.0R |
    | ADX >= 25 | 319 | 27.6% | +58.3R | 1.26 | 37.4R |
    | ADX 20-25 | 290 | 25.2% | +17.9R | 1.09 | 38.6R |
    | ADX < 20 | 284 | 29.9% | +65.4R | 1.34 | 39.2R |

  - Each bucket was run as a separate test, so trade counts overlap (they sum to 893, not 504).
  - Author's conclusion: "The 'strong trend' filter did not pick out better breakouts." Drawdown fell mainly because trades were skipped.
- [C/D] A book excerpt reports that adding an ADX filter to a DMI system worsened overall performance. — [Mechanical Trading Systems (Wiley), "DMI with ADX" excerpt](https://www.oreilly.com/library/view/mechanical-trading-systems/9780471730972/chapter03-sec012.html)
- **Alpha Algo, ADX variants on NQ** [C, vendor, partly paywalled]. — [Alpha Algo](https://algotr.substack.com/p/stop-trading-in-chop-start-using)
  - Tested a 20-day breakout on 240-minute bars with ADX > 20/25/30, ADX rising, and ADX > 20 and rising.
  - Claims a basic filter improved the baseline by 28%, and a 20-filter grid improved it by "122.32 percent return on risk".
  - Costs, OOS design and trade counts are not visible.
- [C] Quantified Strategies: a BTC 15-day Donchian breakout taken "after a period with a lower ADX reading" had 35 trades and 63% winners. No unfiltered comparison was given. — [Quantified Strategies, "15 Ways to Use Technical Indicators for Breakouts"](https://quantifiedstrategies.substack.com/p/15-ways-to-use-technical-indicators)
- **Efficiency ratio** [D]. — [Oxfordstrat](https://oxfordstrat.com/?p=5282); [TradingView, Kaufman ER strategy KL](https://tradingview.com/script/WRhJ1RJb-Kaufman-s-Efficiency-Ratio-Strategy-KL)
  - Oxfordstrat's KAMA tests sweep ER length and filter index and report PF, Sharpe and percent profitable, with no with/without trade-count comparison.
  - The author of one TradingView ER strategy reported better results when ER was **not** used for entry confirmation.

### Inferences
- **Size of the effect.** In the examples above, ADX filters moved WR by about -2.6 to +6.5 percentage points (pp) while cutting 35-60% of trades.
  - Tradeify: 25.2-29.9% across buckets vs 27.8% unfiltered.
  - Formiq MACD example: +2.1 pp in 2025, +6.5 pp in 2024.
  - Profit per trade rose in some cells and fell in others, which is consistent with a near-null filter.
- **Formiq 2025 shows the exact failure mode to avoid:** WR rose 2.1 pp while expectancy per trade fell by more than half, because the removed trades were the more profitable ones.
- **Why ADX at the signal bar can backfire.** Wilder-smoothed ADX(14) lags by roughly 27 bars. When a fresh 20-bar break happens with high ADX, the move is often mature. A break with low ADX comes out of a range.
  - Tradeify's best bucket (ADX < 20, PF 1.34 vs 1.19) fits this. A rule like "ADX >= 25 at entry" may remove early-trend breakouts.
- **H1 vs D1.** The D1 regime filter (SMA200 plus 50-day rate of change) already gates direction and long-horizon trend, so a D1 ADX gate is largely redundant.
  - H1 ADX gates were the worst cells in Formiq (robust H1 settings fell from 27 to 10 at ADX >= 25).
  - H4 was the only timeframe with a positive exception, and only in one year.

#### Candidate rules for XAUUSD H1 (test each with one pre-registered value)
- **T1, low-ADX origin (a compression-style proxy):** the highest ADX(14,H1) over the 10 bars before the breakout bar is below 25 (alternative: 20). Expect roughly 40-50% fewer trades. Evidence: Tradeify ADX < 20 bucket, futures-D1, in-sample.
- **T2, trend-strength gate:** ADX(14,H4) >= 20 on the last closed H4 bar. Expect 30-50% fewer trades and a WR change within about ±3 pp.
- **T3, efficiency-ratio gate:** ER(20,H1) = |C - C[20]| / sum of |C - C[-1]| over 20 bars, required >= 0.30. No supporting evidence; low priority.
- **R-squared / slope gate:** R-squared of 30 H1 closes against time >= 0.5. No evidence; low priority.
- Avoid "ADX rising" rules on H1. They add free parameters to a noisy series.

### Gaps
- No ADX, ER or R-squared filter test on XAUUSD or GC at any timeframe was found.
- LeBeau & Lucas's "rising ADX" findings could not be located in primary form.
- Kaufman's book tests of ADX/ER filters on breakout systems were not retrieved.

---

## Q2. Volatility contraction before the breakout (NR4/NR7, BB squeeze / BB-width percentile, Donchian width vs ATR, ATR ratio), and exhaustion after volatility spikes

### Takeaway
Short-horizon compression (squeeze, NR7) predicts calmer conditions, not direction. The best-documented tests (equities, daily) found squeeze breakouts **worse** than plain breakouts, and there are no gold statistics.

The strongest evidence in this catalogue points the other way. Trend signals taken when volatility is in the top quartile of its multi-year norm earned roughly zero Sharpe after costs, across decades of futures data. That supports a **high-volatility veto or risk attenuation**, not a squeeze requirement.

### Cited Findings
- **Quanterlab, squeeze vs plain breakout** [B, equities, S&P 500, daily, 2006-2025, twenty one-year OOS windows, 0.1% cost per side]. — [Quanterlab, "The Calm Before More Calm"](https://quanterlab.com/research/the-calm-before-more-calm-the-ttm-squeeze-the-bollinger-squeeze-and-volatility)
  - Design: 36 settings (27 TTM, 9 Bollinger). Main setting: BB(20,2) inside KC(20,1.5) for at least 5 sessions. Long-only, up to 10 positions, exit on a close below the 20-day average.
  - Daily Sharpe: squeeze breakout -0.28, plain 20-day-high breakout -0.03, SPY 0.51.
  - The squeeze version led in 7 of 20 windows, with a mean window gap of -3.17 pp. The block-bootstrap probability that it beats the plain breakout was 4.0%.
  - After an upward squeeze, the following week was about 7% calmer (88-96 across settings).
  - Volatility clustering: the calmest decile of days was followed by a week about 12% calmer, and the most volatile decile by a week about 15% more volatile.
  - Conclusion: compression says "neither ... which way the price goes".
  - Caveats: the number of alternatives tried is unknown, and there is survivorship bias.
- [C, equities] Finlab: a BB squeeze rule on S&P 500 stocks had Sharpe 0.70 and 8.0% CAGR, below its benchmarks. On QQQ it beat buy-and-hold in 0 of 9 settings. — [Finlab](https://finlab.finance/en/blog/bollinger-bands-strategy-backtest) (search snippet)
- [C, equities, daily] Bulkowski NR7 (search snippet; the site blocked direct fetch). Upward breakouts in bull markets failed about 46% of the time at a 5% failure threshold, with an average rise of about 7%. His trading table showed net losses in 3 of 4 market/direction cases. The data is dated. — [Bulkowski, NR7](https://thepatternsite.com/nr7.html)
- [C] RIP Backtest labels a narrow-range-day breakout on ES 1-minute bars "No proven edge". — [RIP Backtest](https://ripbacktest.com/) (snippet)
- [C, vendor] Chartmath reports 529 trades, 50.2% WR and +2.29% per trade for an NR7 bull-break screen. Self-reported. — [Chartmath](https://chartmath.com/screens/nr7-bull-break-daily)
- [C, futures-D1, bull] Breakouts with ADX(14) < 20 at the signal (a proxy for breaking out of a range) had PF 1.34 and WR 29.9%, versus 1.19 and 27.8% unfiltered. — [Tradeify](https://tradeify.co/education/trend-following)
- **Carver, trend performance by volatility regime** [A-/B, pooled futures, daily, 1970s to early 2021, after costs, positions already volatility-scaled]. — [Carver, qoppac blog, Mar 2021](https://qoppac.blogspot.com/2021/03/does-it-make-sense-to-change-your.html)
  - Regime measure: current daily % volatility divided by its 10-year rolling average, lagged one day. Regimes use backward-looking quantiles: low = bottom 25%, high = top 25%.
  - Sharpe after costs (low / medium / high volatility):

    | Rule | Low | Medium | High |
    |---|---|---|---|
    | EWMAC 4_16 | 0.334 | 0.255 | -0.106 |
    | EWMAC 16_64 | 0.481 | 0.380 | 0.043 |
    | EWMAC 64_256 | 0.462 | 0.340 | 0.002 |

  - Medium vs high differences were significant (p about 0.00) for all momentum rules.
  - High-volatility Sharpe ratios were also about zero before costs, so this is "not just a cost story".
  - Recommended fix: multiply forecasts by L = 2 - 1.5Q, where Q is the volatility percentile. Smooth L with a 10-day EWMA and cap forecasts at ±20.
  - Sharpe with the fix: 2_8 rose from 0.43 to 0.52, 16_64 from 1.01 to 1.07, 64_256 from 0.96 to 1.00. For the fastest rule, p was about 0.00002.
- [C] A QuantConnect replication of strategy #13 in Carver's *Advanced Futures Trading Strategies* (multiplier between 0.5 and 2 by volatility regime) reports significantly higher risk-adjusted returns. — [QuantConnect](https://www.quantconnect.com/research/15989/futures-trend-following-and-carry-in-different-risk-regimes/)
- [B] NBIM: single-asset time-series momentum return profiles generally deteriorate when the asset's volatility is high. — [NBIM discussion note 2014](https://www.nbim.no/en/news-and-insights/publications/discussion-notes/2014/momentum-in-futures-market/)

### Inferences
- **Two different "volatility filters" are often conflated:**
  1. *Compression as an entry requirement* (NR7, squeeze, low BB width, narrow Donchian width relative to ATR). The evidence is weak to negative, and none is on gold. The contraction-expansion mechanism predicts a bigger range, not direction or follow-through.
  2. *High relative volatility as a veto or attenuator.* This has the best mechanism and data (volatility clustering, and trend Sharpe near zero in the top-quartile regime). It mainly reduces drawdown and raises Sharpe. Its effect on win rate is not reported anywhere.
- **Carver's result applies to this EA.** His positions are already volatility-scaled, and so are the EA's (ATR stop with fixed-percent risk). The result says that even after scaling, entries in high relative volatility have little edge.
- **Gold-specific caution:**
  - The EA's best OOS years (2025 PF 2.11, 2026 PF 5.94 on only 29 trades, from the project's walk-forward notes) coincided with the strongest rally. Gold was up 62.6% in 2025 according to [MQL5 blog 781354](https://www.mql5.com/en/blogs/post/781354).
  - A short-lookback volatility veto could remove exactly those trades, so it must be evaluated year by year.
  - Carver's 10-year normalisation is much slower than anything a 2022-2026 H1 dataset allows. Use the longest D1 history the broker provides.

#### Candidate rules for XAUUSD H1
- **V1, daily volatility-regime attenuation (top priority to test).**
  - Volatility: σ_D = 20-day standard deviation of daily log returns, or ATR(20,D1)/Close.
  - Normalise: norm = σ_D / mean(σ_D over the trailing 3-5 years, or as long as data allows).
  - Q = percentile of norm over the same window.
  - Risk multiplier = clamp(2 - 1.5Q, 0.5, 1.0), smoothed with a 10-day EMA. The cap at 1.0 means risk never rises above baseline.
  - Hard-veto variant: no new entries when Q >= 0.90.
  - Expected effect: no trade cut for the multiplier; about 10% cut for the veto (by construction). WR probably unchanged; drawdown should fall.
- **V2, short-term spike veto:** skip if ATR(14,H1)/ATR(200,H1) >= 1.8 at the signal, or if the prior D1 true range >= 2.5 x ATR(20,D1). Indirect evidence only (volatility clustering).
- **V3, compression requirement (low priority):** one of the following, measured before the signal bar:
  - Donchian(20,H1) width / ATR(100,H1) in the bottom 30% of the trailing 500 bars;
  - BB-width(20,2,H1) in the bottom 20% of the trailing 500 bars, at some point within the last 10 bars;
  - the prior D1 bar is an NR7 or NR4, allowing that next session's H1 breakouts only.

  Expect a 50-70% trade cut. The evidence is negative in equities.

### Gaps
- No NR7, NR4, squeeze or BB-width statistics on XAUUSD or GC were found, which matches earlier project research.
- Crabel's and Connors/Raschke's original NR4/NR7 figures were not retrieved.
- Carver's dataset ends in 2021, before gold's 2024-2026 regime.
- No study tests a short-horizon ATR ratio (e.g., ATR5/ATR50) as a breakout filter.

---

## Q3. Breakout-confirmation rules (minimum close beyond the level in ATR, close location in the bar, two-bar/time confirmation, spike-bar avoidance)

### Takeaway
No quantified out-of-sample test of these confirmation rules was found for gold, FX or futures:
- ATR-scaled penetration buffers;
- close-location requirements;
- two-close confirmation;
- spike-bar vetoes;
- the Turtle "last breakout was a winner" skip.

The adjacent evidence is limited:
- Fading daily futures breakouts lost money, so breakout signals do carry directional information.
- In equities, high-volume breakouts retest more often.
- On gold H1, hour-based breakouts showed no edge over random entries.

### Cited Findings
- [A-, equities] Brock, Lakonishok & LeBaron (1992) tested trading-range-break rules on the DJIA (1897-1986) with and without a 1% band. Buy signals earned higher returns than sell signals. — [IDEAS/RePEc](https://ideas.repec.org/a/bla/jfinan/v47y1992i5p1731-64.html)
- [C, futures-D1, bull] **Fading breakouts loses.** Trading the same 50-session breakout signals in the **opposite** direction (2-ATR stop, 2-ATR target, 20-session limit) gave 1,061 trades, 47.8% WR, -47.2R and 68.5R max drawdown. — [Tradeify](https://tradeify.co/education/trend-following)
- [C, equities, daily] Bulkowski: 53% of breakouts throw back overall, but 70% do when breakout volume is above its 30-day average. A "strong" breakout bar is therefore more likely to retest. — [TradingMarkets, Bulkowski](https://tradingmarkets.com/recent/two_patterns_you_never_heard_of_throwbacks_and_pullbacks-676785)
- [D] Turtle System 1 filter: ignore a 20-day breakout if the previous 20-day breakout signal, whether traded or not, would have been a winner. 55-day breakouts are always taken as a failsafe. The rule is documented, but no with/without statistics were found. — [Stockopedia, Turtle rules](https://www.stockopedia.com/content/turtle-trading-rules-trend-following-investing-based-on-20-55-day-highs-58024) (rule as quoted via search results)
- [B, gold] Nambala, gold H1, real bid/ask, $0.07/oz commission plus stop slippage, random-entry baseline. An Andrea Unger-style hourly breakout made 0.000R over 4,340 trades, and random entries in the same hours did better. — [MQL5 blog 777404](https://www.mql5.com/en/blogs/post/777404)

### Inferences
- **The EA already uses the standard confirmation:** a close beyond the channel, not a wick touch.
- **Cost of extra confirmation.** Each additional requirement enters later. With the stop set at 2.5 x ATR from entry, risk per trade stays the same, but every true breakout's payoff shrinks by the extra distance.
  - Example: a 0.25 x ATR buffer costs about 0.25/2.5 = 0.10R per winner.
  - Breakouts that run without pausing still get through, at a worse price.
- **Spike bars.** The EA's news filter already blocks scheduled high-impact USD events, so remaining spike bars are unscheduled. A spike also inflates ATR(14), which widens the stop and shrinks the lot under fixed-percent risk. Risk per trade is therefore controlled; only follow-through is untested.
- **Acceptance criteria** for any confirmation rule are in Q8. In short, the trades a rule removes must have a WR at or below about 42% (same payoff) for PF not to fall.

#### Candidate rules for XAUUSD H1
- **C1, penetration buffer:** Close[1] >= DonchianHigh20[2] + 0.15 x ATR(14)[2] for longs (mirror for shorts). Test one alternative: 0.10 or 0.25.
- **C2, close location:** CLV = (C - L)/(H - L) of the signal bar >= 0.6 for longs (<= 0.4 for shorts).
- **C3, spike veto:** skip if the signal bar's true range > 2.5 x ATR(14) measured on the bar before. Variant: route the signal to a retest limit order instead (see Q6).
- **C4, two-close confirmation:** enter at the close of the next H1 bar only if it also closes beyond the broken level. This costs one bar of entry delay.
- **C5, Turtle last-winner skip:** skip a 20-bar signal if the previous same-direction 20-bar signal would have finished profitably under the EA's own exits (simulate it as a shadow trade). Always take 55-bar H1 breakouts as the failsafe.
- Expected trade cuts (inference): C1/C2 about 10-30%; C4 about 30-50%; C5 depends on how streaky winners are.

### Gaps
- No data was found on any of these for any market/timeframe relevant here:
  - ATR-scaled penetration buffers;
  - close location;
  - two-bar confirmation;
  - spike-bar exclusion;
  - the Turtle last-winner filter.
- The figures in Faith's *Way of the Turtle* (Donchian with 350/25-day trend filter; System 1 filter) could not be retrieved.
- BLL's band-specific trading-range-break returns were not retrieved. One secondary summary claims the 1% band improved results "across the board"; this is unverified.

---

## Q4. Overextension filters (distance from EMA20/50 in ATR, consecutive up bars, RSI extremes at the breakout)

### Takeaway
No test of RSI or distance-from-EMA vetoes on breakout entries in gold or FX was found. Equity studies (daily, no costs) show that extended breakouts pause or underperform for a few days. Over trend-following horizons, they match or **outperform** non-extended breakouts.

So an overextension veto may add a little win rate by avoiding short-term stalls, but it risks cutting the right-tail winners that a 42%-WR / 2.2-payoff system depends on.

### Cited Findings
- **ATR extension above a moving average** [C, equities, Nasdaq-100 constituents, about 25 years, daily, no costs or OOS stated, author sells a related tool]. — [backtest.substack, "Does ATR Extension Predict a Reversal?"](https://backtest.substack.com/p/does-atr-extension-predict-a-reversal)
  - Entry on the first close above MA + k x ATR(14), with MA 10-200, k 1-8 and holds of 5-150 days (2,250 combinations), compared against random entry.
  - At 5 days, extended entries underperformed random entry in nearly every combination ("consolidate, pause, and sometimes pull back"). Random entry at 5 days had PF 1.10 and 51.8% WR.
  - From about 30-60 days they outperformed, and more so at higher k. Examples at a 120-day hold:
    - MA40 + 7.0 x ATR: PF 4.07 vs 1.74 for random, 250 trades, 64.4% WR.
    - MA50 + 7.0 x ATR: PF 2.70, 452 trades, 62.4% WR.
- **Near vs far from the 50-SMA** [C, equities, six national large-cap baskets, 2021-2026, daily, 0 costs]. — [GitHub, Code-Pearl MA-distance research](https://github.com/Code-Pearl/Moving-Average-Distance-vs.-Long-Breakout-Research)
  - Close above the 20-day high, 10-session hold. "Near" means within 3% of the 50-SMA.
  - Near vs far: p = 0.543, and "NEAR beats FAR in just 1/10" groups. Distance as a continuous variable: p = 0.067.
  - Baseline: 2,679 trades, 54.91% WR, PF 1.339.
- [D] Overextension thresholds used by practitioners conflict with each other and are untested. Examples: 150% of the 10-day ATR from the 8-EMA; 3-4 x ATR above the Supertrend line. — [TheTradingPub](https://thetradingpub.com/roger-scott/my-exact-method-to-determine-if-stocks-are-overextended-the-150-atr-rule/); [Quantum-Algo](https://www.quantum-algo.com/blog/guides/supertrend-indicator-complete-guide/)
- [C, futures-D1] Breakouts taken in a mature trend (ADX >= 25) were not better than those from low ADX: PF 1.26 vs 1.34. — [Tradeify](https://tradeify.co/education/trend-following)

### Inferences
- **Interaction with breakeven at +1R.** If extended H1 gold breakouts also stall briefly, more of them will reach +1R and fall back to breakeven, which counts as a non-win.
  - A distance veto could therefore lift WR slightly.
  - The same bucket probably holds the strongest-momentum trades. Whether the veto helps or hurts PF has to be measured, not assumed.
- **Safer design:** do not veto extended signals. Route them to a retest limit order (Q6, rule P3), so a runner is only missed when it never pulls back.

#### Candidate rules for XAUUSD H1
- **O1, distance:** dist = (Close - EMA(50,H1)) / ATR(14,H1) at the signal. Veto, or route to a limit order, when dist exceeds the 80th percentile of the baseline's signal-bar distances. Freeze that threshold before testing; it is probably around 3-4 ATR.
- **O2, RSI:** RSI(14,H1) > 78 for longs (< 22 for shorts) at the signal: veto or route.
- **O3, run length:** 7 or more consecutive higher closes ending at the signal bar: veto or route.
- Always report the share of the baseline's top-decile winners removed.

### Gaps
- No RSI-at-breakout study was found for any market.
- No gold or FX test of distance-from-EMA at the breakout was found.
- Evidence on whether very strong trend signals saturate (Carver forecast capping, Lempérière et al.) was not retrieved.

---

## Q5. Multi-timeframe alignment (H4/D1 agreement) beyond the existing D1 regime filter

### Takeaway
No evidence was found that adding H4 agreement improves a D1-filtered H1 breakout. In the closest test (FX, cost-inclusive), higher-timeframe "MA rising" filters on H1 entries **reduced** the number of robust settings (from 27 to 13 with a 200-bar MA). They mainly tilted trades toward that year's price direction.

Trend filters do help random entries in general. The EA already has one, and the long-horizon layer is the part with gold-specific academic support.

### Cited Findings
- Formiq, settings profitable in both years (2024 and 2025) by direction filter: — [Formiq](https://formiq.jp/blog/false-signal-filters)

  | Timeframe | None | 50-bar MA rising | 200-bar MA rising |
  |---|---|---|---|
  | H1 | 27 | 23 | 13 |
  | H4 | 16 | 17 | 21 |
  | M15 | 13 | 18 | 16 |

  - Direction filters "lean the rule toward the year's price direction". The 50-bar slope filter on M15 improved 36 of 38 settings in 2024, when USD/JPY rose 1,633.2 pips, but only 20 of 38 in 2025.
- [C] A revisit of Tom Basso's random-entry tests found that random entries combined with a trend filter gave a steadier PF and larger average wins. Random entries with a trailing stop in range-bound markets were consistently negative. — [Nasdaq, "Revisiting Tom Basso, Part 2"](https://www.nasdaq.com/articles/revisiting-tom-basso-how-important-your-entry-trading-part-2-2016-11-12)
- [A-, gold, monthly, 1990-2015] Bartsch, Baur, Dichtl & Drobetz tested more than 4,000 gold timing rules. Only technical moving-average and momentum rules survived Hansen's SPA data-snooping test, which supports the D1 regime layer itself. — [Quantpedia summary](https://quantpedia.com/an-extensive-test-of-market-timing-strategies-in-the-gold-market/)
- [C, futures-D1, bull] Over 2016-2026 on 12 futures, longs made +124.3R and shorts lost 59.7R, partly because the window was mostly rising. — [Tradeify](https://tradeify.co/education/trend-following)

### Inferences
- **An H4 filter is likely redundant.** An H1 20-bar breakout in the D1-regime direction almost always coincides with H4 strength.
- **The non-redundant check is the intermediate swing.** The D1 regime can be long while price is in a D1 pullback (below the D1 EMA20). H1 breakouts there run against the daily swing.
- **The 2024-2026 sample flatters long-side filters.** The regime was long for most of it, so any long-side alignment filter will look good in-sample. Test 2022-2023 and short trades separately.

#### Candidate rules for XAUUSD H1
- **M1, H4 trend:** on the last closed H4 bar, Close > EMA(50,H4) and EMA(50,H4) > EMA(50,H4) six bars earlier (longs; mirror for shorts).
- **M2, D1 swing:** last closed D1 Close > EMA(20,D1) for longs (< for shorts).
- Expect 10-30% fewer trades and a small WR change.

### Gaps
- No multi-timeframe breakout study on gold was found.
- No study compared H4+D1 against D1-only filtering for H1 entries.

---

## Q6. Pullback / retest entries vs immediate market entries after a breakout

### Takeaway
No controlled backtest comparing a limit order at the broken level against a market entry was found for gold, FX or futures breakouts. The best quantitative proxy is Bulkowski's equity chart-pattern data:
- Only about 53-58% of upward breakouts return to the breakout price, typically around day 10.
- About 44% of downward breakouts never return within 30 days.
- Retests that do happen resume the trend about 86-87% of the time.

So a pure retest entry would likely miss roughly 40-50% of signals, plausibly the fastest runners, while raising the win rate of the trades it does fill.

### Cited Findings
- **Bulkowski, throwbacks and pullbacks** [C, equities, daily chart patterns]. — [TradingMarkets, Bulkowski on throwbacks and pullbacks](https://tradingmarkets.com/recent/two_patterns_you_never_heard_of_throwbacks_and_pullbacks-676785)
  - Throwbacks (after upward breakouts): 53% of 12,256 patterns.
    - Price rose for about 3 days, then returned to the breakout price by about day 10 on average.
    - The most likely gain before the turn was 6-8%, with an average of 10%.
    - After the throwback, 86% resumed upward and 14% fell below the bottom of the pattern.
  - Pullbacks (after downward breakouts): 56% of 10,878 patterns. The other 44% did not return within 30 days. After the pullback, 87% resumed downward.
- [C, secondary] A TradingView summary of Bulkowski reports throwbacks in 58% of 10,305 upward breakouts since 2000. — [TradingView](https://in.tradingview.com/chart/SPX500/QitTP6fy-Probabilities-of-Retest-Bulkowski-Throwback-Theory)
- [C] Throwbacks that did not drop below the breakout-day low were followed by an average post-breakout climb of 41.3% (1,717 samples). There is no matching "no-throwback" figure to compare against. — [Bulkowski, ThrowPull](https://www.thepatternsite.com/ThrowPull.html) (search snippet; direct fetch blocked)
- [D] A futures education guide summarises the trade-off:
  - Pullback entries give a better price and a closer stop, but "strong trends may never pull back, so you miss them".
  - Breakouts "never miss a strong trend" but have more false breakouts and extended entries.

  — [CM Elite Group](https://www.cmelitegroup.com/knowledge-hub/trend-following/)
- [D] Practitioner guidance for pullback backtests: set a maximum acceptable entry price, and accept missed entries rather than chasing. — [Entriq](https://entriq.ai/en/blog/14-pullback-backtest)
- Tradeify describes pullback entries but reports no test results for them. — [Tradeify](https://tradeify.co/education/trend-following)

### Inferences
- **Missed runners are the main risk.** The never-retest group is, by definition, the breakouts that run immediately. A PF of 1.6 at 42% WR depends on the right tail, so a pure retest rule will probably raise the WR of filled trades while putting PF at risk.
- **Retest fills improve the entry price.** A fill at the level gains the breakout bar's overshoot (signal close minus level). If that overshoot averages 0.3-0.6 ATR (an assumption to measure from the EA's logs), the gain is about 0.12-0.24R per filled trade with 1R = 2.5 ATR. It also places the stop further below the broken level.

#### Candidate rules for XAUUSD H1
- **P1, pure retest:** after a valid signal, place a limit at Level + 0.1 x ATR(14) for longs, valid for 24 H1 bars. Cancel if any H1 bar closes below Level - 0.5 x ATR (a failed breakout). Stop at 2.5 x ATR(14) from the fill.
- **P2, split entry:** half the position at market, half at the P1 limit.
- **P3, conditional retest:** market entry by default. Use the P1 limit only for extended signals (O1-O3) or spike bars (C3).
- **Metrics to report:**
  - fill rate;
  - WR and average R of filled trades;
  - total R of baseline trades that went unfilled;
  - percentage of baseline top-decile winners missed.

### Gaps
- No H1/H4 retest-frequency statistics exist for gold.
- No futures or FX study compares limit and market entries on breakouts.
- Bulkowski's performance comparison for breakouts with vs without a throwback was not retrieved (the site blocked fetching).

---

## Q7. Tick volume / volume confirmation on spot gold CFDs

### Takeaway
Some spot-FX studies find tick volume a reasonable proxy for activity (r of about 0.8-0.9 against futures or ECN volume). Others find weak correlation, and **nothing gold-specific was found**.

No evidence shows that tick-volume confirmation improves XAUUSD breakouts. In equities (real volume), high-volume breakouts retest **more** often. On XAUUSD, tick volume mostly tracks time of day.

### Cited Findings
- **Tick volume vs real volume, FX** [C]. — [CSDN, "Do Tick Volumes Work in Forex?"](https://blog.csdn.net/Luohsh1/article/details/77074988)
  - A 2013 hourly comparison found Alpari tick volume correlated with EUR/USD futures volume at r = 0.91. ECN volume correlated with futures volume at r = 0.79.
  - The same post cites Lyons (*The Microstructure Approach to Exchange Rates*) for a 0.98 correlation between tick and money volume, from 1990s data.
- [C] A 2011 *FX Trader Magazine* article by Caspar Marney reports a constant correlation between hourly traded volume and tick counts in EUR/USD and EUR/CHF. Only excerpts were seen. — [Scribd](https://www.scribd.com/document/670817609/Fx-Trader-Volume-Article)
- [C] EarnForex found EUR/USD tick volume "mostly uncorrelated" with CME futures volume in its test. It notes broker discrepancies can be significant, though general trends usually hold across brokers. — [EarnForex blog](https://www.earnforex.com/blog/do-you-believe-in-forex-tick-volume/); [EarnForex guide](https://www.earnforex.com/guides/tick-volume-in-forex)
- [C, equities, real volume] Bulkowski: breakouts on volume above the 30-day average throw back 70% of the time, versus 53% overall. — [TradingMarkets](https://tradingmarkets.com/recent/two_patterns_you_never_heard_of_throwbacks_and_pullbacks-676785)
- [B, equities, intraday, real volume] An opening-range breakout that ranks stocks by unusual opening volume returned 41.6% annualised with Sharpe 2.81 and 12% max drawdown over 2016-2023, at $0.0035/share commission. This uses exchange volume, not ticks. — [Quantified Strategies](https://quantifiedstrategies.substack.com/p/15-ways-to-use-technical-indicators)
- **Gold intraday activity** [A, gold futures]:
  - Cai, Cheung & Wong (JFM 2001) find that intraday patterns "exert a profound impact" on COMEX gold volatility dynamics. — [IDEAS](https://ideas.repec.org/a/wly/jfutmk/v21y2001i3p257-278.html)
  - Caminschi & Heaney (JFM 2014) find elevated GC/GLD volume and volatility right after the London PM fix starts. — [IDEAS](https://ideas.repec.org/a/wly/jfutmk/v34y2014i11p1003-1039.html)

### Inferences
- **Raw thresholds act as a session filter.** XAUUSD CFD tick volume counts the broker's quote updates, so it mostly encodes time of day. Hour-of-day breakout selection on gold H1 showed no edge over random entries in the same hours (Nambala, Q3). Normalise by hour.
- **Backtests may not transfer between brokers.** In real-ticks mode, the MT5 tester replays the broker's own tick history.

#### Candidate rule for XAUUSD H1 (low priority)
- **TV1:** relTV = TickVolume[signal bar] / average tick volume of the same server hour over the prior 20 trading days; require relTV >= 1.3.
- Test it only after checking that Headway's H1 XAUUSD tick volume correlates with COMEX GC hourly volume (r >= 0.7 over at least 3 months).

### Gaps
- No study comparing XAUUSD CFD tick volume with COMEX GC volume was found.
- No gold breakout test with volume confirmation was found.

---

## Q8. Known pitfalls, and the realistic size of win-rate gains from filters

### Takeaway
Filters that look good in-sample usually fail to carry forward:
- In a cost-inclusive 2026 FX study, the best filter in one year beat no filter the next year in only 38 of 114 cases.
- Filtered trade sets were statistically indistinguishable from random removal.
- On gold, careful pre-registered tests found most breakout edges near zero after costs or confined to 2022-2026.

**Realistic gain from one entry filter: about 0-5 pp of win rate, with 30-60% fewer trades.** Moving a 42% WR / PF 1.6 system to 55-60% WR through entry filters alone would take a filter that removes about 40% of losers and almost no winners. Nothing found here supports that.

### Cited Findings
- **Formiq, carry-forward and hindsight bias** [B, FX]. — [Formiq](https://formiq.jp/blog/false-signal-filters)
  - The filter that was best in 2024 beat no filter in 2025 in 38 of 114 settings (M15 19/38, H1 5/38, H4 14/38).
  - Choosing the best of six filters after seeing the year improved 17-19 of 19 bottom-half settings in every timeframe-year cell. Hindsight selection always looks good.
  - Kept trades beat the full set in 52.4% of 1,348 random-control comparisons; 72 were outside the 95% band versus about 67 expected by chance.
- **Nambala, gold** [B, gold, M5/H1, 2016-2026]. — [MQL5 blog 777404](https://www.mql5.com/en/blogs/post/777404)
  - Method: real bid/ask, $0.07/oz commission, stop slippage, at most 24 pre-registered variants, random-entry baseline with identical exits, t >= 3.3, split 2016-2021 vs 2022-2026.
  - Unger hourly breakout: 0.000R on 4,340 trades.
  - A free gold breakout EA made +0.21R, while random entries with the same exits made +0.14R.
  - The Larry Williams volatility breakout lost in every 2016-2021 variant.
  - Author: "Many gold breakouts lost in 2016-2021 and only worked in 2022-2026."
  - A machine-learning trade filter had out-of-sample AUC of 0.49-0.54, where 0.50 is a coin flip.
- [C, gold, bull] A vendor gold trend EA reported PF 1.29 in its "OOS" period 2020-2023, against 3.14 in 2024-2025 and 5.95 in 2026. Gold rose 27.4% in 2024 and 62.6% in 2025. — [MQL5 blog 781354](https://www.mql5.com/en/blogs/post/781354)
- [C, futures-D1, bull] Over 2016-2026, longs made +124.3R and shorts -59.7R. — [Tradeify](https://tradeify.co/education/trend-following)
- [A] Sullivan, Timmermann & White (Journal of Finance 1999) applied White's Reality Check bootstrap to the BLL trading-rule universe over about 100 years of DJIA data, to measure and adjust for data-snooping bias. — [RePEc](https://econpapers.repec.org/RePEc:bla:jfinan:v:54:y:1999:i:5:p:1647-1691)
- [A] Bailey, Borwein, López de Prado & Zhu propose combinatorially symmetric cross-validation (CSCV). It estimates the probability that the in-sample-best configuration underperforms out-of-sample. — [SSRN 2326253](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=2326253) (not re-fetched this session)
- [A] Harvey & Liu ("Backtesting") derive multiple-testing haircuts for backtested Sharpe ratios. — [SSRN 2345489](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=2345489) (not re-fetched this session)
- [C] Grid-searched filters with no visible OOS test, as in Alpha Algo's 20-filter grid ("+122.32%"), are the typical source of in-sample filter gains. — [Alpha Algo](https://algotr.substack.com/p/stop-trading-in-chop-start-using)
- [B] Quanterlab notes it kept no search record, so the number of alternatives behind any published filter result is usually unknown. — [Quanterlab](https://quanterlab.com/research/the-calm-before-more-calm-the-ttm-squeeze-the-bollinger-squeeze-and-volatility)

### Inferences

**Arithmetic for this EA** (W = win rate, avgWin/avgLoss = payoff, losses = 1 unit):
- From PF = 1.6 and W = 0.42, payoff = PF x (1 - W)/W ≈ 2.21.
- Expectancy per trade E = W x payoff - (1 - W) ≈ +0.35 units of average loss.
- Useful identity: **E = (PF - 1)(1 - W).**
- At a constant PF of 1.6:
  - raising W to 0.55 implies payoff 1.31 and E = 0.27, which is 22% **lower**;
  - holding E at 0.35 with W = 0.55 needs PF ≈ 1.77;
  - holding E at 0.35 with W = 0.60 needs PF ≈ 1.87.
- **What a pure-filter route to 55% would take.** Per 100 trades, the filter would have to remove about 24 of the 58 losers (41%) and no winners. PF would then be about 2.7. That requires a filter that strongly predicts losers. The evidence (Formiq's 52.4% random-like result, ML AUC 0.49-0.54, flat WR across Tradeify's ADX buckets) says such filters are rare.

**Acceptance criteria, judged on the trades a filter removes** (at roughly unchanged payoff):

| Metric that must not fall | Condition on the removed trades |
|---|---|
| PF | WR <= 42% |
| Expectancy per trade | Expectancy <= +0.35 units |
| Total net profit | Expectancy <= 0, i.e. WR <= about 31% at a 2.21 payoff |

Formiq's 2025 ADX example fails the second test: the removed trades averaged +7.18 pips, against +4.93 for the whole set.

**Realistic expectations:**
- One filter: about 0-5 pp of WR and 30-60% fewer trades, often indistinguishable from random removal.
- Stacking 3-4 filters to reach 55% would shrink an already small sample (the EA's 2026 OOS had 29 trades), so the result would be statistically meaningless.
- A 55-60% WR is more plausibly produced by **exit structure** (partial profit at +1R, breakeven plus a small offset) than by entry filters. That trades payoff for win rate and must be judged on E, PF and drawdown, not WR. Exits are outside this note's scope.

#### Validation protocol for any filter
1. Log feature values at entry for every baseline trade:
   - ADX on H1 and H4, ER, BB-width percentile, Donchian width/ATR;
   - volatility-regime Q, distance/ATR, RSI, CLV, TR/ATR;
   - relative tick volume, hour, H4/D1 alignment flags.

   Screen filters by partitioning this trade list first. Then confirm in the MT5 tester, because skipped trades change which later signals are taken (Tradeify's overlapping bucket counts show this).
2. Pre-register at most 2-3 values per filter. No grid search.
3. Random-removal control: remove the same number of trades at random 1,000 times. The filter must beat the 95th percentile on both E and PF (Formiq-style).
4. Report separately for 2022-2023 (before the bull market) and 2024-2026, for longs and shorts, and for each year.
5. Report ΔWR, ΔE, ΔPF, Δmax drawdown, Δtrades, and the percentage of baseline top-decile winners removed.
6. Use real ticks with the broker's spreads, commission and slippage.

#### Priority scorecard for XAUUSD H1 testing (inference from the evidence above)

| Rank | Filter (rule ID) | Evidence grade, market | Documented WR effect | Expected trade cut |
|---|---|---|---|---|
| 1 | High-volatility attenuation or veto (V1) | A-/B, pooled futures D1, to 2021 | Not reported (Sharpe improves) | 0% (sizing) or about 10% (veto) |
| 2 | Conditional or split retest entry (P3/P2) | C, equities D1 | n/a; about 45% of breakouts never retest | Partial fills |
| 3 | Low-ADX origin (T1) | C, futures D1, bull | +2.1 pp (29.9% vs 27.8%) | About 45% |
| 4 | Turtle last-winner skip (C5) | D | None found | Unknown |
| 5 | Penetration buffer / close location (C1/C2) | D | None found | 10-30% |
| 6 | H4 or D1-swing alignment (M1/M2) | C, FX; negative on H1 | Mixed | 10-30% |
| 7 | Overextension veto (O1-O3) | C, equities; extended entries outperform at trend horizons | n/a | 10-20% |
| 8 | ADX >= 20/25 gate (T2) | B (FX) and C (futures): negative | -2.6 to +6.5 pp | 35-60% |
| 9 | Squeeze / NR7 requirement (V3) | B, equities: negative | n/a | 50-70% |
| 10 | Relative tick volume (TV1) | C/D, FX only | None found | Unknown |

### Gaps
- No peer-reviewed study was found that quantifies typical win-rate gains from entry filters on breakout systems.
- No gold H1 entry-filter study that passed an out-of-sample or random-control test was found.
- Book-level tests were not retrieved: Kaufman's *Trading Systems and Methods*, Faith's *Way of the Turtle*, Clenow, Carver's *Systematic Trading* filter chapters, Crabel, and Connors/Raschke.
- The SSRN overfitting papers (Bailey et al.; Harvey & Liu) are cited from their known abstracts and were not re-fetched this session.
