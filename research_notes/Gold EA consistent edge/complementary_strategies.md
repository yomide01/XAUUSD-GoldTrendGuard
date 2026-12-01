# Complementary Gold Strategies for Choppy and Range-Bound Years (2015-2018, 2019-2021), to run beside an H1 Donchian Trend-Follower

Research date: 2026-12-01.

**Method note.** WebFetch was blocked for quantifiedstrategies.substack.com, trademachine.substack.com and quantpedia.com, so figures from those sites come from search-result summaries, not full-page reads. Treat them as lower confidence. backtrader.readthedocs.io was fetched in full. The workspace has no gold price CSVs, only GoldTrendGuard trade logs, so I could not run an independent test. This file also overlaps with the earlier notes in `research_notes/Gold EA strategy research/gold_strategies_evidence.md` (overnight drift and the lack of RSI(2) evidence) and `research_notes/Gold EA win rate improvement/gold_intraday_sessions.md`.

**Evidence grades used below:**
- **A**: peer-reviewed, or independent and multi-decade, gold-specific
- **B**: reputable practitioner backtest, gold-specific, with stated rules and statistics
- **C**: vendor or single-author backtest, partial statistics, costs unclear
- **D**: anecdote, marketing, or a script with no statistics

None of the candidates below reaches grade A for the specific question "profitable in 2015-2021 after XAUUSD CFD costs."

---

## Q1. Mean reversion within a trend (Connors RSI(2)/RSI(3), cumulative RSI, %b, IBS, "buy the dip in an uptrend") on gold/GLD: what holds up out of sample and after costs, and how did it behave in 2015-2021 versus 2022-2026?

### Takeaway
The only gold-specific evidence with full statistics is one open-source framework run on daily XAUUSD (backtrader docs, grade C). In that run, RSI(2)<5 above the 100-SMA won about 68% of trades and Double 7s won about 67%, with 17-30% max drawdown and modest Sharpe (~0.57 for Double 7s). Its ConnorsRSI composite reported PF 3.38, but on only 38 trades. No source reports separate 2015-2021 results, out-of-sample status, or XAUUSD CFD costs. The trend filter that these systems rely on is also expected to block most long signals in gold's 2013-2018 sideways-to-down market.

### Cited Findings
- **Backtrader docs, XAUUSD daily, ~17 years (4,538 bars).** Fetched in full.
  - **Connors RSI2:** buy when RSI(2) < 5 and price > 100-SMA; exit when RSI(2) > 30. Result: 311 trades, 67.85% win rate, +70.34% total, max DD 17.37%, SQN 2.06. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
  - **ConnorsRSI composite:** RSI(3) + streak RSI(2) + percent rank, with limit buys 0.3% below the prior close. Result: 38 fills (14 limits expired), 78.95% win rate, PF 3.38, max DD 6.42%. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
  - **Double 7s, 2008-2025, 0.02% commission:** buy a 7-day low above the 200-SMA, sell a 7-day high, no price stop. Result: 148 trades, 66.89% win rate, Sharpe 0.566, max DD 30.35%. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
  - **Efficiency-ratio mean reversion:** buy when RSI(2) < 10 only if Kaufman ER < 0.50 (a choppiness filter). Result: 548 trades, final value 2.70M from a 1.0M start. Win rate and drawdown not stated. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
  - **Consecutive down days:** buy after 3-5 down days, hold one day. Result: 203 trades, 56.65% win rate, +16.7% total (weak). — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
  - **Trend-filter behaviour:** the page says the trend filter blocks signals in sell-offs such as 2008, 2013 and 2021. It gives no per-period results. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
  - **Conflicting summary:** a search-engine summary attributed the Double 7s figures (148 trades, Sharpe 0.566, DD 30.35%) to RSI2. The fetched page separates them as shown above. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
