# Gold (XAUUSD spot / COMEX GC) intraday time-of-day and session structure for H1 breakout entries, as of November 2026

Conventions used throughout: Headway server time (S) = New York time (ET) + 7 h all year (GMT+2 when the US is on standard time, GMT+3 during US daylight saving time). So 00:00 S = 17:00 ET. GMT = S - 2 (US winter) or S - 3 (US summer). London = S - 2 except in the US/UK daylight-saving mismatch weeks, when London = S - 3 (see Q6). The EA enters at the open of the H1 bar after the breakout bar closes (sample entry times in the backtest are HH:00:00-HH:00:08). So **entry hour h means the breakout was set by the bar h-1 (h-1:00-h-1:59 S)**.

Evidence-quality tags: [Official] exchange or government source; [Peer-reviewed]; [Practitioner-data] a transparent practitioner dataset; [Vendor/low] commentary, a vendor blog or an unsourced claim; [Local in-sample] this project's own backtest.

## Q1. Hourly volatility and volume profile across Asia, London and New York: when are liquidity and directional follow-through highest and lowest?

### Takeaway
Gold's hourly range has a small Asian bump at the Tokyo/Shanghai open (03:00-04:59 S), a London-morning plateau (09:00-11:59 S) and one dominant New York peak at 15:00-17:59 S (08:00-10:59 ET). Each of those three hours has about 3.3-3.6x the range of the quietest hour, and together they carry about 23.5% of the day's summed H1 range. The quietest hours are 23:00 S, 01:00-02:59 S and 06:00-07:59 S. Spread cost relative to the hourly range is lowest in the NY peak and three to four times higher around the rollover and in the late-Asia lull. Asia's share of COMEX gold volume has risen from about 15% (2012) to over one-third (Q2 2025), and in 2025-2026 the Shanghai-morning hour (04:00 S) joined the five most volatile hours.

