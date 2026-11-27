# Systematic Gold (XAUUSD / GC) Strategies: How Strong Is the Evidence? (as of Nov 2026)

Notes on evidence quality:
- **Peer-reviewed academic** = strongest. **Preprint** = not peer reviewed. **Practitioner blog / EA vendor** = weakest, often commercially motivated.
- Many public gold backtests end in or depend on the 2024-2026 bull market. One EA author reports gold rose 27.4% in 2024 and 62.6% in 2025 ([MQL5 blog, Polikarpov](https://www.mql5.com/en/blogs/post/781354)). Another researcher reports roughly $1,060 to $4,260 over the 2016-2026 data ([MQL5 blog, Nambala](https://www.mql5.com/en/blogs/post/777404)). Both say this drift inflates long-biased backtests.
- Several key sources were partly paywalled or image-only (QuantifiedStrategies, Quantpedia tables). Where figures could not be read, they are listed as gaps, not estimated.

## Q1: Which strategies have out-of-sample or multi-decade evidence, and which survive transaction costs?

### Takeaway
Only **daily/monthly trend-following / time-series momentum** has multi-decade, data-snooping-corrected academic support on gold. The main edge is avoiding long bear-market drawdowns, not raising returns. The **overnight-vs-day return asymmetry** and **calendar seasonality** are documented academically but are weak, decaying, or fail data-snooping corrections. **Intraday breakout (London/Asian range, ORB), squeeze, and RSI(2) mean reversion** on XAUUSD have no peer-reviewed support. The most careful practitioner tests find their edges near zero after costs, or dependent on the post-2022 bull market.

### Cited Findings

**Trend following / time-series momentum**
- Hurst, Ooi & Pedersen: since 1985, time-series momentum was profitable on average for nearly all equity index, fixed-income, commodity and currency futures in a 67-market sample (29 commodities). This is portfolio-level evidence, not gold-only. — [Hurst/Ooi/Pedersen (Yale-hosted PDF)](https://fairmodel.econ.yale.edu/ec439/hurst.pdf); [AQR "Which Trend Is Your Friend" (CBS PDF)](https://research-api.cbs.dk/ws/files/60084063/lasse_heje_pedersen_et_al_which_trend_is_your_friend_publishersversion.pdf)
- TSMOM has had significant drawdowns, losing up to roughly 25% over extended periods. — [Alpha Architect summary](https://alphaarchitect.com/time-series-momentum-aka-trend-following-the-historical-evidence/)
- NBIM finds that single-asset TSMOM return profiles generally deteriorate when the underlying asset's volatility is high. — [NBIM discussion note 2014](https://www.nbim.no/en/news-and-insights/publications/discussion-notes/2014/momentum-in-futures-market/)
- **Bartsch, Baur, Dichtl & Drobetz** tested more than 4,000 gold timing rules on monthly data from 1990 to 2015: 4,096 seasonal, 18 technical, 15 fundamental. After Hansen's SPA data-snooping test, **only technical MA/momentum rules** still showed significant outperformance over buy-and-hold. They work by leaving gold after prolonged negative-return trends. Seasonal and fundamental rules did not survive the correction. Transaction costs are not discussed in the summary. — [Quantpedia summary](https://quantpedia.com/an-extensive-test-of-market-timing-strategies-in-the-gold-market/)
- In a gold timing summary, a 24-month momentum rule beat buy-and-hold from 1990 to 2015 (about 0.53-0.61% vs 0.31% per month), mainly by avoiding a few extended drawdowns. The result is sensitive to trading frictions. — [CXO Advisory](https://www.cxoadvisory.com/?p=31400)
- Quantpedia's cross-asset regime study (monthly, 1969 to Sep 2025) reports positive Sharpe and Calmar ratios for hold-GLD-when-trailing-return-is-positive rules at 1, 3, 6 and 12-month horizons. It also reports a joint gold+IEF 12-month momentum rule as best, and contrarian versions as substantially worse. The numbers are in images I could not read. — [Quantpedia, Cross-Asset Price-Based Regimes for Gold](https://quantpedia.com/cross-asset-price-based-regimes-for-gold/)
- **arXiv preprint "Forecast-to-Fill" (2015-2025, not peer reviewed)** tested a long-only system: log-price slope plus a 50-day momentum flag, 15% volatility target, fractional Kelly sizing, ATR stops and a 30-day timeout. It used a walk-forward with a 10-year train window and 6-month test windows (2,793 OOS days) and 0.7 bp round-trip cost plus square-root impact.
  - Reported results: net Sharpe 2.88 at only about 0.91% realized volatility, max drawdown 0.52%, realized CAGR 2.65%, beta about 0.03.
  - Robustness: Sharpe was about 2.2-2.3 with 1-2 day delays, and about 0.94 or near zero under 2x cost stress.
  - The headline 43% figure is a hypothetical leverage-scaled number. The paper is internally inconsistent on T+0 vs T+1 execution. — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)
- Practitioner counterpoint: a test of daily trend following on spot gold CFD found Sharpe of 0.00 after overnight swap costs. — [MQL5 blog, Nambala, "400+ variants"](https://www.mql5.com/en/blogs/post/777404)
- QuantifiedStrategies has a 12-month (about 250-day) SMA gold trend strategy, described as "pretty good". The rules and figures are paywalled. — [QuantifiedStrategies Substack](https://quantifiedstrategies.substack.com/p/gold-moving-average-strategy-best)
- QuantifiedStrategies' "buy gold at new all-time high" monthly strategy returned 4.3% CAGR vs 6.57% for buy-and-hold. — [QuantifiedStrategies](https://www.quantifiedstrategies.com/?p=144089)

**Intraday session effects**
- Blose & Gondhalekar (Applied Economics Letters 2014; COMEX front month 1985-2012): overnight returns were significantly positive and day returns significantly negative. — [RePEc](https://econpapers.repec.org/RePEc:taf:apeclt:v:21:y:2014:i:18:p:1269-1272)
- Blose, Gondhalekar & Kort (J. Economics & Finance 2018) found the same pattern in COMEX futures, London Fix spot, miners, and gold CEFs/ETFs. — [Springer](https://link.springer.com/10.1007/s12197-017-9403-0); [IDEAS](https://ideas.repec.org/a/spr/jecfin/v42y2018i3d10.1007_s12197-017-9403-0.html)
- A summary of the 2014 paper says the asymmetry has weakened substantially over the years but is still present (secondary, from search). — [Scinapse](https://scinapse.io/papers/2735606157)
- QuantifiedStrategies GLD test (dates not stated), buying at the close and selling at the next open:
  - Overnight: about 11.4% per year vs about 11.8% buy-and-hold, with an average overnight gain of about 0.04% per trade. Intraday was essentially flat.
  - The authors judge the raw edge probably untradable after costs.
  - A filtered version (836 trades, about 0.15% average per trade) has paywalled rules. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/a-quantitative-look-at-the-gold-overnight)
- Quantpedia warns that OHLC open/close prices can create spurious overnight drift (GDX case). — [Quantpedia](https://quantpedia.com/?p=38266)
- Caminschi & Heaney (J. Futures Markets 2014) found elevated GC/GLD volume and volatility right after the London PM fix started, consistent with information leakage. — [IDEAS](https://ideas.repec.org/a/wly/jfutmk/v34y2014i11p1003-1039.html); [UWA](https://www.news.uwa.edu.au/201410067021/research/uwa-research-finds-gold-and-silver-price-setting-open-exploitation)
- An LBMA summary reports large PM-fix price moves were downward at least two-thirds of the time in six years between 2004 and 2013. The fix was replaced by the ICE-administered LBMA Gold Price in March 2015, so this regime is likely gone. — [LBMA Alchemist](https://www.lbma.org.uk/alchemist/issue-73/has-there-been-a-decade-of-london-pm-gold-fixing-manipulation)
- A CBS master's thesis (student work, weak evidence) found gold dropped around fix times during the years of alleged manipulation. — [CBS](https://research.cbs.dk/en/studentProjects/gold-price-dynamics-around-the-clock/)
- Hauptfleisch, Putniņš & Lucey (JFM 2016): New York futures contribute more to price discovery than London on average. — [UTS PDF](https://opus.lib.uts.edu.au/bitstream/10453/41414/4/GoldILS%20JFutMkt%20Forthcoming.pdf)

**Opening-range / Asian-range / London breakout (practitioner only)**
- Nambala (M5 real bid/ask 2016-2026, $0.07/oz commission plus slippage) pre-registered variants, split 2016-2021 vs 2022-2026, compared against random entries, and required t ≥ 3.3.
  - The Asian box made +0.035R per trade, "real but too small to trade". An open-source gold ORB EA failed.
  - Breakouts: Unger hourly 0.000R, Larry Williams volatility breakout 0 to -0.03R. A free gold breakout EA made +0.21R, but random entries with the same exits made +0.14R.
  - Many gold breakouts lost in 2016-2021 and worked only in 2022-2026. No strategy clearly passed. — [MQL5 blog](https://www.mql5.com/en/blogs/post/777404)
- Another tester (288 variants, 18 years) concluded the popular gold breakout strategy had no real edge. Variants that looked good in-sample lost later, and good gold backtests mostly reflect gold's rally since 2017. — [MQL5 blog 777728](https://www.mql5.com/en/blogs/post/777728) (seen via search snippet; the direct fetch returned an index page, so methodology is unverified)
- **Vendor London-range breakout (author sells the EA):**
  - Rules: Asian range 03:00-08:00 server time; OCO stop orders at 08:00 with a buffer; stop loss at the opposite side of the range, capped at 0.6% of price; take profit 2.5R; break-even at 1.5R; close at 21:00; one trade per day; skip if the range is below 0.30% or above 1.60%.
  - Results, Jan 2023-Sep 2026, real ticks, 1% risk: PF 1.37-1.38, about 49% winners, 715 trades, max equity drawdown 17-19%. At 0.5% risk: PF 1.32, drawdown 11.2%.
  - "OOS" 2026 only: PF 1.61 on 157 trades. A 5R target lowered PF to 1.30.
  - Costs are not explicit, and the whole sample is inside the bull market. — [MQL5 blog 777540](https://www.mql5.com/en/blogs/post/777540)
- A vendor trend EA reported PF 1.29 with 30.4% relative drawdown on its "OOS" 2020-2023, vs PF 3.14 in 2024-2025 and 5.95 in 2026. The author says a trend system profiting in 2025 "proves very little". The same author reports ICT/SMC and ORB entries tested at about -0.10R to -0.22R on gold. — [MQL5 blog 781354](https://www.mql5.com/en/blogs/post/781354)

**Mean reversion (RSI(2), Bollinger)**
- I found no published RSI(2)/Connors backtest on gold/GLD/XAUUSD with full statistics.
- QuantifiedStrategies' gold strategy using the True Strength Index reported about 40% win rate and PF 1.7 (details limited). — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/3-technical-indicator-strategies)
- A gold-futures mean-reversion bot with an in-sample PF above 2 broke down in walk-forward. — [FalsifyLab](https://falsifylab.substack.com/p/strategy-deep-dive-lyra-gold)
- For context only (not gold): an RSI(2)-on-ES variant with a VIX filter raised PF from 2.15 to 2.99. — [Alpha Algo](https://algotr.substack.com/p/this-simple-mean-reversion-strategy)
- A Connors RSI(2) intraday implementation in MQL5 exists. — [MQL5 article 17636](https://www.mql5.com/en/articles/17636)

**Volatility squeeze**
- I found no published performance statistics for a BB/Keltner squeeze on gold. Available sources are TradingView scripts and sales pages, e.g. BB(20, 2.0) inside KC(20, 1.5) on XAUUSD. — [PineForge](https://getpineforge.com/strategies/xauusd-squeeze-breakout)
- Sentimentrader studied gold futures after the BB width fell below 2% and gold hit a one-month low. It is a conditional forward-return study with no rules or costs. — [Sentimentrader](https://sentimentrader.com/blog/gold-just-suffered-a-low-volatility-breakdown)
- Larry Williams-style volatility breakout on gold scored 0 to -0.03R per trade in Nambala's test. — [MQL5 blog](https://www.mql5.com/en/blogs/post/777404)

**Day-of-week / month seasonality**
- Baur (2013, monthly 1980-2010): September and November were the only months with significantly positive gold returns (the "autumn effect"). — [RePEc](https://econpapers.repec.org/RePEc:eee:riibaf:v:27:y:2013:i:1:p:1-11); [UTS](https://opus.lib.uts.edu.au/handle/10453/23416)
- A 2024 replication (IJME) found the autumn effect reversed and replaced by a "winter effect", consistent with the adaptive market hypothesis. — [IJME 2024](https://reference-global.com/article/10.2478/ijme-2024-0011?tab=article)
- Kohli (2012) found a day-of-week effect in gold and only a very weak January effect. — [Business Perspectives PDF](https://businessperspectives.org/images/pdf/applications/publishing/templates/article/assets/4996/IMC_2012_02_Kohli.pdf)
- Ball, Torous et al. (1982, London fixings) found little daily seasonality and no negative Monday, as cited in a later review. — [TCD PDF](https://www.tcd.ie/triss/assets/PDFs/iiis/iiisdp57.pdf)
- Seasonal gold timing rules did **not** survive the SPA data-snooping correction in Bartsch et al. (1990-2015). — [Quantpedia](https://quantpedia.com/an-extensive-test-of-market-timing-strategies-in-the-gold-market/)
- Perth Mint cautions there is no guarantee average monthly returns will repeat. — [Perth Mint](https://www.perthmint.com/news/investor/investor-knowledge/does-gold-perform-stronger-at-certain-times-of-the-year/)

### Inferences
- Evidence ranking, strongest first:
  1. Daily/monthly trend/TSMOM. It has multi-decade and SPA-corrected support, but its value is drawdown avoidance and diversification. Gold-only Sharpe is modest, and spot CFD swap costs can erase it.
  2. Overnight > day asymmetry. It is peer-reviewed but decaying, and the raw edge is too small after costs.
  3. Seasonality. It is unstable, reverses, and fails snooping tests. Use only as a filter, if at all.
  4. Asian/London range breakout. Its best independent estimate is about +0.035R per trade, which is not tradable.
  5. Squeeze, RSI(2) and Bollinger reversion on gold. There is no credible public evidence.
- Any XAUUSD intraday backtest covering only 2022/2023-2026 should be assumed contaminated by bull-market drift. Required checks: split-sample results (pre-2022 vs post-2022), short-side results separately, and a random-entry baseline with identical exits.
- Survival after costs: H1/M15 XAUUSD retail spread plus commission is often a meaningful fraction of a 1R stop. Edges of a few hundredths of R vanish. Trend systems with wide stops and few trades survive costs better than intraday scalps. Holding spot overnight adds swap cost, which futures avoid via roll (inference).

### Gaps
- Gold-only TSMOM statistics from Moskowitz/Ooi/Pedersen (2012) or AQR's century study: per-asset Sharpe, win rate, PF. I did not retrieve per-asset tables.
- Quantpedia/QuantifiedStrategies numeric tables were image-based or paywalled.
- No peer-reviewed study of London-open or NY-open ORB on gold was found.
- No study after 2015 tests London fix effects under the LBMA Gold Price auction.
- Whether the overnight-drift effect persisted through 2024-2026 is unknown.
- The full methodology of the 288-variant MQL5 study is unverified.

## Q2: Is "very high win rate + low drawdown + high profit factor" simultaneously achievable? (Expectancy math)

### Takeaway
Only rarely, and not persistently. Win rate and reward:risk trade off mechanically. High-win-rate gold systems usually have small targets and large stops, so a few losses wipe out many wins. Published honest gold results cluster around PF 1.3-1.6 with 45-50% wins and 10-20% drawdowns at 1% risk. Claims combining 80%+ wins, PF > 3 and single-digit drawdown are almost always in-sample bull-market artifacts, or grid/martingale systems with hidden tail risk.

### Cited Findings
- A gold EA won 76% of trades but lost money. Its stop-to-target ratio required a 77% win rate to break even. — [MQL5, Nambala](https://www.mql5.com/en/blogs/post/777404)
- The London-range EA (2.5R target) had about 49% winners and PF about 1.37, with 17-19% drawdown at 1% risk. The author calls 15-19% drawdowns normal and flags long flat periods. — [MQL5 777540](https://www.mql5.com/en/blogs/post/777540)
- A vendor trend EA's PF ranged from 1.29 (2020-2023) to 5.95 (2026 bull), showing PF is regime-dependent. — [MQL5 781354](https://www.mql5.com/en/blogs/post/781354)
- QuantifiedStrategies' S&P RSI-drop strategy reports an 81% win rate and PF 36. Values like this usually signal overfit or very few losers, not a robust edge. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/rsi-drop-trading-strategy)
- The preprint's near-zero drawdown (0.52%) came at only 0.91% realized volatility, so returns were also tiny (2.65% CAGR). Low drawdown in risk-percent terms reflects low exposure. — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)

### Inferences (mathematics, derived, not sourced)
- Expectancy per trade in R units: **E = W × R − (1 − W)**, where W is the win rate and R is average win ÷ average loss. Costs subtract roughly c/stop in R per trade.
- Break-even win rate: **W* = 1 / (1 + R)**.
  - R = 0.33 (target 1/3 of stop) gives W* = 75%.
  - R = 1 gives W* = 50%.
  - R = 2.5 gives W* = 28.6%.
- Profit factor: **PF = W × R / (1 − W)**.
  - Example A: W = 80%, R = 0.5 gives PF = 2.0, E = +0.20R.
  - Example B: W = 45%, R = 2.0 gives PF = 1.64, E = +0.35R.
  - Getting PF ≥ 3 with W = 80% needs R ≥ 0.75. That means hitting a target three-quarters of the stop distance 80% of the time, which is far beyond any edge documented above for gold.
- Drawdown depends on losing streaks. The chance of k consecutive losses is about (1 − W)^k, and over N trades the longest streak is roughly ln(N)/ln(1/(1 − W)).
  - At W = 45% and 700 trades, expect streaks of about 11 losses.
  - At W = 80%, about 4 losses, but each loss is 2-3x the size of a win, so drawdown in R terms is similar.
- High win rates are mostly manufactured by exit design: small targets, wide or no stops, averaging down. These raise W without raising E and fatten the left tail.
- A realistic target for a robust gold system is PF 1.3-1.8, W 35-55%, and max drawdown 10-25% at 0.5-1% risk per trade.

### Gaps
- No independent, live-audited (e.g., Myfxbook/broker-verified multi-year) XAUUSD system with high win rate, low drawdown and high PF was found to test the claim empirically.

## Q3: Concrete recommended parameters for an H1 or M15 XAUUSD implementation

### Takeaway
No published evidence validates specific H1/M15 parameters out-of-sample across pre- and post-2022 regimes. The best-supported design is therefore a **trend-following core** (daily trend filter, H1 execution, ATR stops, R ≥ 2) with an optional **Asian-range/London breakout** module that uses the vendor-documented filters. Validate both on pre-2022 data and against random-entry baselines before trusting them. The parameters below are starting points drawn from sources, not proven optima.

### Cited Findings
- Preprint trend design elements: 50-day momentum flag plus smoothed slope, 15% volatility target, ATR-based stops, 30-day time stop, fractional Kelly net of costs. — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)
- 12-month (about 250-day) SMA trend filter on gold. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/gold-moving-average-strategy-best)
- Trailing 1/3/6/12-month return > 0 as a long filter, all horizons significant (monthly). — [Quantpedia](https://quantpedia.com/cross-asset-price-based-regimes-for-gold/)
- Asian range breakout parameters: same as the vendor rules listed under Q1. The author recommends 0.3-0.4% risk for a 10% max-loss prop account and warns session times depend on broker server time.
  - What did not work: stops inside the range, no range filter, holding past New York, 5R targets.
  - Implementation bug to avoid: compute lot size with `OrderCalcProfit()`, not `SYMBOL_TRADE_TICK_VALUE`. The latter caused a 10x sizing error on one broker. — [MQL5 777540](https://www.mql5.com/en/blogs/post/777540)
- Squeeze template: BB(20, 2.0) inside KC(20, 1.5), with ADX/ATR filters on H1. No performance statistics exist. — [PineForge](https://getpineforge.com/strategies/xauusd-squeeze-breakout); [TradingView Gold H1 squeeze](https://th.tradingview.com/script/JvJc7Wh8-Gold-H1-squeeze/)
- Cost modeling used by a careful tester: real bid/ask spread, $0.07/oz commission, slippage on stop fills. — [MQL5, Nambala](https://www.mql5.com/en/blogs/post/777404)

### Inferences (suggested starting parameters, not validated)
- **Trend core (H1 execution):**
  - Regime filter: long only when the daily close is above the 200-day SMA AND the 50-day return is above 0. Short only when both are reversed, with the short side tested separately.
  - Entry: H1 Donchian 20-55 bar breakout in the regime direction, or a pullback to the H1 EMA(50).
  - Stop: 2-3 × ATR(14, H1), or 1.5-2 × daily ATR for swing holds. Trailing exit: Chandelier (3 × ATR(22)) or the opposite Donchian(20).
  - Time stop: about 20-30 trading days.
  - Risk: 0.5% per trade, with volatility-scaled sizing.
  - Expect a 35-45% win rate and PF 1.3-1.8 if an edge exists.
- **Session breakout module (M15):**
  - Asian range 00:00-07:00 UTC (convert to broker server time). OCO stops at the London open with a buffer of about 0.1 × ATR.
  - Stop at the opposite side, capped at about 0.6% of price. Take profit 2-2.5R, break-even at 1.5R, flat by the NY afternoon. Range filter 0.3-1.6% of price.
  - Risk 0.25-0.5%.
  - Treat it as experimental. The independent estimate is about +0.035R per trade.
- **Mean reversion:** do not deploy without your own pre-2022 OOS test. If tested, use the Connors template: RSI(2) < 10 with price above the 200-period MA, exit on RSI(2) > 70 or a close above the 5-period MA, with a wide catastrophe stop. The win rate will look high, so check the tail losses.
- **Seasonality:** use at most as a weak filter (e.g., avoid adding risk in historically weak months). Do not use it as a signal source.
- **Validation protocol:**
  - Tick data from 2010-2016 onward.
  - Split pre-2022 vs 2022-2026.
  - Random-entry baseline with identical exits.
  - Realistic spread, commission, swap and slippage.
  - Walk-forward with parameters frozen per window.
  - Few variants (≤ 24) and a t-stat hurdle of about 3.
  - Separate long and short results.
  - Then demo forward-test for at least 3 months.

### Gaps
- No source provides OOS-validated M15/H1 parameter sets for gold trend-following that span both pre-2022 and 2024-2026 data.
- No credible public statistics exist for squeeze or RSI(2) on XAUUSD intraday.
- Broker-specific spreads and swaps for XAUUSD in 2026 were not researched.
