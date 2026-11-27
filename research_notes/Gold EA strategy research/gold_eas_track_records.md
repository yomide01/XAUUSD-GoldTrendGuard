# Gold (XAUUSD) Expert Advisors: Advertised vs Verified Live Track Records (as of Nov 2026)

Source-quality warning that applies to everything below: almost all available material on gold EAs comes from parties with a commercial interest. That includes vendor sales pages, affiliate "review" sites, crack/resale sites, and MQL5 blog posts written by rival EA sellers. The most useful items were (a) raw MQL5 signal pages, which are broker-linked statistics, and (b) MQL5 blog stress-tests by competing developers who disclose their conflict. I found no independent academic study of gold EA live performance, and no neutral survival-rate dataset. ForexPeaceArmy and several other pages returned HTTP 403 or connection errors and could not be read directly.

## 1. Which well-known gold EAs exist and what strategy types do they use?

### Takeaway
The best-selling gold EAs on MQL5 in 2025-2026 fall into two camps. One is grid/averaging/recovery systems, most prominently the "Quantum" family (Quantum Queen, King, Valkyrie, Queen X). These often top the review rankings even though they have no stop losses. The other is fixed-stop breakout or momentum systems such as The Gold Reaper, Smart Gold Hunter and Gold House. "AI" branding is common but usually not substantiated.