- **QuantifiedStrategies "Gold Weekly Mean Reversion (GLD) #34"** (paid product, rules not public): 151 trades, 0.56% average gain per trade, 68% win rate. Grade C. — [QuantifiedStrategies product page](https://www.quantifiedstrategies.com/product/strategy34/)
- **QuantifiedStrategies reversal-day rule on GLD:** a lower low plus a higher close with an RSI filter (below 35, per a secondhand summary), exit after 20 days. About 1.5% average gain per trade on only about 70 signals. Only the bullish version works. Grade C, small sample. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/reversal-day-strategy-for-the-markets); [secondhand summary](https://www.pulse.bot/stock-trading/news/reversal-day-strategy-for-the-markets-1fbb2118-59a3-415b-8f16-28b75dbc8c47/)
- **"Midweek Mean Reversion Trade in Gold"** (long-only GLD daily, day-of-week based): net profit 354.8%, max DD 12.5%, 657 trades, 57.38% profitable. No costs stated. Grade C. — [Trade Machine Substack](https://trademachine.substack.com/p/strategy-midweek-mean-reversion-trade)
- **IBS:** no IBS backtest on GLD or XAUUSD with statistics was found. One review says IBS works "remarkably well" on stocks and indices and less well on other asset classes. A ProRealCode XAUUSD H2 IBS system exists but publishes no performance figures. — [QuantifiedStrategies IBS](https://quantifiedstrategies.substack.com/p/ibs-internal-bar-strength-trading); [ProRealCode](https://www.prorealcode.com/prorealtime-trading-strategies/internal-bar-strength-gold-xauusd-2-hours-timeframe/)
- **Cautions from equities (not gold):**
  - A 2015-2026 rebuild of RSI(2) on 1,500 US stocks, net of 10 bp per side, won 63.1% of trades but still lost money.
  - A 10-year S&P test found PF 1.43 with an average win of 1.22% against an average loss of 2.10%.
  - Both show that a high win rate does not mean a positive edge. — [Quant for Free](https://quant4free.com/analysis/rsi2-mean-reversion/); [Backtrex](https://backtrex.com/en/backtests/connors-rsi-2-sp-500)
- **Short-horizon gold behaviour, academic evidence (grade A/B):**
  - Caporale and Plastun (2009-2020 daily) found momentum, not reversal, on days with abnormal gold returns. — [CESifo WP 8445](https://cesifo.org/DocDL/cesifo1_wp8445.pdf)
  - An older study links gold and silver futures reversals to information flow and intraday volatility. — [GBFR paper](https://scholar.kyobobook.co.kr/article/detail/4010023856344)

### Inferences
- **The trend filter limits the 2015-2018 payoff.** Gold traded mostly below its 200-day SMA from 2013 to early 2016 and again in 2018, and sat in a choppy band near it in 2016-2018 (from general market knowledge; verify on your data). A "buy the dip above the 200-SMA" system would have been mostly flat or sparse in exactly the years the Donchian EA is flat. It would trade heavily in 2019-2020 and 2023-2026, years when the trend EA is already making money. This directly reduces its value as a complement.
- **Choppy years need a different filter.** The variant most likely to earn in choppy years filters on choppiness rather than trend: the ER<0.5 version, or a low-ADX version. It also needs to trade both directions. That untested variant is the one to build.
- **Costs and swap.** On a XAUUSD CFD, each daily-bar mean-reversion trade holds 1-5 nights. Long swap on gold CFDs is usually negative, so swap plus spread can eat a large share of a ~0.5% average gain per trade. The figures above are mostly GLD or no-cost runs (inference; check Headway's swap table).
- **Win rate versus risk.** Expect 60-70% win rates, PF 1.3-2 before costs, and fat left tails when no stop is used. None of the systems found has a published out-of-sample split.

### Gaps
- No source gives RSI(2), Double 7s or IBS results on gold split into 2015-2021 and 2022-2026.
- No source gives full rules plus statistics for the QuantifiedStrategies GLD #34 or the Trade Machine midweek system; both are paywalled or the fetch was blocked.
- No Connors and Alvarez or Alvarez Quant Trading gold-specific test was found.
- No cumulative RSI or Bollinger %b test on gold was found.

---

## Q2. Range mean reversion when ADX is low (fading Bollinger or Keltner extremes) on gold intraday

### Takeaway
No public, statistics-backed test of low-ADX Bollinger or Keltner fading on XAUUSD H1/H4 was found. The evidence consists of TradingView scripts and EA listings (grade D). The best available academic or preprint signal on gold futures for 2015-2025 favours trend and momentum, and its performance collapses when the signal is flipped to reversion.

### Cited Findings
- **TradingView ATR-band mean reversion script:** long when price < EMA − k·ATR, RSI is oversold and ADX is below a threshold. The author tested it on XAUUSD 4H and recommends 1H-4H. No statistics. Grade D. — [TradingView script](https://cn.tradingview.com/script/z1xM8YnZ/)
- **Vendor page:** suggests a "no entry if the bands are widening" rule for XAUUSD Bollinger reversion on 15m-4H. Marketing only. — [PineForge](https://getpineforge.com/strategies/xauusd-bollinger-bands)
- **Backtrader BB-squeeze test on XAUUSD M15:** 309 trades, 40.78% win rate, PF 1.27. This is a breakout, not a fade, so it is not a range strategy. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
- **Backtrader KDJ oscillator test on XAUUSD H1 (about 3 months only):** 1,149 trades, PF 1.16, 50.22% win rate. Far too short a sample. — [Backtrader docs](https://backtrader.readthedocs.io/en/latest/strategies-series/en/02-mean-reversion.html)
- **"Forecast-to-Fill" preprint on gold futures, 2015-2025:**
  - The trend signal is reported to reach Sharpe 2.88 out of sample, net of 0.7 bp round-trip cost.
  - The paper says performance collapses when the signal is flipped or the trend and momentum parts are removed.
  - Not peer reviewed; the headline Sharpe is extraordinary and should be treated with scepticism. — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)
- **Anecdotal 1-minute gold futures z-score reversion bot:** backtest PF 2.15, no live record. Grade D. — [FalsifyLab Substack](https://falsifylab.substack.com/p/strategy-deep-dive-lyra-gold)
- **Earlier project notes:** no credible public statistics exist for squeeze, RSI(2) or Bollinger reversion on XAUUSD intraday. — `research_notes/Gold EA strategy research/gold_strategies_evidence.md` (earlier session)

### Inferences
- **The concept rests on general principles, not gold evidence.** Price Action Lab's equity and futures work supports low correlation between trend and reversion strategies, but no gold-specific evidence exists.
- **Costs dominate on H1.** With XAUUSD spread plus commission of about $0.20-0.40 and H1 ATR of about $3-15 (the 2015-2019 levels were much lower than in 2025-26), a fade targeting the middle band (about 1-1.5 ATR) gives up roughly 3-10% of the target to costs. That is survivable, unlike M5 scalps.
- **The main risk is breakouts.** A fade gets run over when the range breaks, which is exactly when the Donchian EA enters. Some negative correlation on those days is natural, so the two strategies partly hedge each other.

### Gaps
- No statistics exist for any low-ADX fade on XAUUSD H1/H4 over 2015-2021. It must be tested in-house: build in MT5, use 2015-2019 for design and 2020-2026 for out-of-sample.

---

## Q3. Other effects (overnight drift, turn of month, day of week, Larry Williams volatility breakout) with recent evidence

### Takeaway
- **Overnight drift (grade A, decades of data):** robust for gold up to 2012, but weakened; on GLD it is about 0.04% per night. It is probably not tradable on a CFD once swap and spread are paid.
- **Turn of month (grade B/C):** consistently positive at month end in three independent studies from 2004 to 2023. Small, and has existed only since about 2006.
- **Day of week (grade B, older):** Friday tends to be strong and Monday weak. Thin evidence after 2020.
- **Larry Williams breakout on gold (grade C/D):** one blog finds it long-only profitable over 2014-2024. It is a breakout system, so it is likely correlated with the Donchian EA rather than complementary.

### Cited Findings
- **Overnight drift:**
  - Blose and Gondhalekar: COMEX gold front month 1985-2012 had significantly positive overnight and negative daytime returns. GLD showed the same pattern, and the effect "weakened substantially" but persisted. — [EconPapers](https://econpapers.repec.org/RePEc:taf:apeclt:v:21:y:2014:i:18:p:1269-1272)
  - The effect extends to London Fix spot, gold miners and gold closed-end funds. — [J. Econ & Finance 2018, IDEAS](https://ideas.repec.org/a/spr/jecfin/v42y2018i3d10.1007_s12197-017-9403-0.html)
  - QuantifiedStrategies on GLD: buying at the close and selling at the next open earns roughly buy-and-hold returns, while open-to-close is flat. The earlier notes record about 11.4% a year against 11.8% buy-and-hold, at about 0.04% per night. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/a-quantitative-look-at-the-gold-overnight)
  - Quantpedia warns that OHLC open prices can inflate measured overnight drift. In its GDX case the effect shrank when execution was modelled at 9:31 with 1-minute data. — [Quantpedia](https://quantpedia.com/dangers-of-relying-on-ohlc-prices-the-case-of-overnight-drift-in-gdx-etf/)
  - Quantpedia's study of holidays and gold drift on GLD notes negligible GLD intraday performance over 20 years. Content seen via search summary only. — [Quantpedia](https://quantpedia.com/cultural-calendars-and-the-gold-drift-are-holidays-moving-gld-etf/)
- **Turn of month:**
  - QuantifiedStrategies (GLD from 2006): the first ~7 trading days of the month are weak and the last days strong. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/what-is-the-best-trading-day-of-the)
  - In Gold We Trust (GLD and GDX, 11/2004-12/2023): returns are positive on turn-of-month trading days, including a high average on day 1. This conflicts with QuantifiedStrategies on the first days of the month. — [In Gold We Trust](https://ingoldwetrust.report/nuggets/calendar-anomalies-and-the-gold-market/?lang=en)
  - Seasonax (1998-2023): the effect exists only since about 2006 and is "not strong". — [IBKR Campus](https://www.interactivebrokers.com/campus/traders-insight/securities/commodities/how-does-gold-perform-around-the-turn-of-the-month/)
- **Day of week:**
  - Tokyo, London and New York gold markets: Friday returns are significantly higher and Tuesday's lower; the Monday effect has disappeared. — [Banks & Bank Systems 2016](https://doi.org/10.21511/bbs.11(2).2016.04)
  - Weekend (Friday close to Monday close) gold returns are significantly lower than the rest of the week. — [Blose, GVSU](https://scholarworks.gvsu.edu/fsdg/200); [Weekend gold returns, Acct & Fin 2013](https://ideas.repec.org/a/bla/acctfi/v53y2013i3p609-622.html)
  - In Gold We Trust: GLD's average return is positive on every weekday except Monday; skipping Mondays raised the total return to 412.1%. — [In Gold We Trust](https://ingoldwetrust.report/nuggets/calendar-anomalies-and-the-gold-market/?lang=en)
  - A practitioner post finds the Friday gold effect is conditional on the VIX term structure, with t = 3.22 for the "Monday down" condition. Unverified. — [Beyond Passive](https://beyondpassive.substack.com/p/the-friday-gold-trade-a-conditional)
- **Larry Williams volatility breakout:**
  - A 15-market blog test (2014-2024) found gold "profitable only in long positions, better with longer lookbacks"; shorts unprofitable. — [RogueQuant](https://roguequant.substack.com/p/i-backtested-larry-williams-trading)
  - Standard rule: entry = previous close ± K·(previous range), K ≈ 0.6. The method suffers in sideways or low-volatility markets. — [TradingView explainer](https://www.tradingview.com/chart/TSLA/vlvAMwqN-Volatility-Breakout-Trading-Explained/?amp); [WH SelfInvest](https://www.whselfinvest.de/en-de/trading-platform/free-trading-strategies/tradingsystem/56-volatility-break-out-larry-williams-free)

### Inferences
- **Overnight drift on a CFD.** A long held from the NY close (22:00-23:00 server time) through the Asia session to the London open pays one night's swap for an edge of about 0.04% per night (GLD estimate), so it is likely net negative. Earlier notes suggest the effect re-emerged in 2020-2026 with a larger Asian share of volume. Test it only as a filter, for example "prefer long entries in the Asia session", not as a standalone system.
- **Turn of month and day of week.** These are long-biased calendar tilts tied to gold's drift. In flat years (2015-2018) a long-biased calendar tilt also earns roughly zero. They do not solve the choppy-year problem; at best they act as a small, uncorrelated overlay.
- **Larry Williams breakout.** It is a momentum and breakout system and, by its own description, loses in sideways markets. Expect a positive correlation with the Donchian EA. Not a complement.

### Gaps
- No post-2020 XAUUSD evidence for day-of-week effects.
- No turn-of-month results split into 2015-2021 and 2022-2026.
- No costed CFD test of overnight drift.

---

## Q4. Correlation of each candidate with trend following: does it make money when trend following loses?

### Takeaway
General cross-market evidence (grade B/C, not gold-specific) shows trend and mean-reversion equity curves are roughly uncorrelated, with an average 252-day rolling correlation of about −0.05 over 2000-2022. No gold-specific correlation study exists. By construction, "buy the dip above the 200-SMA" systems do not deliver in gold's flat years, while low-ADX two-sided fades and the gold/silver ratio spread are the structurally plausible complements.

### Cited Findings
- **Price Action Lab 2023:** over 2000-2022, combined trend-following and mean-reversion equity curves had an average 252-day rolling correlation of −0.05, and combining them raised Sharpe. The trend strategies used futures and the mean-reversion strategy used SPY, not gold. — [Price Action Lab 2023](https://www.priceactionlab.com/Blog/2023/02/combining-trend-following-mean-reversion/)
- **Price Action Lab 2024:** a trend strategy was flat from mid-2015 to mid-2019, and adding mean reversion improved returns after slippage. — [Price Action Lab 2024](https://www.priceactionlab.com/Blog/2024/05/trend-following-mean-reversion/)
- **Gold/silver spread:** a 2015-2025 preprint reports the gold/silver pair stayed cointegrated and mean-reverting, with an ML-gated backtest. Unverified methodology. — [ResearchGate](https://www.researchgate.net/publication/397316399_Gold_Silver_Pair_Trading_-_Mean_Reversion_Strategy_Using_Machine_Learning)
- **GLD-GDX cointegration is unstable:** poor in 2007-2014, good again from 2014. A reader's out-of-sample Sharpe was 0.79 against 2.3 in-sample. — [Ernie Chan blog](https://epchan.blogspot.com/2006/11/gold-vs-gold-miners-another-arbitrage.html)
- **Cost of daily trend following on spot gold CFDs:** a test found Sharpe of about 0.00 after swap costs, which shows how much carry matters on CFDs. — [MQL5 blog, 400+ variants](https://www.mql5.com/en/blogs/post/777404)

### Inferences: expected correlation with the H1 Donchian EA (to be measured on your trade logs)

| Candidate | Expected correlation with Donchian | Pays in 2015-18 chop? | Why |
|---|---|---|---|
| RSI(2)/Double 7s, long only, above 200-SMA | Low daily correlation, but positive regime correlation | Weakly or rarely | Trades mostly in bull years, so the regime overlaps with the trend EA |
| RSI(2)/IBS, two-sided, gated by ER<0.5 or ADX<20 | Negative to low | Plausibly yes | Trades only when the trend EA is filtered out (the EA already uses daily ADX) |
| H1/H4 Bollinger/Keltner fade with low ADX | Negative on breakout days | Plausibly yes | Loses exactly when the Donchian EA wins |
| Turn of month, day of week, overnight overlays | Near zero | About zero (long drift only) | Calendar effect, small |
| Larry Williams breakout | Positive | No | Same family as Donchian |
| Gold/silver ratio reversion | Low | Possibly | Relative-value strategy, independent of gold's direction; needs an XAGUSD leg |

A useful design trick is to reuse the EA's own daily ADX gate. Make the mean-reversion module active only when the trend module's daily ADX filter blocks trading. The two then become mutually exclusive by construction, so their correlation is negative or zero and margin is never double-used.

### Gaps
- No gold-specific measured correlation exists. Compute it in-house:
  - Use daily P&L from `GoldTrendGuard/lab/runs/GTG_trades_*.csv` against the new module.
  - Report it per year, especially 2015-2018 and 2019-2021.

### Concrete MT5 test parameters (UNTESTED starting points, not evidence)

Design window 2015-01 to 2019-12; out-of-sample 2020-01 to 2026-11. Use Headway real spread plus commission and swap, in "every tick based on real ticks" mode.

1. **MR-D1-Chop (two-sided, daily).** Main candidate.
   - Regime: daily ADX(14) < 20, or Kaufman ER(10) < 0.30. Use the same ADX as the Donchian filter, inverted.
   - Long: RSI(2) < 10, or IBS < 0.2 together with close < lower Bollinger(20, 2).
   - Short: the mirror image (RSI(2) > 90, or IBS > 0.8 with close > upper band).
   - Exit: close crosses SMA(5), RSI(2) crosses 50-70, or 5 bars, whichever comes first.
   - Catastrophe stop: 2.5×ATR(14,D1).
   - Risk: 0.5% per trade.
   - Expected: about 15-30 trades a year (inference).
2. **MR-H4-Band.** Bollinger(20, 2.0) on H4.
   - Regime: H4 ADX(14) < 20 and D1 ADX < 20.
   - Entry: fade a close outside the band, on the first bar back inside.
   - Target: middle band.
   - Stop: 1.5×ATR(14,H4) beyond the extreme.
   - Time stop: 12 bars.
   - Skip if band width is in the top 20% of the last 100 bars (expanding bands).
3. **MR-H1-Keltner.** Keltner(EMA 20, 2.0×ATR 20) on H1 with ADX(14,H1) < 18.
   - Trade only from London open to NY close.
   - Skip ±30 minutes around high-impact news.
   - Target: EMA.
   - Stop: 1.2×ATR.
   - Time stop: 8 bars.
4. **Calendar overlay (optional).** Long from the last trading day of the month to the 3rd day of the next month, only when D1 close > SMA(200). This tests the turn-of-month effect net of swap.

**Acceptance gates (suggested):**
- PF ≥ 1.3 net in both 2015-2019 and 2020-2026.
- At least 100 trades in total.
- Daily P&L correlation with Donchian ≤ 0.1.
- Positive in at least 3 of the 4 years 2015-2018.
- The combined portfolio's MAR and Ulcer index improve versus Donchian alone.
