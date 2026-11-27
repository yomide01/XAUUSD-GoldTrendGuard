# MT5 Strategy Tester: Robust XAUUSD EA Validation (as of Nov 2026)

## Q1. Tester modelling modes, spread/commission/slippage handling, delays

### Takeaway
For gold, use "Every tick based on real ticks" (Model=4) as the final verdict on your own broker's tick history, with a non-zero execution delay and explicit commission. Treat 1-minute OHLC and Open-prices-only as fast screening modes only. The tester has no slippage parameter. Adverse fills come only from the delay settings and from real-tick spread variation, so you must also stress-test costs by hand.

### Cited Findings
- Modes: "Every tick" simulates all ticks from M1 bars and the help calls it "the most accurate but the slowest" generated mode. "Every tick based on real ticks" replays broker-accumulated ticks with no simulation, which is closest to live trading, but the first tick download can be slow. "1 minute OHLC" emulates only 4 prices per M1 bar. "Open prices only" uses only bar opens. "Math calculations" loads no history and skips margin control — [MT5 Help: Testing](https://www.metatrader5.com/en/terminal/help/algotrading/testing)
- Tick generation: an M1 bar with tick volume 1 gets one tick at Close. Volume 2 gets Open then Close. Volume 3 or more uses up to 11 reference points across the shadows plus intermediate ticks. If an M1 bar is missing but ticks exist for that minute, the ticks are ignored because M1 data is "considered more reliable". If a minute has no ticks, the tester generates them as in Every tick mode — [MT5 Help: Tick generation](https://www.metatrader5.com/en/terminal/help/algotrading/tick_generation)
- Spread: real ticks carry a variable spread inside the minute. In generated "Every tick" mode, "the Ask price is calculated as Bid + fixed spread of a corresponding minute bar", so intra-minute spread spikes (news, rollover) are not reproduced — [MT5 Help: Tick generation](https://www.metatrader5.com/en/terminal/help/algotrading/tick_generation)
- 1-minute OHLC: with tick volume above 4, only four prices are generated, so OnTick fires about 4 times per minute. Open prices only: OnTick fires only at bar open, stops and pending orders may trigger at different prices (especially on higher timeframes), Random Delay cannot be used, and the EA cannot access lower timeframes — [MT5 Help: Tick generation](https://www.metatrader5.com/en/terminal/help/algotrading/tick_generation)
- Delays: the choices are No delay ("ideal" fills, no requotes), Random delay (0–9 s, and if 9 a second 0–9 s is added: about 90% of delays are 0–8 s and 10% are 9–18 s), or Fixed delay (preset, custom, or your measured ping to the trade server). Delays apply only to EA trade actions (placing orders, modifying stops), not to pending-order executions. In instant execution an EA gets a requote if price moves more than its deviation — [MT5 Help: Testing](https://www.metatrader5.com/en/terminal/help/algotrading/testing)
- In the .ini file, ExecutionMode=0 is normal, -1 is random delay, and >0 is a fixed delay in ms (maximum 600000) — [MT5 Help: Command line](https://www.metatrader5.com/en/terminal/help/start_advanced/start)
- Commission (Advanced settings): set per symbol with multiple tiers. Charging can be instant per deal, daily, or monthly. Tiers can be based on volume or turnover. It can apply on entry, exit, or both. Units can be deposit, base, profit or margin currency, points, or % of deal value, charged per deal or per lot, with optional min/max. "Use predefined commissions" copies the account's commission settings. Custom symbols can also override spec parameters — [MT5 Help: Testing](https://www.metatrader5.com/en/terminal/help/algotrading/testing)
- Real-tick caveats: results depend on one broker's feed. Users report very different results between brokers, and log messages such as "Real ticks discarded", "Price mismatch" and "Minute bars absent", which show the tester can quietly mix real and generated data. One forum claim says generated ticks reach "90%+ accuracy" versus real ticks for strategies that don't need sub-minute precision. That is anecdotal — [MQL5 forum 168502](https://www.mql5.com/en/forum/168502); [MQL5 blog: neither Every Tick nor Real Ticks are perfect](https://www.mql5.com/es/blogs/post/765944); [MQL5 forum 441266](https://www.mql5.com/en/forum/441266); [MQL5 forum 190852](https://www.mql5.com/en/forum/190852)
- There are user reports of bad XAUUSD M1 data in the tester — [MQL5 forum 360082](https://www.mql5.com/en/forum/360082)

### Inferences
- Recommended workflow: (1) do rough screening and optimization in 1-minute OHLC (Model=1) for speed; (2) re-test the surviving sets on real ticks (Model=4) at your live broker. If the results diverge materially, the edge depends on intrabar path or spread, so treat it as suspect.
- Scalping or tight-SL/TP gold EAs (SL under about $3) are the most sensitive to mode. Gold spreads spike at rollover and on news, and only real ticks reproduce that.
- Slippage: I found no explicit slippage input in the MT5 tester docs. Model it by (a) using a random or fixed delay of, say, your ping or 100–500 ms on real ticks (price moves during the delay); (b) adding extra commission per lot as a slippage proxy; or (c) testing on a custom symbol with a widened spread. Always run a "costs x2" stress pass.
- Check the Journal for "real ticks discarded" or mismatch messages and for the History Quality figure before trusting a run.

### Gaps
- The official docs do not say how spread is modeled in 1-minute OHLC or Open-prices modes. The tester tab's "current spread" option was not covered in the pages I fetched.
- I found no official statement that slippage is modeled beyond delays and requotes.

## Q2. Forward testing, genetic vs complete optimization, overfitting, walk-forward, Monte Carlo

### Takeaway
MT5's built-in Forward option gives you only one IS/OOS split, so a true rolling walk-forward needs scripting (repeated .ini runs) or a third-party or MQL5-article library. Use genetic optimization to explore. Choose parameter plateaus, not peaks, and pick them before looking at forward results. Monte Carlo (trade reshuffle/skip, noise added to data) is not built into MT5 and has to be done externally.

### Cited Findings
- Forward options are No, 1/2, 1/3, 1/4, or Custom date. The latest part of the period is the forward segment, marked with a vertical line, and results appear on a separate "Forward" tab — [MT5 Help: Testing](https://www.metatrader5.com/en/terminal/help/algotrading/testing)
- In the .ini file, ForwardMode 0=off, 1=1/2, 2=1/3, 3=1/4, 4=custom via ForwardDate (YYYY.MM.DD). Forward results are written to a report file with a ".forward" suffix — [MT5 Help: Command line](https://www.metatrader5.com/en/terminal/help/start_advanced/start)
- MT5 forward-tests only the top passes: 10% after a complete search and 25% after a genetic search, topped up to 256 runs. There is no automatic rolling mode. A forward segment with few trades says little — [RoboForex blog: WFO in MT5](https://roboforex.com/blog/education/walk-forward-optimization-mt5/)
- Manual rolling WFA: fix the search window (e.g. 6 months) and the forward window (e.g. 2 months), run with custom dates, then shift both windows and repeat. Start with a 1/3 or 1/4 forward share and size windows by trade count. Signs of fragility: a lone peak, or a "neighbour" step costing more than 30% of the score. Choosing by forward score contaminates the OOS test. In their example, 3 of 4 forward windows lost money despite high search scores — [RoboForex blog](https://roboforex.com/blog/education/walk-forward-optimization-mt5/)
- Complete vs genetic: Slow complete tests every combination and is the most precise but slow. Fast genetic is "almost of the same quality" and much faster. Passes = population (64–256) × (15–31 unconditional generations + convergence generations, one-third of the unconditional count). Genetic is forced automatically above 100,000,000 combinations on 64-bit. Results are cached per generation so runs can resume — [MT5 Help: Optimization types](https://www.metatrader5.com/en/terminal/help/algotrading/optimization_types)
- Optimization criteria: Balance, Profit Factor, Expected Payoff, Drawdown min, Recovery Factor, Sharpe, Custom (OnTester()), and "Complex Criterion max". The complex criterion combines deal count, drawdown, recovery factor, expected payoff and Sharpe. The criterion matters only for genetic search — [MT5 Help: Optimization types](https://www.metatrader5.com/en/terminal/help/algotrading/optimization_types). In the .ini file, OptimizationCriterion 0=balance, 1=balance×profitability, 2=balance×expected payoff, 3=(100%−DD)×balance, 4=balance×recovery factor, 5=balance×Sharpe, 6=custom OnTester, 7=complex criterion — [MT5 Help: Command line](https://www.metatrader5.com/en/terminal/help/start_advanced/start)
- "All symbols selected in Market Watch" mode runs the same inputs across symbols, which is useful as a cross-market robustness check. It is not supported on the MQL5 Cloud Network — [MT5 Help: Optimization types](https://www.metatrader5.com/en/terminal/help/algotrading/optimization_types)
- WFA tooling in MQL5 articles: Korotky's "Custom Walk Forward optimization in MetaTrader 5" library supports rolling, anchored and cluster analysis — [MQL5 article 3279](https://www.mql5.com/en/articles/3279?print=). Azatskiy's "Continuous Walk-Forward Optimization" series builds an external auto-optimizer for MT5 — [MQL5 article 7538](https://www.mql5.com/en/articles/7538)
- Walk-Forward Efficiency (WFE) = OOS Sharpe / IS Sharpe per window. 0.50 is used as the minimum robustness bar, with an IS-Sharpe floor of 0.25 (windows with non-positive IS Sharpe fail). Rolling windows used 252 IS / 63 OOS daily bars, giving 16 windows from 1,298 bars. The author notes that 16 windows give noisy estimates (Iorkumbul, 9 Jul 2026) — [MQL5 article 23250](https://www.mql5.com/en/articles/23250)
- Monte Carlo (StrategyQuant): randomizing trade order, skipping trades, and perturbing parameters, data, spread and slippage gives confidence intervals. In one example, net profit of $6,990 fell to $3,943 at 95% confidence (with only 10 simulations). The cross-check funnel runs global filters, then a higher-precision retest, then MC trade manipulation, then additional markets. Thresholds are user-defined — [StrategyQuant docs: Monte Carlo](https://strategyquant.com/doc/monte-carlo-tests/); [StrategyQuant docs: Cross-checks](https://strategyquant.com/doc/cross-checks-robust-testing-overview/)
- StrategyQuant's own study ranked "additional markets" as the best robustness check and MC randomization of history as second best. It is a vendor study framed as trends, not validated thresholds — [StrategyQuant blog](https://strategyquant.com/blog/analysis-of-selected-robustness-tests-in-strategyquant-x-on-forex/)
- One MC rule of thumb: the Return/Drawdown ratio in the simulation should be at least 50% of the original backtest's — [MQL5 blog 743257](https://www.mql5.com/en/blogs/post/743257)
- Build Alpha's Noise Test perturbs historical prices to build hundreds or thousands of altered series. If the original backtest is far better than the noise distribution, that signals overfitting. Its other checks are "Vs Random" and "Vs Others" (related markets). These are vendor and founder sources — [Build Alpha blog: Noise test](https://buildalpha.blogspot.com/2019/09/noise-test.html); [SeeItMarket](https://seeitmarket.com/?p=48626)
- A 2026 arXiv paper proposes an IS → WFA → OOS protocol with execution-degradation stress tests (wider spreads, adverse fills) — [arXiv 2603.09219](https://arxiv.org/pdf/2603.09219)

### Inferences
- Practical XAUUSD protocol:
  1. Hold out the most recent 12–18 months and never touch it until the end.
  2. Use genetic optimization in OHLC mode on the remainder with a custom OnTester criterion, e.g. one that penalizes low trade counts and drawdown.
  3. Keep few free parameters and coarse steps. Inspect the 2D optimization graph for plateaus.
  4. Run a rolling WFA by scripting .ini runs (ForwardMode=4 plus a shifting ForwardDate). Require WFE ≥ 0.5 and most OOS windows profitable.
  5. Re-test on real ticks with delay and doubled costs.
  6. Do Monte Carlo externally: export deals from the report or OnTester and use Python or StrategyQuant.
  7. Test on another broker's feed or on XAUEUR/XAGUSD with "all symbols" mode.
  8. Run a demo forward test.
- The number of optimization passes you try inflates the chance of a false discovery (backtest overfitting, cf. Bailey et al., as cited in the arXiv paper). Record how many configurations you tried.

### Gaps
- I found no official MetaQuotes guidance on a minimum trade count or WFE threshold. The thresholds above come from article authors and vendors.
- MT5 has no built-in Monte Carlo. I did not check third-party MT5 MC tools such as QuantAnalyzer.

## Q3. Command-line / .ini automation of terminal64.exe

### Takeaway
Run `terminal64.exe /config:"C:\path\test.ini"` with a [Tester] section. Set ShutdownTerminal=1 and Report=... to batch runs, and give each parallel instance its own Port. Optimization requires a .set file in MQL5\Profiles\Tester.

### Cited Findings
- Syntax is `terminal64.exe /config:c:\myconfiguration.ini`. The config file is read-only while the platform runs, and interface changes are not saved to it. `/portable` keeps data in the install folder (needs write rights; in Program Files it needs admin rights and UAC off). Other switches are `/login:` and `/profile:`. Invalid key values fall back to defaults — [MT5 Help: Command line](https://www.metatrader5.com/en/terminal/help/start_advanced/start)
- [Tester] keys (same source):
  - Expert: the EA file name. If it is absent, no test runs.
  - ExpertParameters: a .set file in MQL5\Profiles\Tester. The default is Expert_name.set. Optimization is impossible without a parameters file.
  - Symbol: the main symbol. The last one used is the default.
  - Period: any of the 21 timeframes. H1 is the default.
  - Login: the emulated account number.
  - Model: 0=Every tick (default), 1=1-minute OHLC, 2=Open prices, 3=Math, 4=Every tick based on real ticks.
  - ExecutionMode: 0 normal, -1 random delay, N>0 = fixed delay in ms (max 600000).
  - Optimization: 0 off, 1 slow complete, 2 fast genetic, 3 all Market Watch symbols.
  - OptimizationCriterion: 0–7 (see Q2).
  - FromDate / ToDate: YYYY.MM.DD.
  - ForwardMode: 0–4. ForwardDate: YYYY.MM.DD, valid only when ForwardMode=4.
  - Report: the file name, relative to the platform folder. Subfolders must already exist. The default extension is .htm for a single test and .xml for optimization, and forward results go to a file with the ".forward" suffix.
  - ReplaceReport: 0 = no overwrite (a [n] suffix is added), 1 = overwrite.
  - ShutdownTerminal: 0/1. It resets to 0 if a user stops the test.
  - Deposit, Currency (3-letter code), Leverage ("1:100").
  - UseLocal / UseRemote / UseCloud: 0/1.
  - Visual: 0/1.
  - Port: the local agent port, needed for parallel runs.

### Inferences
- Example ini (keys from the docs above, values illustrative):
```
[Tester]
Expert=MyGoldEA
ExpertParameters=MyGoldEA.set
Symbol=XAUUSD
Period=M15
Model=4
ExecutionMode=150
Optimization=0
FromDate=2021.01.01
ToDate=2025.06.30
ForwardMode=4
ForwardDate=2024.07.01
Deposit=10000
Currency=USD
Leverage=1:100
Report=reports\gold_wf01
ReplaceReport=1
ShutdownTerminal=1
UseCloud=0
```
  In PowerShell: `Start-Process "C:\Program Files\MetaTrader 5\terminal64.exe" -ArgumentList '/config:"C:\cfg\gold_wf01.ini"' -Wait`, then loop over generated ini files for a rolling WFA.
- The terminal normally needs to be logged into the broker account (a [Common] section with Login/Server, or a running session) so it can download history. Do not hard-code passwords in shared files.
- The input ranges for optimization live in the .set file (value||start||step||stop||Y/N syntax). That syntax was not covered on the help page I fetched, so verify it by saving a .set file from the tester.

### Gaps
- The [Common] section keys (Login, Password, Server) and the .set file range syntax were not extracted in detail here.

## Q4. Reading the MT5 tester report and robust thresholds

### Takeaway
Judge by equity drawdown (not balance drawdown), recovery factor, trade count, and the stability of results across forward and walk-forward windows, rather than by net profit or PF alone. The MT5 Sharpe is computed per trade or period with a risk-free rate of zero, so it is not comparable to an annualized fund Sharpe.

### Cited Findings (definitions from [MT5 Help: Testing report](https://www.metatrader5.com/en/terminal/help/algotrading/testing_report))
- History Quality: the share of correct M1 data, where gaps and volume-1 bars with differing OHLC count as bad. It is shown in 1–199 intervals, with red marking quality below 50%.
- Profit Factor = gross profit / gross loss.
- Recovery Factor = profit / maximal drawdown.
- Expected Payoff = average result per deal.
- Sharpe = (return − risk-free) / stdev, with risk-free set to 0. The help's own scale: <0 unprofitable, 0–1 risk not clearly paid off, ≥1 good, ≥3 very good.
- Z-score measures how far wins and losses cluster versus random. Above +3 means a win is likely followed by a loss; below −3 means a win is likely followed by a win (99.67% confidence).
- LR Correlation is the correlation of the balance curve with its linear regression. Near 1 means a smooth curve; near 0 means random. LR Standard Error is the deviation from the regression line in deposit currency, comparable only at equal initial deposits.
- AHPR is the arithmetic mean of per-trade % changes and usually overstates results; GHPR is the geometric mean.
- Drawdown Absolute = initial deposit − minimum balance or equity. Maximal = the largest peak-to-next-low drop in money (with %). Relative = the largest peak-to-trough % drop (with money).
- Margin Level is the lowest margin level during the test. OnTester result is the custom criterion.
- MFE/MAE correlation: near 1 is ideal.
- Holding time: minimum, maximum and average.

### Other Cited Findings
- Return/DD in a Monte Carlo simulation should be at least 50% of the backtest's — [MQL5 blog 743257](https://www.mql5.com/en/blogs/post/743257). WFE ≥ 0.5 — [MQL5 article 23250](https://www.mql5.com/en/articles/23250)
- StrategyQuant gives no universal PF threshold. Its filters are user-defined — [StrategyQuant docs](https://strategyquant.com/doc/cross-checks-robust-testing-overview/)

### Inferences
- These practitioner rules of thumb are not from official sources and are not validated:
  - Aim for PF of about 1.3–2.0 after realistic costs. A PF above 3 with many trades usually signals curve-fitting or unrealistic fills.
  - Aim for a recovery factor above about 3 over a multi-year test.
  - Equity relative DD should stay within your tolerance after a Monte Carlo 95% worst case (often about 1.5–2× the backtest DD).
  - LR correlation above about 0.9.
  - Z-score within ±2 is normal. A large |Z| invites anti-martingale or martingale sizing ideas but should be treated cautiously.
  - At least about 200–300 trades in-sample and 30–50 or more per OOS window.
- For a gold EA, watch "Balance DD" versus "Equity DD". Grid or martingale gold EAs show a small balance DD but a huge equity DD. Use the equity numbers and the margin-level minimum.
- History Quality below 90% (or red intervals), or a real-tick journal full of mismatches, invalidates the statistics.

### Gaps
- I found no authoritative or peer-reviewed thresholds for PF, RF, LR correlation or Z-score. The numbers in the inferences above are common forum and practitioner heuristics and need user validation.

## Q5. Typical XAUUSD specs at retail brokers and server time conventions

### Takeaway
At most MT5 retail brokers, 1 lot = 100 oz and prices have 2 digits (tick 0.01 = $1 per lot), but some use 3 digits, with 10× the points. Spreads are typically $0.15–0.30 in normal hours and blow out at rollover and on news. Most brokers run GMT+2 in winter and GMT+3 in summer so that 17:00 New York = 00:00 server time, which creates DST-gap traps for session-based EAs. Always read your own broker's Specification window.

### Cited Findings
- Contract 100 oz/lot. Digits 2 (or 3). Tick size 0.01 and tick value $1.00 per lot on 2-digit feeds, so $1.00 of price movement = $100 per lot. Min volume 0.01 (1 oz), step 0.01, max often 50–100 lots — [fxnx: XAUUSD spec fields](https://fxnx.com/en/blog/xauusd-contract-specifications-mt5-every-field-explained); [fxnx: why 1 lot = 100 oz](https://fxnx.com/en/blog/mt5-xauusd-contract-size-why-1-lot-100-oz). (fxnx is a broker blog, so treat its numbers as illustrative.)
- Spreads: normally $0.15–$0.30. They can exceed $3.00 on high-impact news and reach $2–$5 at rollover on some retail feeds. Stops level is 0 at raw/ECN brokers and often 20–100 points at dealing-desk or prop firms. Swap can be set in points, percent, or money. Triple swap on Wednesday. Rollover window roughly 23:00–00:05 server time. Margin example: 1 lot at 1:200 and $2,650 needs $1,325 — [fxnx](https://fxnx.com/en/blog/xauusd-contract-specifications-mt5-every-field-explained)
- IG's MT5 product page lists 100 troy oz per contract — [IG](https://www.ig.com/ae/help-and-support/articles/759966-what-are-ig-s-commodities-mt5-product-details)
- A forum report shows XAUUSD tick value of 0.1 USD despite contract 100 / tick 0.01, i.e. a broker spec discrepancy. EAs should compute risk from SYMBOL_TRADE_TICK_VALUE/SIZE, not from hard-coded values — [MQL5 forum 519503](https://www.mql5.com/en/forum/519503)
- Symbol naming varies (GOLD, XAUUSD.m, other suffixes) — [fxnx: symbol variants](https://fxnx.com/en/blog/xauusd-symbol-variants-mt5-gold-xauusd-m-suffixes)
- Server time: many brokers use GMT+2 in winter and GMT+3 in summer, switching on the US calendar so the NY 17:00 close lands at 00:00. Others switch on the EU calendar or don't switch at all. A fixed "NY = server − 7h" offset is wrong for about 3 weeks a year (e.g. 8–29 March and 25 Oct–1 Nov), and backtests then trade the wrong hour. Compute the offset from each bar's date — [MQL5 forum 517402](https://www.mql5.com/en/forum/517402); [MQL5 blog 774934](https://www.mql5.com/en/blogs/post/774934); [MQL5 blog 781133](https://www.mql5.com/en/blogs/post/781133); [MQL5 blog 778462: detecting GMT offset from history](https://www.mql5.com/en/blogs/post/778462)
- The tester simulates time using server timestamps of the history. TimeGMT() in the tester is not a reliable live GMT — [MQL5 forum 280517](https://mql5.com/en/forum/280517)

### Inferences
- In the tester, use custom commission (e.g. $5–7 per lot round trip for raw accounts, matching your broker) and real ticks so that spread spikes at rollover hit your stops as they would live. Consider an EA-level filter that blocks entries around 23:00–01:00 server time and around news.
- Swap is applied in the tester from the symbol's current specification. Historical swap rates are not replayed, so multi-day-holding results use today's swap across the whole history. (This is an inference based on how the tester uses symbol specs and is not confirmed in the sources fetched.)
- Gold prices rose a lot over 2020–2026. Fixed dollar SL/TP or point-based parameters behave differently across eras, so prefer ATR- or %-based parameters and position sizing for walk-forward stability.

### Gaps
- I found no authoritative cross-broker survey of 2026 XAUUSD spreads or swaps. The figures above come from one broker blog.
- I did not confirm from official docs that the tester uses the current swap rates rather than historical ones.