### Cited Findings
- **Quantum Queen (MT5, developer Bogdan Ion Puscasu):** widely cited as the top-rated gold EA, at 4.97 stars from more than 400 ratings on the original listing. An independent test describes it as "a trend-following grid with twelve strategies". Losing positions are added to rather than closed, and the basket closes in profit when price recovers. None of the 2,767 test trades had a stop loss. The 15% "DD Control" is off by default, and the default preset is labelled "High Risk". The price was $1,199.99 on 21 Oct 2026; archived prices ranged from $599 to $1,999 between 2024 and 2025. — [MQL5 blog, D. Arribas Lopez, 2 Nov 2026](https://www.mql5.com/en/blogs/post/778256)
- The original Quantum Queen listing was retired around July 2026 and relisted as "Quantum Queen X" on a new page with zero reviews. Nine days after the October 2026 loss (Section 2), the developer announced another product, "Quantum Valhalla", on a separate new page. — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256); retirement and relisting also reported by [ForexCracked, a crack/resale site](https://www.forexcracked.com/forex-ea/gold-grid-strategy-ea-free-download/)
- A March 2026 "reality check" of top-selling MT5 EAs covers Quantum Queen, Quantum King, Gold Reaper V2.2, Gold House, TwisterPro Scalper, Quantum Valkyrie and Smart Gold Hunter. It says the Quantum series shows patterns "consistent with" grid, averaging or recovery logic. — [MQL5 blog, B. B. Kortarla, 10 Apr 2026](https://www.mql5.com/en/blogs/post/768836). The author sells Smart Gold Hunter.
- **The Gold Reaper (Profalgo Limited / Wim Schrynemakers):** a multi-strategy breakout EA. It waits for price to build a level, then places a pending order beyond it. The tester inferred that strategies 1-3 use daily levels, 4 uses four-hour levels and 5-8 use hourly levels. Its listing showed 4.45 stars from 115 reviews (28 Sep 2026) and a $600 minimum account. — [MQL5 blog, D. Arribas Lopez, 14 Oct 2026](https://www.mql5.com/en/blogs/post/776719)
- **Smart Gold Hunter:** marketed by its own author as a momentum breakout with "no grid, martingale, or averaging" and a fixed stop loss on every trade. The author claims it reached #8 best seller in MQL5 MT5 EAs and Global Rank #16 for its signal (July 2026). All of this is self-reported. — [MQL5 blog 773184](https://www.mql5.com/en/blogs/post/773184); [MQL5 blog 768836](https://www.mql5.com/en/blogs/post/768836)
- **GoldTrap X:** sold as an aggressive grid-based M1 XAUUSD EA with "martingale-style recovery and basket management". Its vendor page claims verified Myfxbook drawdown under 16%. — [simpleforextools vendor page](https://simpleforextools.com/product/goldtrap-x-mt5/)
- **Trend-following:** a vendor of a trend-following gold EA (TrendForge Gold) states that such systems have a low win rate of about 39%, based on a 2023-2026 backtest. — [MQL5 product 187331](https://www.mql5.com/en/market/product/187331), via search snippet
- A ForexFactory thread describes a "trend-following" XAUUSD EA that actually uses martingale recovery for money management. Hybrid labels like this hide the true risk engine. — [ForexFactory post](https://www.forexfactory.com/thread/post/15891760), via search snippet
- "AI" branding is common, for example "My AI Gold" ([MQL5 product 194000](https://www.mql5.com/en/market/product/194000)) and "MFXT GOLD AI X2" ([review/crack site](https://forexcrackedvip.com/mfxt-gold-ai-x2-mt5-ea-review/)). None of the sources I read documented a verifiable machine-learning component.

### Inferences
- Review stars and best-seller rank do not separate grid systems from stop-loss systems. The highest-rated gold EA of 2024-2026 (Quantum Queen) was a stop-loss-free grid.
- Breakout with a hard stop seems to be the dominant "non-grid" archetype. "AI" appears to be a marketing label rather than a strategy class.

### Gaps
- No authoritative, dated MQL5 best-seller list could be retrieved. The rankings above are self-reported or come from blog snapshots.
- I could not verify the strategy logic of most "AI" gold EAs, or whether any use real ML.

## 2. What do verified live results (myfxbook, MQL5 signals) show over 1-3+ years?

### Takeaway
Very few gold EAs have public live records longer than about two years. The best-documented survivor in this research is The Gold Reaper. Its MQL5 signal ran about 109 weeks from Oct 2024 with roughly 72% wins, a profit factor near 2, and a balance drawdown around 17%. That is respectable, but far below "thousands of percent" marketing. The most prominent grid EA (Quantum Queen) showed years of smooth growth and then lost a grid: buyers' accounts were wiped out in one night in October 2026.

### Cited Findings
- **Gold Reaper New V2 2, MQL5 signal 2265877 (start 22 Oct 2024, about 109 weeks):**
  - Growth 347.6% from a $1,602.85 deposit; 942 trades; 71.76% win rate; profit factor 2.05-2.06.
  - Maximum relative drawdown by balance 16.89%; by equity 7.18%; recovery factor 7.90; Sharpe 0.21; 99% algo trading; 54 subscribers.
  - The page flags that 80% of growth came within 31 days. Several subscribers report trades not being copied (symbol mapping, deposit size, slippage).
  - — [MQL5 signal 2265877](https://www.mql5.com/en/signals/2265877), fetched Nov 2026
- A separate "Gold Reaper Live default settings" signal shows 1,041 trades at a 71.66% win rate, with a platform warning that the share of days contributing to growth is too low. A "Gold Reaper 7" signal showed negative growth since 2025. — [MQL5 signal 2195619](https://www.mql5.com/en/signals/2195619); [MQL5 signal 2362519](https://www.mql5.com/en/signals/2362519) (both via search snippets)
- A November 2025 subscriber comment says Gold Reaper was the only one of six gold signals with several consecutive losing days, and calls the algorithm outdated. This is one user's opinion. — [MQL5 signal 2265877](https://www.mql5.com/en/signals/2265877), via search snippet
- **Gold Reaper independent stress test (rival developer, discloses conflict):**
  - Fixed 0.01-lot backtest, Feb 2020-Sep 2026: worst drawdown 8.46% on $4,000; 53 of 56 strategy-years positive.
  - Real-tick window Nov 2025-Apr 2026: win rate fell from 78.26% to 71.38%.
  - Monte Carlo: 664 of 1,000 scenarios went deeper than the historical drawdown; 95th percentile 14.34%, 99th percentile 17.89%, about 1.7 times the historical drawdown.
  - At the $600 minimum account, the same stress drawdown equals 95.6% of the account.
  - Score 8/10.
  - — [MQL5 blog 776719, 14 Oct 2026](https://www.mql5.com/en/blogs/post/776719)
- **Quantum Queen / Queen X live failure, 6 Oct 2026:**
  - With default settings, a new $1,000 test account built 19 buys averaging about 4,160 while gold traded at 4,136, roughly a 1% move. The broker stopped out the account, leaving $57.
  - All five presets lost 94-96%. With the 15% DD cut enabled, the account ended at $878.
  - A buyer review reports a $2,500 account falling to $20. The developer wrote in the product chat: "Yes, we lost a grid two days ago."
  - — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- **Quantum Queen signal history:**
  - The developer cited "more than 30 months of live trading and over 5,000% growth" on a signal that started with a $100 deposit.
  - Archived snapshots show 21% drawdown in April 2026, then 85% drawdown and a zero balance by October 2026, after which the page was probably deleted. The author notes a zero balance can also come from withdrawals.
  - The signal was priced at up to $999/month with zero subscribers in every snapshot.
  - — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- **Earlier Quantum Queen incident (July 2026):** on a live IC Markets account the EA opened a deep XAUUSD buy grid, and an external utility closed everything at 30% drawdown. A normal backtest did not reproduce that exposure, but a 300 ms latency test showed repeated 30% drawdown hits. — [MQL5 blog 772412, 10 Jul 2026](https://www.mql5.com/en/blogs/post/772412), via search snippet; the full text could not be retrieved
- A review site reports one $10,000 Quantum Queen account losing 97% in 12 days, while another account on the same EA showed about 25% maximum drawdown over two years. I could not access the site to verify this (connection refused). — [oreshnikbot](https://oreshnikbot.com/quantum-queen-ea-review/), via search snippet only
- **March 2026 monthly snapshots (blog-reported, not verified):**

  | EA | March 2026 result | Drawdown | Notes |
  |---|---|---|---|
  | Quantum Queen | +24.99% | about 21.2% | |
  | Quantum King | +26.37% | about 29.3% | |
  | Gold Reaper V2.2 | +7.29% | about 16.9% | |
  | Gold House | +24.92% | about 2.9% | |
  | TwisterPro Scalper | +21.78% | about 2.5% | |
  | Quantum Valkyrie | -10.72% | about 23.6% | "significant capital adjustments" |

  — [MQL5 blog 768836](https://www.mql5.com/en/blogs/post/768836)
- A ForexPeaceArmy-hosted real statement for "GoldGloryEA" (2022) shows a maximal drawdown of 147.93%. — [FPA statement](https://www.forexpeacearmy.com/community/s3/statements/gold-glory-ea_real/statement_new.htm), via search snippet
- A Trustpilot listing for Gold Pecker shows mixed reviews, with some users reporting margin calls and total losses. — [Trustpilot](https://ca.trustpilot.com/review/goldpecker.com), via search snippet
- A search for multi-year real-account gold trend EAs found mostly records only months old, for example "Gold King v6", a Myfxbook demo account public since Aug 2026. — [MQL5 blog 775306](https://www.mql5.com/en/blogs/post/775306), via search snippet

### Inferences
- Realistic live numbers for a decent stop-loss gold EA look roughly like this: profit factor 1.5-2.5, win rate 55-75%, drawdown 10-25%, annual returns in the tens of percent rather than thousands. That is consistent with Gold Reaper's verified signal. Treat it as a single-system data point, not a population estimate.
- Grid systems can show 2+ years of clean live growth and still be one event away from ruin. Live history alone does not establish safety unless it includes a stress regime.

### Gaps
- I could not pull a representative set of multi-year (3+ year) gold-only Myfxbook records. Myfxbook pages were not fetched directly.
- No profit factor or win rate data was found for the Quantum signals before they failed.
- I could not verify Smart Gold Hunter's, Gold House's or TwisterPro's signals independently.

## 3. Patterns of failure

### Takeaway
The recurring failure modes are:
- grid/martingale baskets with no stop loss that lose a whole grid in one trending session;
- backtests flattered by the 2023-2026 gold bull market, by modelled ticks and by cheap spreads;
- very high basket win rates that hide a single loss larger than the account;
- survivorship in signal rankings.

### Cited Findings
- **Quantum Queen backtest, 2020-Oct 2026:** 1,589 of 1,590 baskets (99.94%) closed in profit, and the single loss was 104% of the account. — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- **Quantum Queen real-tick test from Aug 2025:** a $1,000 account grew for 14 months, then one basket lost $12,173. — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- **Quantum Queen Monte Carlo:** 1,000 histories wiped out a $1,000 account 20.4% of the time and a $500 account 49.3% of the time. — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- **Backtest of 43 paid gold EAs on MQL5:**
  - Setup: Jan 2015-Jul 2026, M15, 1-minute OHLC, defaults, equity drawdown.
  - Outcomes: 40% "excellent" (profit factor above 2, drawdown under 15%), 26% decent, 19% blew up (equity drawdown 60-102%), about 15% high-risk or not trading.
  - Every account-killer had strong recent months and one severe drawdown earlier, often in a regime the vendor's marketing period did not cover.
  - Price did not predict quality: the median price of the blown group was $499 versus $299 for the excellent group. The most expensive EA ($1,999, 100+ reviews) had a profit factor of 0.23 and a 99% drawdown. Review counts did not predict outcomes either.
  - Caveats: the author sells EAs and admits the 1-minute OHLC model flatters thin-TP scalpers. Individual EAs are not named.
  - — [MQL5 blog 773167, K. Sakamoto, 26 Jul 2026](https://www.mql5.com/en/blogs/post/773167)
- **Regime flattery:** gold's 2023-2026 uptrend made averaging down, dip buying and breakout chasing look strong; windows including 2013, 2020 or 2022 told a different story ("what looked like an edge was mostly the era"). Real-tick whipsaws punish tight-stop breakouts and thin-TP scalps. Narrow session filters decay faster, and spreads "vary several-fold between brokers and across the day". — [MQL5 blog 774275, K. Sakamoto, 18 Aug 2026](https://www.mql5.com/en/blogs/post/774275); author has a commercial interest
- **Main failure mode:** a Nov 2026 post says the main failure mode is a robot that "scales volume after a loss". In a long range the account either sits in a deep hole or blows up. — [MQL5 blog index teaser, P. Polikarpov, 26 Nov 2026](https://www.mql5.com/en/blogs/post/781959); excerpt only
- **Volatility shock context:** on 21 Oct 2025, spot gold fell about 6.3-6.8% to around $4,082 the day after a record of $4,381, the largest one-day decline since 2013 by most reports. — [Business Today](https://www.businesstoday.in/personal-finance/investment/story/gold-and-silver-prices-drop-sharply-marking-biggest-decline-since-2013-and-2021-499097-2025-10-21); [Finance Magnates](https://www.financemagnates.com/trending/gold-declines-68-largest-single-day-drop-in-five-years/)
- **Overfitting:** an MQL5 forum study of 1,500 strategy configurations (not gold-specific; backtest/OOS, not live) found:
  - 70 survived the walk-forward stage (41.2% pass rate), and 29 survived a 2x slippage stress (17.1%).
  - Configurations with an in-sample profit factor of 1.50 or more had a median out-of-sample profit factor of 0.96 and a 15% survival rate.
  - — [MQL5 forum 522040](https://www.mql5.com/en/forum/522040), via search snippet; the page returned 404 on fetch
- **Survivorship:** signal rankings only show survivors. In an illustrative (not measured) example, 4 of 20 survivors average +23.75% while all 20 average -75.25%. Most closures are quiet: the provider stops, the account closes. The author recommends sorting by account age and checking the share of signals older than two years. — [MQL5 blog 777995, A. Uja, 19 Oct 2026](https://www.mql5.com/en/blogs/post/777995)
- **Small accounts:** even a non-grid breakout EA with an 8.46% historical drawdown on $4,000 reaches 57.4% stress drawdown on $1,000 and 95.6% on the $600 minimum, because minimum lot size is fixed. — [MQL5 blog 776719](https://www.mql5.com/en/blogs/post/776719)
- **Latency:** in the July 2026 Quantum Queen incident, a test with 300 ms delay reproduced repeated 30% drawdown hits that a normal backtest did not show. — [MQL5 blog 772412](https://www.mql5.com/en/blogs/post/772412), via search snippet

### Inferences
- A 1% move against a 19-position grid was enough to stop out a $1,000 account. Gold's typical daily range makes grid ruin a matter of when, not if, unless there is a hard equity stop.
- Many 2024-2026 gold EA launches were developed and marketed inside a strong bull trend. Long-only or dip-buying logic tested only on that window should be presumed fragile.

### Gaps
- No measured population-level blowup rate for live gold signals was found. A Medium claim that most gold signals "disappear within months or reach drawdowns above 50%" has no methodology. A claim that more than 80% of aggressive grid accounts on XAUUSD lose everything within 12 months was unsourced and is excluded.
- I could not confirm a widely discussed late-January 2026 gold crash from the search results; only the Oct 2025 drop is cited above.

## 4. Red flags in marketing claims

### Takeaway
The strongest warning signs are:
- extreme gain-to-drawdown ratios;
- "verified" badges presented as proof of quality;
- default settings with protections switched off;
- page relisting that resets reviews;
- price ladders that rise with sales;
- monthly-return headlines with no multi-year, multi-regime history.

### Cited Findings
- **Implausible ratios:** for example, "Gold Heist EA" was promoted with +10,398% gain at 3.19% drawdown, and "Dark Gold" with +1,815.75% in about 7 months (Dec 2024-Jul 2025). Both appear on reseller pages. — [simpleforextools](https://simpleforextools.com/best-gold-trading-ea-mt5/); [cheapforexea](https://cheapforexea.com/product/dark-gold-ea-mt4/)
- **Myfxbook badges:** "Track Record Verified" only means the Myfxbook history matches the broker history. "Trading Privileges Verified" only means the publisher controls the account. Neither says anything about risk, representativeness or omitted accounts. — [Myfxbook help](https://www.myfxbook.com/help/verification)
- A forum user reported a privileges-verified account that was actually on a demo server (anecdotal). A missing "custom start date" is cited as a trust signal. — [EarnForex forum](https://www.earnforex.com/forum/threads/ways-to-recognize-fake-and-real-accounts-on-myfxbook.33417/latest); [BabyPips guide](https://forums.babypips.com/t/a-guide-to-using-and-recognising-myfxbook-accounts/52656)
- **Quantum Queen specifics:**
  - The DD cut was off by default, and the "High Risk" default was not disclosed in the preset descriptions.
  - The signal started with a $100 deposit and touted "5,000% growth", which is easy to achieve from a tiny base.
  - Price was ratcheted up "with every ten purchases".
  - After failure the product was relisted under a new page with fresh reviews, then a new product was announced within days.
  - — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- **Hidden deposits:** deposits and balance adjustments on signal pages can make visible drawdown understate real risk. — [MQL5 blog 768836](https://www.mql5.com/en/blogs/post/768836)
- **Concentrated growth:** the Gold Reaper signal page itself flags that "80% of growth came within 31 days", which illustrates how growth can be concentrated even in a decent system. — [MQL5 signal 2265877](https://www.mql5.com/en/signals/2265877)
- **Cherry-picked backtests:** many "real tick" backtest headlines are cherry-picked from many discarded settings. — [MQL5 blog 777995](https://www.mql5.com/en/blogs/post/777995)
- **Undisclosed early losses:** a Nov 2026 example ("Doberman Gold") markets +731% in backtests since 2023 but notes the "first 14 months closed below the deposit". — [MQL5 blog index](https://www.mql5.com/en/blogs/post/781959), headline only
- **Hired promoters:** ForexPeaceArmy has a thread on hired spammers promoting a gold EA ("Aureum Quant EA"). — [FPA thread](https://www.forexpeacearmy.com/community/posts/.486424), title via search only
- **Rules of thumb from a vendor guide (not authoritative):** require 26+ weeks and 100+ trades; a maximum drawdown under 25-30% suits most retail traders; doubling lot sizes after losses signals martingale. — [goldenviperea guide](https://goldenviperea.com/blog/tutorials/how-to-check-mql5-signal-performance-metrics); [goldenviperea](https://goldenviperea.com/blog/risk-money/how-to-avoid-martingale-strategies-blow-accounts)

### Inferences
- A 99% win rate on a grid EA is not a positive. It is the signature of an unbounded tail loss, as in Quantum Queen's 1,589 of 1,590 winning baskets.
- Reviews and star ratings on MQL5 can be reset by relisting, so check listing age and history (Wayback Machine) for prior versions.

### Gaps
- The ForexPeaceArmy "fake Myfxbook accounts scam" guide returned 403 and could not be read.

## 5. What do long-surviving gold systems share?

### Takeaway
The evidence is thin, but it consistently points to the same traits:
- a hard per-trade stop loss and no averaging-down;
- larger-timeframe structure (daily or H4 levels, wide ATR stops);
- several uncorrelated sub-strategies;
- modest realistic returns with drawdowns in the teens;
- tests across 2013/2020/2022 regimes and multiple brokers;
- accounts large enough relative to minimum lot size.

### Cited Findings
- **Gold Reaper:** daily/H4/H1 breakout levels with pending orders, eight sub-strategies, and a daily drawdown control. It has about 2 years live at 17% balance drawdown and a profit factor near 2 ([MQL5 signal 2265877](https://www.mql5.com/en/signals/2265877)). It survived a 1,000-scenario stress test with a 95th-percentile drawdown of 14.34% ([MQL5 blog 776719](https://www.mql5.com/en/blogs/post/776719)).
- Strategies that hold up on real ticks "tend to use larger scales, such as daily ranges and wide ATR-based stops". Recommended validation: profitable on at least two real data feeds, with re-testing on your own broker. — [MQL5 blog 774275](https://www.mql5.com/en/blogs/post/774275)
- **Correlation between sub-strategies:** in Gold Reaper, strategies 6 and 7 lost on overlapping days (134 of 186 losing days). Removing strategy 6 cut historical drawdown from 8.46% to 5.6%. — [MQL5 blog 776719](https://www.mql5.com/en/blogs/post/776719)
- **Hard equity stop:** enabling a 15% equity-drawdown cut turned a 94-96% loss into a 12% loss ($878 left of $1,000) on the same Quantum Queen night. — [MQL5 blog 778256](https://www.mql5.com/en/blogs/post/778256)
- The account-killers in the 43-EA study all had one severe drawdown in a regime outside the marketing window, so survivors are those tested across full history (2015-2026). — [MQL5 blog 773167](https://www.mql5.com/en/blogs/post/773167)
- Trend-following gold systems accept a low win rate (about 39%) in exchange for bounded losses. — [MQL5 product 187331](https://www.mql5.com/en/market/product/187331), vendor claim
- Practitioners recommend sorting signals by account age and asking providers what they have closed. — [MQL5 blog 777995](https://www.mql5.com/en/blogs/post/777995)

### Inferences
- The likely survivor profile: stop-loss breakout or trend logic, win rate 40-75%, profit factor 1.5-2.5, drawdown 10-25%, multiple sub-strategies, and minimum capital several times the vendor's stated minimum.
- Grid and martingale systems can survive for long periods, sometimes more than 2 years live, but they do not survive indefinitely without an equity stop. Their "survival" is a function of how long it has been since the last regime shock.

### Gaps
- I found no gold EA with a public, verified real-money record of 3+ years that I could inspect directly. This is either a genuine scarcity or a search limitation, and it should be stated as such in the report.
- There is no independent (non-vendor) study of live gold EA longevity. Every quantitative comparison found was produced by a competing seller.