### Cited Findings
- **H1 range by server hour, from a GMT+2/+3 MT5 server [Practitioner-data].** FreshForex-MT5, 2 Jan 2020 to 13 Nov 2026, 40,608 H1 bars over 1,774 days; statistic is the high-low range in USD. The author notes hour 15 contains the 08:30 ET data release, which matches the NY+7 convention. Hours were converted with S - 7 = ET and S - 2 = London (aligned periods). — [MQL5 blog 780656 (Polikarpov, 15 Nov 2026)](https://www.mql5.com/en/blogs/post/780656)

| Server hour | ET | London | Median H1 range (USD) | Ratio to quietest hour (23) | Share of day's range |
|---|---|---|---|---|---|
| 01 | 18:00 | 23:00 | 3.25 | 1.13 | 3.24% |
| 02 | 19:00 | 00:00 | 3.29 | 1.14 | 2.98% |
| 03 | 20:00 | 01:00 | 4.51 | 1.57 | 4.19% |
| 04 | 21:00 | 02:00 | 5.18 | 1.80 | 4.60% |
| 05 | 22:00 | 03:00 | 4.03 | 1.40 | 3.52% |
| 06 | 23:00 | 04:00 | 3.21 | 1.11 | 2.82% |
| 07 | 00:00 | 05:00 | 3.45 | 1.20 | 3.00% |
| 08 | 01:00 | 06:00 | 4.35 | 1.51 | 3.81% |
| 09 | 02:00 | 07:00 | 5.40 | 1.88 | 4.40% |
| 10 | 03:00 | 08:00 | 6.01 | 2.09 | 4.74% |
| 11 | 04:00 | 09:00 | 5.21 | 1.81 | 4.24% |
| 12 | 05:00 | 10:00 | 4.75 | 1.65 | 3.83% |
| 13 | 06:00 | 11:00 | 4.69 | 1.63 | 3.85% |
| 14 | 07:00 | 12:00 | 5.38 | 1.87 | 4.40% |
| 15 | 08:00 | 13:00 | 9.70 | 3.37 | 7.82% |
| 16 | 09:00 | 14:00 | 10.32 | 3.58 | 8.02% |
| 17 | 10:00 | 15:00 | 9.59 | 3.33 | 7.63% |
| 18 | 11:00 | 16:00 | 6.65 | 2.31 | 5.50% |
| 19 | 12:00 | 17:00 | 5.24 | 1.82 | 4.23% |
| 20 | 13:00 | 18:00 | 4.84 | 1.68 | 3.98% |
| 21 | 14:00 | 19:00 | 4.01 | 1.39 | 3.66% |
| 22 | 15:00 | 20:00 | 3.91 | 1.36 | 3.37% |
| 23 | 16:00 | 21:00 | 2.88 | 1.00 | 2.41% |
| 00 | 17:00 | 22:00 | 4.12 (only 123 bars; mean 11.32 because of gaps) | n/a | n/a |

- Same study, stability over time: the top three hours by median were 15, 16 and 17 in every year 2020-2026. The hour-16 to hour-23 ratio stayed between 2.7 and 5.3 each year. The whole-tape median H1 range was 4.01 USD in 2020-2024 and 12.54 USD in 2025-2026 (hour 16: 8.44 and 21.61). In 2025-2026, hour 04 entered the top five. Hours 15-17 together contribute about 23.5% of each day's summed H1 range. — [MQL5 blog 780656](https://www.mql5.com/en/blogs/post/780656)
- **Mean range by UTC hour, Dukascopy XAUUSD 2010-2026 [Practitioner-data].** Values: 13:00 UTC 0.479% of price (about $9.1), 14:00 UTC 0.472%, 12:00 UTC 0.414%, 15:00 UTC 0.400%, 16:00 UTC 0.311%, 01:00 UTC 0.297%. The quietest hour is 21:00 UTC at 0.155%, so 13:00 UTC moves about 3.1x as much. Session mean ranges: Asia (00-07 UTC) 0.618%, London (07-12 UTC) 0.598%, New York (12-17 UTC) 0.977%, NY late (17-22 UTC) 0.510%, rollover (22-24 UTC) 0.231%. — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
  - In server time, 13:00 UTC is 15:00 S in US winter and 16:00 S in US summer, and 21:00 UTC is 23:00 S or 00:00 S. The UTC Asia session (00-07) is 02:00-08:59 S in winter and 03:00-09:59 S in summer.
- **Spread cost as a share of the mean hourly range (same Dukascopy study; median spread since 2003 is $0.37) [Practitioner-data].** 13:00 and 14:00 UTC 4.7%, 15:00 UTC 5.5%, 04:00 UTC 13.3%, 22:00 UTC 13.2%, 21:00 UTC 19.8%. — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
- **A shorter-sample study agrees on the shape [Vendor/low].** On 2,599 hourly bars, 13:00 UTC averaged $24.09 of range and the 21:00 UTC rollover hour $2.80. — [GoldHunts](https://goldhunts.com/gold-research/xauusd-volatility-study)
- **Session ATR bands from an unsourced education page [Vendor/low].** Asian $8-14, London morning $18-28, London/NY overlap $30-55+, late NY (after 19:00 GMT) $6-10. Typical spread is about $0.35 in Asia vs $0.15 in the overlap. No data period is disclosed. — [FXNX](https://fxnx.com/en/blog/xauusd-trading-hours-session-range-spread-cost-windows)
- **COMEX gold volume share in Asian hours [Official, via search summaries; the CME pages timed out on direct fetch].**
  - CME: Asian hours (06:00-18:00 Singapore time) historically accounted for about 25% of GC volume, rising to over one-third in Q2 2025. — [CME OpenMarkets 2025](https://www.cmegroup.com/openmarkets/metals/2025/Asias-Growing-Gold-Demand-Fuels-Surging-Derivatives-Market.html)
  - Micro Gold (MGC): about 42% of volume traded in Asian hours in Q2 2025, with bid/offer spreads averaging about 2 ticks across all hours. — [Interactive Brokers citing CME](https://www.interactivebrokers.eu/campus/traders-insight/securities/commodities/asias-growing-gold-demand-fuels-surging-derivatives-market/); [Kitco](https://www.kitco.com/news/article/2025-08-27/chinese-and-indian-gold-demand-are-fueling-asias-surging-derivatives-market)
  - Earlier CME figures used an 08:00-20:00 SGT definition: Asia had over 33% of GC volume vs 15% in 2012, 35% in Q1 2018 and 38% in April 2018. CME said traders could consistently trade at least about 20 lots in Asia hours without moving price. — [CME: Asia-hours liquidity](https://www.cmegroup.com/education/articles-and-reports/liquidity-of-comex-gold-and-silver-is-excellent-during-asia-hours); [CME: Trading COMEX Gold and Silver](https://www.cmegroup.com/education/articles-and-reports/trading-comex-gold-and-silver)
  - 06:00-18:00 SGT is 00:00-11:59 S in US winter and 01:00-12:59 S in US summer, so this "Asia" window also includes the London morning.
- **Who leads price discovery [Peer-reviewed].** Hauptfleisch, Putniņš & Lucey (J. Futures Markets 2016), 17 years of intraday data: both London spot and New York futures contribute to price discovery, but NY futures play the larger role on average, even though London spot volume is more than ten times NY volume. Price discovery varies with market structure, liquidity, daylight hours and macro announcements. — [EconPapers](https://econpapers.repec.org/RePEc:wly:jfutmk:v:36:y:2016:i:6:p:564-586); [UTS](https://opus.lib.uts.edu.au/handle/10453/41414)
- **US hours are the most macro-driven [Vendor/low, but quantitative].** From September to mid-November 2026, the hourly gold-DXY correlation was -0.57 in the US session vs about -0.32 in Asia and Europe. — [Investing.com mirror of FOREX.com, D. Scutt, 16 Nov 2026](https://www.investing.com/analysis/gold-outlook-asia-buys-the-dip-us-hammers-the-rip-200691610)
- A free MQL5 indicator computes median range by hour from the user's own broker feed, so the profile above can be checked on Headway. — [MQL5 Code Base 79851](https://www.mql5.com/en/code/79851)

### Inferences
- Liquidity and participation are highest at 15:00-18:59 S (08:00-11:59 ET): US data, COMEX/US-equity opens, the LBMA PM auction and the London-NY overlap. They are moderately high at the London open (09:00-11:59 S) and at the Tokyo/Shanghai open (03:00-04:59 S, which grew in 2025-2026). They are lowest at 23:00-02:59 S (pre-halt, halt and reopen) and 05:00-08:59 S (the lull between the Shanghai morning and London).
- A 20-bar Donchian channel is pierced mostly by high-range bars, so breakouts cluster in the NY peak. In this EA's 2022-2026 backtest, 129 of 342 entries (38%) were at 16:00-18:59 S (see Q2).
- Rough CME arithmetic (inference): about 1/3 of GC volume falls in the 12 Singapore-day hours and about 2/3 in the remaining roughly 11 hours, which are mostly London/NY. That implies per-hour volume in London/NY hours of roughly twice Asian hours on average.
- Asian-session spot gold is not illiquid in absolute terms; CME reports tight spreads. The problem for breakouts is relative: lower range and participation, so a higher share of the range is noise and cost.

### Gaps
- I could not retrieve an hour-by-hour CME GC volume table. CME pages timed out, and the Asia-share figures above come from search summaries of CME pages.
- The hourly profile is from FreshForex, not Headway. Both appear to run the NY+7 clock, but Headway's own profile should be confirmed with the indicator above or with exported H1 data.
- No source measured hourly market depth for spot XAUUSD at retail MT5 brokers.

## Q2. Do breakouts in the Asian session fail (reverse) more often than breakouts at or after the London open or the NY/COMEX open? Any quantitative studies?

### Takeaway
I found no peer-reviewed study of gold breakout follow-through by session. Indirect evidence (lower ranges, three to four times the cost-to-range ratio, vendor false-break statistics) and this EA's own 2022-2026 trades point the same way. Entries at 01:00-09:59 S won 37.4% with PF 0.98, against 42.9% (PF 1.66) for London 10:00-14:59 S and 43.9% (PF 1.94) for NY 15:00-22:59 S. The gap depends strongly on the regime. It was severe in 2022-2024: entries outside 09:00-20:59 S won 18.8% with PF 0.23 on 48 trades. It disappeared in the Asia-led 2025-2026 market: 52.5% win rate, PF 2.13, 40 trades.

### Cited Findings
- **Careful independent tester [Practitioner-data].** M5 real bid/ask 2016-2026, with commission and slippage, compared against random entries. Unger hourly breakouts made 0.000R per trade. The Asian box breakout made +0.035R, "real but too small to trade". Many gold breakouts lost in 2016-2021 and worked only in 2022-2026. — [MQL5 blog 777404 (Nambala)](https://www.mql5.com/en/blogs/post/777404)
- **Vendor false-break statistics [Vendor/low; seen via search summary, not fetched].** 58% false breaks in low-ATR conditions and 74% in high-ATR conditions for the 20:00-00:00 GMT window, on M5 data Jan 2023 to Mar 2026, with no sample sizes. That window is 22:00-01:59 S in US winter and 23:00-02:59 S in US summer. — [MQL5 blog 769680](https://www.mql5.com/en/blogs/post/769680)
- **Unquantified practitioner claims [Vendor/low].** "Small breakouts of intraday levels during 00:00 to 08:00 UTC frequently reverse immediately." — [Pro-Scalper](https://www.pro-scalper.com/xauusd-strategies/gold-breakout-strategy). A trader survey (perception, not prices) found 47% report their largest losses in the Asian session. — [Traders Union](https://tradersunion.com/interesting-articles/gold-trading-time-analysis/)
- **Cost hurdle [Practitioner-data].** Spread is 13.3% of the mean hourly range at 04:00 UTC vs 4.7% at 13:00 UTC (Q1). — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
- **This EA's own trades by entry hour [Local in-sample].**
  - Run: GoldTrendGuard full-period validation report on Headway-Real, XAUUSD H1, 1 Jan 2022 to 27 Nov 2026, 342 trades, inputs StartHour=1, EndHour=22, FridayCutHour=19, MaxSpread=60 points, risk 0.5%.
  - Method: I paired the in and out deals from the report. R is approximated as net P/L divided by (0.5% x balance before entry).
  - The news filter is disabled in the tester (`NewsActive()` returns false when `MQL_TESTER`, GoldTrendGuard.mq5 line 549), so these trades include news-bar breakouts.
  - Overall: 41.8% winners, about +0.21R per trade, PF 1.58. — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm); [GoldTrendGuard.mq5](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/GoldTrendGuard.mq5)

| Entry hour (S) | Signal bar (ET) | n | Win % | Avg R | PF |
|---|---|---|---|---|---|
| 02 | 18:00-18:59 | 13 | 38.5 | -0.09 | 0.90 |
| 03 | 19:00-19:59 | 10 | 50.0 | +0.25 | 1.97 |
| 04 | 20:00-20:59 | 16 | 43.8 | +0.12 | 1.49 |
| 05 | 21:00-21:59 | 16 | 25.0 | -0.21 | 0.65 |
| 06 | 22:00-22:59 | 8 | 62.5 | +0.37 | 3.49 |
| 07 | 23:00-23:59 | 5 | 20.0 | -0.10 | 0.88 |
| 08 | 00:00-00:59 | 14 | 14.3 | -0.49 | 0.21 |
| 09 | 01:00-01:59 | 17 | 47.1 | -0.01 | 1.03 |
| 10 | 02:00-02:59 | 17 | 35.3 | +0.03 | 1.07 |
| 11 | 03:00-03:59 (London open bar) | 17 | 29.4 | -0.06 | 0.99 |
| 12 | 04:00-04:59 | 14 | 57.1 | +0.90 | 3.59 |
| 13 | 05:00-05:59 (LBMA AM 10:30 London) | 13 | 53.8 | +0.53 | 2.12 |
| 14 | 06:00-06:59 | 9 | 44.4 | +0.30 | 1.61 |
| 15 | 07:00-07:59 | 17 | 52.9 | +0.36 | 2.19 |
| 16 | 08:00-08:59 (08:20 COMEX open, 08:30 data) | 52 | 36.5 | +0.25 | 1.60 |
| 17 | 09:00-09:59 (09:30 equities open) | 37 | 40.5 | +0.17 | 1.45 |
| 18 | 10:00-10:59 (10:00 data + LBMA PM) | 40 | 57.5 | +0.73 | 4.83 |
| 19 | 11:00-11:59 | 10 | 40.0 | +0.34 | 1.99 |
| 20 | 12:00-12:59 | 11 | 45.5 | -0.14 | 0.65 |
| 21 | 13:00-13:59 (around the COMEX settlement) | 6 | 16.7 | -0.33 | 0.28 |

- Same backtest, aggregated:
  - By session [Local in-sample]:
    - Asia 01-09 S: n=99, 37.4% winners, -0.05R, PF 0.98, -4.5R total.
    - London 10-14 S: n=70, 42.9%, +0.31R, PF 1.66.
    - NY 15-22 S: n=173, 43.9%, +0.31R, PF 1.94.
  - Late-Asia lull (05-08 S): n=43, about 28% winners, -7.7R total. Tokyo/Shanghai open (02-04 S): n=39, about 44% winners, +3.3R.
  - No entries occurred at 01:00 S or 22:00-23:59 S. — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)
- By period [Local in-sample]:
  - 2022-2024: entries outside 09-20 S had n=48, 18.8% winners, -0.40R, PF 0.23 (z = -3.2 vs the overall win rate). Entries inside 09-20 S had n=181, 40.3%, +0.23R, PF 1.52.
  - 2025-2026: outside 09-20 S had n=40, 52.5%, +0.32R, PF 2.13. Inside had n=73, 54.8%, +0.50R, PF 2.84.
  - Asia (01-09 S) by year: 2022 20% winners (-8.7R); 2023 20% (-4.4R); 2024 25% (-6.9R); 2025 53% (+6.9R); 2026 56% (+8.6R).
  - Source: [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)
- **Asian hours carried gold's gains in 2020-2026 [Vendor/low, quantitative].** In COMEX 30-minute data from Jan 2020 to 18 Nov 2026, the simple sum of session returns was +51% for Asia (18:00-03:00 NY = 01:00-09:59 S), +2% for London (03:00-08:30 NY = 10:00-15:29 S) and +5% for NY (08:30-17:00 NY = 15:30-23:59 S). In 2026 alone, NY was -23% and overnight +8%. — [TradingView, fx_Vladi](https://www.tradingview.com/chart/GC1!/Of97JHNW-Since-2020-Almost-All-of-Gold-s-Gains-Came-While-New-York-Was-A/)

### Inferences
- Mechanism (inference): a breakout made on thin Asian participation has to survive the London and NY re-pricing, when the dominant price-discovery venue (NY futures) and the macro flow arrive. In normal regimes those sessions often reverse thin-hour breakouts. When Asian physical and ETF buying is itself the trend driver, as in 2025-2026, Asian breakouts in the trend direction work.
- So a fixed "no Asia" block is regime-fragile. The most consistent negative pocket is the late-Asia lull: entry hours 05-08 S, signal bars 21:00-00:59 ET, i.e. Shanghai late morning and lunch through to before London. It was negative in 2022, 2023 and 2024 and only mixed in 2025-2026 (see Q7).
- The London-open bar itself (entry hour 11 S) had a low win rate (29%) but near-zero expectancy. That fits the "London open fakes" folklore, but n=17 is too small to act on.
- Statistical caution: with 20 hourly cells, about one |z| > 2 is expected by chance. Only hour 08 (z = -2.1) and hour 18 (z = +2.0) reach that level, so single-hour effects are not reliable. The session-level and 2022-2024 off-hours differences are more credible because they are larger and agree in direction with the volatility and cost evidence.

### Gaps
- No peer-reviewed or exchange study of gold breakout follow-through by session or hour was found.
- The EA breakdown is one in-sample backtest. R is approximated. It ignores path dependency: a blocked signal may re-trigger at a later bar and change the trades that follow. The news filter was off in the tester.
- The vendor false-break figures (MQL5 769680) were not verified at source.

## Q3. Intraday momentum and reversal effects in gold: first-half-hour momentum, overnight vs intraday returns, London AM/PM fix after 2015, Shanghai Gold Exchange fix

### Takeaway
Intraday momentum (the early-session or rest-of-day return predicting the last 30 minutes) is well documented in equity and broad futures samples and in Chinese gold futures. I found no COMEX-gold or XAUUSD-specific study. The "gold rises overnight/Asia, falls in the US day" asymmetry was peer-reviewed for 1985-2012 and later said to be weakening, but it re-appeared strongly in 2020-2026 practitioner data and dominated 2026 (Asia +3.4%, US -28.1% YTD). The pre-2015 London PM-fix downward bias belongs to the old telephone fix; post-reform work finds volatility changes but no return effect. No intraday study of the Shanghai benchmark fixes was found.

### Cited Findings
- **Gao, Han, Li & Zhou (J. Financial Economics 2018) [Peer-reviewed].** S&P 500 ETF 1993-2013: the first half-hour return, including the overnight return, predicts the last half-hour return. — [PDF](https://c.mql5.com/forextsd/forum/173/intraday_momentum_-_the_first_half-hour_return_predicts_the_last_half-hour_return.pdf)
- **Baltussen, Da, Lammers & Martens (J. Financial Economics 2021, 142:377-403) [Peer-reviewed].** Over 60 futures on equities, bonds, commodities and currencies, 1974-2020. The return from the previous close through most of the day predicts the last 30 minutes. They tie it to gamma-hedging demand and find it partly reverts over the next days. I could not retrieve gold-specific coefficients. — [EconPapers](https://econpapers.repec.org/RePEc:eee:jfinec:v:142:y:2021:i:1:p:377-403); [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=3760365)
- **Chinese gold and silver futures "night effect" (2025) [Peer-reviewed, abstract-level via search].** Before night trading, the daytime first half-hour predicted the last half-hour. After night trading launched, the night session's first half-hour became the dominant predictor and the day-session first half-hour lost its predictive power. — [ScienceDirect](https://www.sciencedirect.com/science/article/abs/pii/S1044028325000110); [ResearchGate](https://www.researchgate.net/publication/388428082_The_night_effect_of_intraday_trading_Evidence_from_Chinese_gold_and_silver_futures_markets)
- **Related commodity evidence [Peer-reviewed, abstract-level].**
  - Crude oil shows first-half-hour predictability, but the predictive half-hour is not always the first one; it varies by market. — [Wen et al. (ResearchGate)](https://www.researchgate.net/publication/339877949_Intraday_momentum_and_return_predictability_Evidence_from_the_crude_oil_market)
  - Coffee 'C' futures (2026): intraday momentum is time-varying and appears mainly in periods of elevated volatility. — [J. Commodity Markets 2026](https://ideas.repec.org/a/eee/jocoma/v41y2026ics2405851325000819.html)
- **Overnight vs intraday returns [Peer-reviewed].**
  - Blose & Gondhalekar (Applied Economics Letters 2014; COMEX front month 1985-2012): overnight returns were significantly positive and day returns significantly negative. — [EconPapers](https://econpapers.repec.org/RePEc:taf:apeclt:v:21:y:2014:i:18:p:1269-1272)
  - Blose, Gondhalekar & Kort (J. Economics & Finance 2018) found the same pattern in London Fix spot, miners and gold funds. — [IDEAS](https://ideas.repec.org/a/spr/jecfin/v42y2018i3d10.1007_s12197-017-9403-0.html)
  - A summary says the asymmetry weakened substantially over time but persisted [secondary]. — [Scinapse](https://scinapse.io/papers/2735606157)
  - QuantifiedStrategies' GLD close-to-open test gave about +0.04% per night, probably untradable after costs. — [QuantifiedStrategies](https://quantifiedstrategies.substack.com/p/a-quantitative-look-at-the-gold-overnight)
- **Session drift, Dukascopy XAUUSD 2010-2026 [Practitioner-data].** Mean drift per session:
  - Asia (00-07 UTC): +0.0190%, 52.0% up sessions, p = 0.007.
  - London (07-12 UTC): -0.0120%, 49.1%, p = 0.067.
  - New York (12-17 UTC): -0.0033%, p = 0.75.
  - Rollover (22-24 UTC): +0.0202%, 54.8%, p < 0.001.
  - The authors warn that drifts of hundredths of a percent rarely survive costs. — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
- **2026 session split [Vendor/low, quantitative].**
  - Sessions: Asia = 09:00 Tokyo to the London open (02:00 or 03:00 S to 10:00 S); Europe = 08:00 London to 08:00 NY (10:00-15:00 S); US = 08:00-17:00 NY (15:00-24:00 S).
  - 2026 YTD: Asia +3.4%, Europe -0.9%, US -28.1%.
  - September to mid-November 2026: +2.7%, -2.5%, -12.2%.
  - US 2-year yields rose 67.7 bp in the NY morning vs -28.7 bp in Asia over the same span. — [Investing.com / FOREX.com, Scutt, 16 Nov 2026](https://www.investing.com/analysis/gold-outlook-asia-buys-the-dip-us-hammers-the-rip-200691610)
  - Another report: gold +12.9% in Asian hours vs -15% in North American hours in H1 2026 [via search summary]. — [FXStreet](https://www.fxstreet.com/news/a-strange-dichotomy-gold-up-on-the-year-in-asian-markets-down-big-in-the-west-202607131959)
- **LBMA Gold Price [Official].** Set at 10:30 and 15:00 London. IBA took over as administrator on 20 March 2015 and replaced the telephone fix with an electronic auction; it has been an FCA-regulated benchmark since 1 April 2015. — [ICE/IBA consultation paper](https://www.ice.com/publicdocs/futures/IBA_Gold_Consultation_Paper.pdf)
- **Pre-2015 fix anomalies (decayed regime) [Peer-reviewed / industry].**
  - Caminschi & Heaney (JFM 2014) found GC and GLD volume and volatility rising right after the PM fix began, consistent with information leakage. — [IDEAS](https://ideas.repec.org/a/wly/jfutmk/v34y2014i11p1003-1039.html)
  - Large PM-fix moves were downward at least two-thirds of the time in six of the years 2004-2013. — [LBMA Alchemist 73](https://www.lbma.org.uk/alchemist/issue-73/has-there-been-a-decade-of-london-pm-gold-fixing-manipulation)
- **Post-2015 [Working paper].** "Fixing the Fix for Silver and Gold": no meaningful change in returns after the 2015 change, structural shifts in volatility (still present after controlling for the downward trend in futures volatility), and changed price-digit clustering. — [BearWorks](https://bearworks.missouristate.edu/cgi/viewcontent.cgi?article=1565&context=articles-cob)
- **Shanghai [Official / industry].**
  - SGE day session runs 09:00-15:30 Beijing; night session 20:00-02:30. — [SGE](https://en.sge.com.cn/eng_trading_ProductsIntroduce)
  - The Shanghai Gold Benchmark is set by auction at 10:15 and 14:15 Beijing. — [Kitco](https://www.kitco.com/price/fixes/shanghai-benchmark)
  - An LBMA analysis found a modest but significant positive effect of the Shanghai premium on future gold price moves, at daily frequency. — [LBMA Alchemist 83](https://www.lbma.org.uk/alchemist/issue-83/links-between-the-chinese-and-international-gold-prices)

### Inferences
- Server-time locations (aligned periods):
  - LBMA AM 12:30 S and PM 17:00 S. The PM auction falls in the same H1 bar as the 10:00 ET US data.
  - SGE benchmark: 04:15 and 08:15 S in US winter; 05:15 and 09:15 S in US summer.
  - SGE night-session open (20:00 Beijing): 14:00 S in winter, 15:00 S in summer. Chinese night-session flow therefore overlaps the NY morning, which helps explain why 15:00-17:59 S is the peak.
- The intraday-momentum literature points to directional information set in the first liquid window after the overnight break persisting to the close. For 24-hour spot gold, the closest analogue is the NY morning (15:00-17:59 S). In this EA, breakouts confirmed on the 17:00 S bar (entry 18:00 S; 10:00-10:59 ET, after the data, equity open and PM auction) were the best cell (57.5% winners, PF 4.83, n=40). Breakouts on the 08:30-data bar (entry 16:00 S) had a lower win rate (36.5%) but positive expectancy. This is consistent with letting the first news reaction resolve before entering, but it is in-sample (see Q2 caution).
- The Asia-up/US-down asymmetry is a drift pattern, not a follow-through rule. It implies that with-trend longs entered in Asia had tailwind in 2025-2026, and shorts during US hours had tailwind in 2026's selloff.
  - In the EA (2022-2026), sells entered in Asia won 30.8% (n=26) vs 47.6-48.1% in London/NY. Buys in Asia won 39.7% (n=73) vs 43.2% in NY. — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)
  - A direction-by-session filter (for example, no shorts in Asia) is a weak, testable hypothesis.
- Decay flags: the PM-fix downward bias (2004-2013) should be treated as gone. The 1985-2012 overnight-positive effect weakened and then re-emerged in 2020-2026, plausibly with the larger Asian share of volume. It is regime-dependent and should not be treated as permanent.

### Gaps
- No COMEX-gold or XAUUSD first-half-hour momentum study was found, and Baltussen et al.'s gold coefficient was not retrieved (PDF not machine-readable here).
- No post-2015 study of directional price behaviour around the 10:30 or 15:00 LBMA auctions, and no intraday study of the SGE 10:15/14:15 fixes, was found.
- The 2021 paper "How do macroeconomic news surprises affect round-the-clock price discovery of gold?" was identified but its content was not retrieved. — [IDEAS](https://ideas.repec.org/a/eee/finana/v78y2021ics1057521921002209.html)

## Q4. The daily rollover/maintenance window (about 23:55-01:05 server time) and spread widening: why entries near it are poor

### Takeaway
Because the server clock is pinned to New York, the CME Globex daily halt (17:00-18:00 ET) is always 00:00-01:00 S, and MT5 spot gold quotes pause or thin around it. The hour before (23:00 S) is the quietest of the day (median H1 range 2.88 USD vs 5.10 overall). Spread is the largest share of the hourly range there (about 13-20% vs about 5% at the NY peak), quoted spreads can jump to dollars, and the reopen bar carries gap risk, especially on Monday. A breakout entered here pays the highest cost for the least follow-through and is charged swap immediately.

### Cited Findings
- **CME gold futures (GC) trade Sunday-Friday 18:00-17:00 ET (17:00-16:00 CT) on CME Globex, with a daily break starting at 17:00 ET [Official].** That is 00:00-01:00 S every day, and the Sunday open is Monday 01:00 S. — [CME fact card](https://www.cmegroup.com/trading/metals/files/fact-card-gold-futures-options.pdf)
- IG quotes spot metals 24 hours except 22:00-23:00 London time, from Sunday 23:00 to Friday 22:00 London. That is 00:00-01:00 S in aligned periods [Official, broker]. — [IG](https://www.ig.com/ae/help-and-support/articles/759966-what-are-ig-s-commodities-mt5-product-details)
- **Hour 00 S is thin [Practitioner-data].** Only 123 bars from 2020 to 2026, so most days have no 00:00 bar. Its median range is 4.12 but its mean 11.32, which the author attributes to occasional gaps. Hour 23 S is the quietest regular hour (median 2.88). The Monday 01:00 S bar has a median of 6.18 vs 2.76 on Tuesday, reflecting the weekend gap and reopen. — [MQL5 blog 780656](https://www.mql5.com/en/blogs/post/780656)
- **Spread as a share of the hourly range [Practitioner-data].** 21:00 UTC 19.8%, 22:00 UTC 13.2%, vs 4.7% at 13:00-14:00 UTC. 21:00 UTC is 23:00 S in US winter and 00:00 S in US summer. — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
- **Typical rollover spreads [Vendor/low, unsourced].** Spreads rise from a normal 15-20 cents to $2.00-5.00 in the daily clearing window, with an example of $0.15 normal vs $2.50 at rollover. News releases push spreads from 15 cents to over $1.50 for seconds. — [FXNX](https://fxnx.com/en/blog/xauusd-trading-hours-session-range-spread-cost-windows)
- **Swap timing [Official broker pages; Headway not verified].** Swaps are charged on positions held past the daily server close. Several MT5 brokers set the XAUUSD triple swap on Wednesday. — [Admirals](https://admiralmarkets.com/start-trading/contract-specifications/instrument/gold); [Blueberry](https://helpcenter.blueberrymarkets.com/en/articles/15222815-top-traded-products-standard-account); [FXNX swap guide](https://fxnx.com/en/blog/xauusd-swap-mt5-specification-read-your-nightly-cost)
- **EA backtest [Local in-sample].** Entries were allowed from 01:00 S, but none of the 342 trades from 2022 to 2026 entered at 01:00 S. Entries at 02:00 S (n=13) won 38.5% with PF 0.90. The median holding time was about 19 hours. — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)

### Inferences
- The absence of 01:00 S entries is most likely the 60-point spread cap blocking the post-reopen bar (inference; not verified in code or logs). The cap is doing the job of a time filter there. If the cap is ever loosened, an explicit start of 02:00 S (or 03:00 S) should replace it.
- Why entries near rollover are poor (mechanism):
  - The bid/ask jump can trigger the breakout itself; a quote-driven "breakout" on the 23:00 or 00:00 bar is noise.
  - Stops are cheapest to run in thin books.
  - The reopen gap can carry price straight through a fresh entry's stop.
  - An entry just before 00:00 S pays a full day's swap (triple on Wednesday at most brokers) for minutes of exposure.
- Because the median trade lasts about 19 hours, nearly every trade crosses one rollover anyway. The issue is the entry bar, not holding through rollover.

### Gaps
- Headway's exact XAUUSD session (daily break minutes, Sunday/Monday open, triple-swap day) was not verified. Check MT5 Symbol > Specification > Sessions/Swap.
- No measured Headway spread-by-hour series was found. The EA's spread logging, or `SYMBOL_SPREAD` sampled per hour in the tester with real ticks, could provide one.

## Q5. Day-of-week effects (Monday gap/reversal, Friday squaring, Wednesday triple swap) and US data days (NFP, CPI, FOMC)

### Takeaway
Weekday barely changes gold's hourly ranges (weekday medians within 3.8% of each other). Friday is the only weekday with a statistically robust positive drift (2006-2026), and in this EA Friday NY-hour entries were the strongest cell while Monday was the weakest day. US 08:30 ET releases (15:30 S), NFP above all, produce the fastest and largest gold moves and frequent reversals within two hours. FOMC statements land at 21:00 S. The EA's live news filter does not block the bar-open entry that follows an 08:30 ET release, and it is not active in backtests at all.

### Cited Findings
- **Weekday range medians, 2020-2026 [Practitioner-data].** Monday 5.21, Tuesday 5.02, Wednesday 5.04, Thursday 5.15, Friday 5.09 USD; the largest is 3.8% above the smallest. Hour-16 S median: Monday 8.87, Tuesday 10.17, Friday 10.86. The hottest weekday-hour cell is Thursday 15:00 S (10.94). — [MQL5 blog 780656](https://www.mql5.com/en/blogs/post/780656)
- **Weekday returns, Dukascopy 2006-2026, 22:00 UTC close [Practitioner-data].**
  - Friday: mean +0.138%, 57.1% up days, t = 3.80, p < 0.001. It survives Bonferroni correction and holds in both halves (+0.177% in 2006-2016, +0.099% in 2016-2026).
  - Monday: -0.023%, not significant. Wednesday: +0.063%, p = 0.067.
  - Most bullish cell: Friday x NY late (17-22 UTC = 19:00-00:00 S winter / 20:00-01:00 S summer), +0.052%, p < 0.001.
  - Most bearish cell: Monday x London, -0.024%, p = 0.17. — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
- **EA by weekday of entry [Local in-sample].**
  - Monday: n=51, 39.2% winners, PF 1.18.
  - Tuesday: n=69, 46.4%, PF 1.69.
  - Wednesday: n=68, 36.8%, PF 1.51.
  - Thursday: n=81, 38.3%, PF 1.17.
  - Friday: n=73, 47.9%, PF 2.34.
  - Friday entries 15:00-18:59 S: n=33, 60.6% winners, PF 3.68. Friday 01:00-14:59 S: n=40, 37.5%.
  - Entry hour 16 S (08:30-data bar) on Thursdays: n=17, 23.5% winners.
  - First-Friday-of-month entries (NFP proxy), all hours: n=27, 29.6% winners, -0.06R. — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)
- **Elder, Miao & Ramchander (J. Banking & Finance 2012; intraday 2002-2008) [Peer-reviewed].** Gold, silver and copper futures respond to US news surprises "swift[ly] and significant[ly]". The 08:30 ET announcements, especially nonfarm payrolls and durable goods, have the largest impact, and some effects are asymmetric. — [IDEAS](https://ideas.repec.org/a/eee/jbfina/v36y2012i1p51-65.html)
- Christie-David, Chaudhry & Koch (2000) found gold responds strongly to CPI and capacity-utilisation releases [Peer-reviewed, via search summary]. — [FGCU](https://scholarscommons.fgcu.edu/esploro/outputs/journalArticle/Do-macroeconomics-news-releases-affect-gold/99384088373606570)
- **NFP whipsaw examples [Anecdotal].**
  - January 2024: an immediate strong reaction whose early high did not hold; gold gave back $21.10 over the next two hours. — [Kitco](https://www.kitco.com/news/article/2024-01-05/stronger-expected-us-jobs-report-results-volatile-price-swing-gold)
  - July 2026: gold futures reversed morning losses after June payrolls missed. — [CME video](https://www.cmegroup.com/videos/2026/07/02/gold-futures-reversed-morning-losses-after-june-jobs-missed-7-2.html)
  - September 2026: a strong payrolls report sent spot gold from about $4,490 to an intraday low near $4,365. — [Kitco](https://www.kitco.com/news/article/2026-09-04/gold-silver-prices-slide-strong-payrolls-revive-fed-hike-trade-kitco-pm)
- **EA news-filter implementation [Local code].** `NewsActive()` returns `InpNewsFilter && !MQLInfoInteger(MQL_TESTER)` (line 549), so the filter is off in all backtests. The live block window is `now >= event - Before*60 && now <= event + After*60` (line 592), with defaults of 30 and 30 minutes. — [GoldTrendGuard.mq5](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/GoldTrendGuard.mq5)

### Inferences
- **How the live news filter interacts with bar-open entries (inference from the code):**
  - For an 08:30 ET release (15:30 S), the 15:00:0x entry is blocked (it is 30 minutes before).
  - The 16:00:0x entry is allowed, because it is just over 30 minutes after.
  - So the filter removes the pre-news entry but keeps the breakout created by the news bar itself, which is the whipsaw-prone one.
  - Two ways to test blocking it: (a) set After to 35-60 minutes for 08:30 releases, or (b) skip entries whose signal bar contained a high-impact event.
  - Either test needs a hard-coded event list, because the MT5 calendar is not available in the tester.
- For 10:00 ET releases (17:00 S) the 17:00:0x entry is blocked and the 18:00 S entry allowed. That 18:00 S entry was the best-performing entry hour in-sample, so blocking it would be counterproductive.
- FOMC: the statement is at 21:00 S and the press conference at 21:30 S. The current EndHour=22 allows 21:00 S entries. The live news filter blocks those on FOMC days, but backtests include them. Entry hour 21 S was poor in-sample (n=6). Ending entries at 21:00 S removes the issue on every day.
- Monday: the reopen gap and the weak Monday-London cell argue against early-Monday entries. The EA's Monday 01:00-09:59 S entries were flat (n=18, -0.03R). Effects are small, so a Monday filter is low priority.
- Friday: the evidence (positive Friday drift; the EA's best block is Friday 15:00-18:59 S) argues against cutting Friday entries before the current 19:00 S cut. The existing cut also protects against holding new trades into the weekend gap.
- Wednesday triple swap affects carry cost, not breakout follow-through. It matters only for trades held over Wednesday night (a few dollars per lot per night; Headway rates unverified).

### Gaps
- No gold-specific intraday study of breakout follow-through on CPI, NFP or FOMC days was found. The EA's calendar-day subsets (for example n=7 first-Friday 16:00 S entries) are too small.
- Headway's triple-swap day and XAUUSD swap rates were not verified.

## Q6. How US and UK daylight-saving mismatches (2-3 weeks in March, about 1 week in October/November) shift London-open hours on a GMT+2/+3 server

### Takeaway
Because Headway's clock is NY+7, every New York event sits at a fixed server time all year. London/European events sit at fixed server times except in the mismatch weeks, when the US is on daylight time and the UK is not, and they then occur one hour later on the server clock (London open 11:00 S instead of 10:00 S; LBMA PM 18:00 S instead of 17:00 S). Asian events (no DST) sit one hour later on the server clock for the whole US summer.

### Cited Findings
- **US rule:** daylight time starts at 02:00 on the second Sunday of March and ends at 02:00 on the first Sunday of November. In 2026 it ran from 8 March to 1 November. — [NIST](https://www.nist.gov/pml/time-and-frequency-division/popular-links/daylight-saving-time-dst)
- **UK rule:** clocks go forward at 01:00 on the last Sunday of March and back at 02:00 on the last Sunday of October. 2027 dates: 28 March and 31 October. — [GOV.UK](https://www.gov.uk/when-do-the-clocks-change)
- CME Globex hours are set in Chicago/New York time, so the daily halt stays at 00:00-01:00 S all year. — [CME fact card](https://www.cmegroup.com/trading/metals/files/fact-card-gold-futures-options.pdf)
- SGE (Beijing) and Tokyo do not use daylight saving; SGE sessions are fixed in Beijing time. — [SGE](https://en.sge.com.cn/eng_trading_ProductsIntroduce)

### Inferences
- **Mismatch windows** (computed from the rules above; the UK 2026 dates are rule-derived, not read from GOV.UK):
  - 2026: 8-28 March (3 weeks) and 25-31 October (1 week).
  - 2027: 14-27 March (2 weeks) and 31 October - 6 November (1 week).
- **Event map in server time** (aligned periods; mismatch weeks in brackets). Server = ET + 7; GMT = S - 2 in US winter, S - 3 in US summer.

| Event | Local time | Server time |
|---|---|---|
| CME Globex daily halt | 17:00-18:00 ET | 00:00-01:00 (all year) |
| Globex reopen / Sunday open | 18:00 ET | 01:00 (Monday 01:00 for the Sunday open) |
| Tokyo open | 09:00 JST | 02:00 US winter / 03:00 US summer |
| SGE day session | 09:00-15:30 Beijing | 03:00-09:30 winter / 04:00-10:30 summer |
| Shanghai benchmark AM / PM | 10:15 / 14:15 Beijing | 04:15 / 08:15 winter; 05:15 / 09:15 summer |
| Frankfurt / EU open | 08:00 CET | 09:00 [10:00] |
| London open | 08:00 London | 10:00 [11:00] |
| LBMA Gold Price AM | 10:30 London | 12:30 [13:30] |
| SGE night session | 20:00-02:30 Beijing | 14:00-20:30 winter / 15:00-21:30 summer |
| COMEX "NY open" (former pit open) | 08:20 ET | 15:20 |
| US data (NFP, CPI, PPI, retail sales, claims, GDP) | 08:30 ET | 15:30 |
| US equities open | 09:30 ET | 16:30 |
| US 10:00 data (ISM, JOLTS, UMich...) | 10:00 ET | 17:00 |
| LBMA Gold Price PM | 15:00 London | 17:00 [18:00] |
| Former COMEX pit close / settlement area | about 13:30 ET | about 20:30 (unverified, see Gaps) |
| FOMC statement / press conference | 14:00 / 14:30 ET | 21:00 / 21:30 |

- Consequences for fixed server-hour filters:
  - A window keyed to the London open (for example "from 10:00 S") starts one hour before London in the mismatch weeks. That is about 4 weeks a year, which is low impact for an H1 EA.
  - Asian windows shift by one hour between US winter and summer, so a fixed "05:00-08:59 S" block covers 11:00-14:59 Beijing in winter but 10:00-13:59 Beijing in summer.
  - Backtest hour statistics mix both regimes, which smears Asian features across adjacent server hours.
- Defining filters in NY time (server hour minus 7) keeps the NY anchors exact. Adding a one-hour London offset during the mismatch weeks is optional refinement.
- To confirm that Headway follows the US switch rather than the EU switch, check that the 08:30 ET release prints at 15:30 S during 9-27 March.

### Gaps
- Headway's actual switch dates were not verified from broker documentation.
- The exact COMEX daily settlement window (about 13:30 ET) was not confirmed from a CME source in this research.

## Q7. Concrete recommendations: which server-time windows to test as entry filters, with rationale

### Takeaway
Test, in order: (1) block the late-Asia lull, entry hours 05:00-08:59 S; (2) end entries at 21:00 S instead of 22:00; (3) a core window of 09:00-20:59 S (or 02:00-04:59 plus 09:00-20:59 S); (4) the stricter 12:00-20:59 S as an upper bound. In the EA's 2022-2026 trades these raise win rate from 41.8% to about 44-46% and PF from 1.58 to 1.73-2.10, with similar or higher total R. All of them, however, would have cut profits in the Asia-led 2025-2026 regime, so they must pass a split-period test before adoption.

### Cited Findings
- **Candidate windows on the EA's 2022-2026 trades [Local in-sample].** Simple subtraction of trades from one backtest (342 trades); this ignores path dependency.

| Entry window (S) | ET equivalent | n | Win % | Avg R | PF | Total R |
|---|---|---|---|---|---|---|
| Current 01-22 | 18:00-15:00 | 342 | 41.8 | 0.208 | 1.58 | 71.3 |
| Exclude 05:00-08:59 | excludes 22:00-01:59 | 299 | 43.8 | 0.264 | 1.73 | 78.9 |
| Exclude 05-08 and 21+ | | 293 | 44.4 | 0.276 | 1.77 | 80.9 |
| 02-04 + 09-20 (same trades as above) | | 293 | 44.4 | 0.276 | 1.77 | 80.9 |
| 09:00-20:59 | 02:00-13:59 | 254 | 44.5 | 0.305 | 1.83 | 77.6 |
| 10:00-20:59 | 03:00-13:59 | 237 | 44.3 | 0.328 | 1.89 | 77.7 |
| 12:00-20:59 | 05:00-13:59 | 203 | 46.3 | 0.385 | 2.10 | 78.2 |
| 15:00-20:59 | 08:00-13:59 | 167 | 44.9 | 0.335 | 2.01 | 56.0 |

  — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)
- **Split-period check [Local in-sample].**
  - Excluding 05-08 S changes total R by +12.2R in 2022-2024 (PF 1.21 to 1.38) and by -4.5R in 2025-2026 (PF 2.57 to 2.80; win rate 54.0% to 55.4%).
  - A 09-20 S window changes total R by +19.2R in 2022-2024 (PF 1.21 to 1.52) and by -12.8R in 2025-2026 (PF 2.57 to 2.84).
  - Late-Asia lull (05-08 S) by year: 2022 0/9 winners; 2023 0/3; 2024 2/10 (-5.8R); 2025 6/14 (-1.4R); 2026 4/7 (+5.9R). — [VAL_A_full.htm](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/validation/VAL_A_full.htm)
- **Supporting external evidence:**
  - Lowest ranges at 23, 01-02 and 06-07 S, peak at 15-17 S. — [MQL5 780656](https://www.mql5.com/en/blogs/post/780656)
  - Highest cost-to-range at rollover and in the Asian hours. — [EVTradeLabs](https://evtradelabs.com/blog/xauusd-seasonality-day-month-session)
  - NY futures lead price discovery. — [Hauptfleisch et al.](https://econpapers.repec.org/RePEc:wly:jfutmk:v:36:y:2016:i:6:p:564-586)
  - The 08:30 ET news impact is largest. — [Elder et al.](https://ideas.repec.org/a/eee/jbfina/v36y2012i1p51-65.html)
  - Asia-hours gains dominated 2020-2026. — [TradingView](https://www.tradingview.com/chart/GC1!/Of97JHNW-Since-2020-Almost-All-of-Gold-s-Gains-Came-While-New-York-Was-A/); [Investing.com/FOREX.com](https://www.investing.com/analysis/gold-outlook-asia-buys-the-dip-us-hammers-the-rip-200691610)
- The existing Lab EA already records entry `hour` and `dow` with each trade's R multiple, so these filters can be evaluated on larger samples and across parameter variants without changing the production EA. — [GoldTrendGuardLab.mq5](file:///C:/Users/you/Desktop/XAUUSD/GoldTrendGuard/lab/GoldTrendGuardLab.mq5)

### Inferences
Each filter below gives the server-time window, then ET and London equivalents for aligned periods. Entry hour h means the breakout bar was h-1.

1. **F1: skip the late-Asia lull. Block entries 05:00-08:59 S** (22:00-01:59 ET; 03:00-06:59 London; roughly 10:00-14:59 Beijing).
   - Rationale: the quietest non-rollover hours (06-07 S), the gap between the Shanghai morning and the London open, and high cost-to-range. Mechanistically this is the least informed time to commit to a breakout.
   - Best risk/reward of the candidates: it keeps the Tokyo/Shanghai-open entries (02-04 S) that worked in 2025-2026.
   - In-sample: win rate +2.0 points, PF 1.58 to 1.73, +7.6R.
2. **F2: end entries at 21:00 S instead of 22:00 S** (no new entries from 14:00 ET / 19:00 London).
   - Rationale: post-settlement thinning (ranges 4.0 S-hour median and falling), the FOMC minute at 21:00 S, and approaching rollover.
   - Tiny in-sample cost: 6 trades at 16.7% winners, -2.0R. It is mechanism-led, not data-led.
3. **F3: core window 09:00-20:59 S** (02:00-13:59 ET; 07:00-18:59 London). This is the user's "09:00-20:00" idea.
   - It removes all Asian and late-NY entries.
   - In-sample: 41.8% to 44.5% winners, PF 1.58 to 1.83, avg R +47%, total R +6.3, with 26% fewer trades.
   - Most regime-sensitive option: it lost 12.8R in 2025-2026. Prefer F1+F2 (equivalently 02-04 + 09-20) unless split-period tests favour F3.
4. **F4 (upper bound / overfit check): 12:00-20:59 S** (05:00-13:59 ET; from the LBMA AM auction to the COMEX settlement).
   - Highest in-sample win rate (46.3%) and PF (2.10). It drops the London-open bars (entry 10-11 S: 34 trades at 32% winners but near-zero R).
   - Treat it as an upper bound; it is the most likely to be overfit.
5. **F5 (news-bar rule, live-only unless a calendar is hard-coded):** on high-impact 08:30 ET days (NFP, CPI, PPI, retail sales), skip the 16:00 S entry, or raise `InpNewsAfter` to 35-60 minutes.
   - Rationale: the fastest moves and frequent reversals within two hours.
   - Evidence in this EA is thin, and the hour-16 cell is positive on average, so this needs testing, not adoption.
   - Do not block the 18:00 S entry after the 10:00 ET / LBMA-PM bar; it was the best entry hour.
6. **F6 (optional direction x session hypothesis):** no shorts at 01:00-09:59 S (in-sample 30.8% winners, n=26). Weak evidence, so low priority.
7. **Keep as is:**
   - The Friday 19:00 S cut: Friday 15-18 S is the best block.
   - The spread cap: it already suppresses 01:00 S entries.
   - Do not add Monday or Wednesday filters; effects are small.
8. **Alternative to fixed hours (more regime-robust; inference):** require the breakout bar's range or tick volume to be at least about 1.0-1.2x the median for that server hour (computed from trailing data, for example the last 60 days).
   - Rationale: it targets the actual mechanism, which is lack of participation. It would have allowed the high-participation Asian breakouts of 2025-2026 while filtering quiet-hour breakouts in 2022-2024.
9. **Test protocol:**
   - (a) Implement as `InpSkipHourFrom` / `InpSkipHourTo` plus the existing `InpEndHour`.
   - (b) Run 2022-2024 and 2025-2026 separately, plus the existing anchored walk-forward.
   - (c) Adopt a filter only if it improves or holds PF and average R in both sub-periods without cutting total R by more than its share of removed trades' R.
   - (d) Report win rate, average R, PF, total R, max drawdown and trade count.
   - (e) Also measure follow-through directly: the share of trades that reach +1R before -1R, by entry hour, from the Lab EA log.
   - (f) Expect the realised effect to differ from the subtraction tables, because blocked breakouts can re-trigger at a later bar.
   - (g) Treat any single-hour result with |z| < 2.5 as noise; 20 hours tested means about one false positive at 5%.

### Gaps
- All EA numbers are from one in-sample run on 2022-2026 (342 trades), a period dominated by a gold bull market and a sharp 2026 selloff. No pre-2022 trades were analysed; earlier independent work found many gold breakouts lost in 2016-2021. — [MQL5 777404](https://www.mql5.com/en/blogs/post/777404)
- The news-filter effect cannot be measured in the current tester setup (filter disabled under `MQL_TESTER`).
- No external study validates specific server-hour windows for XAUUSD H1 Donchian breakouts. The recommendations combine mechanism (participation, cost, news timing) with this EA's in-sample pattern and must be confirmed by out-of-sample tests.
