# Realistic return/drawdown benchmarks for systematic gold trading, 2015-2026 (as of 2026-12-01)

Target being judged: $10,000 -> $22,000 (+120% total, about 6.8%/yr compounded over ~12 years) with max drawdown 15-20%. That works out to a MAR (CAGR / max DD) of about **0.34 (at 20% DD) to 0.45 (at 15% DD)**.

Source-quality labels used below: **[LIVE-INDEX]** = audited/real index of live funds; **[MARKET]** = actual price data; **[BACKTEST]** = simulated; **[VENDOR]** = seller marketing or blog, not independently verified.

## Q1. Verified long-track-record gold-focused systematic strategies (CTA indices, gold-only accounts, MQL5/myfxbook signals)

### Takeaway
I found no verified, public, gold-only systematic track record that spans 2015-2026. The nearest live benchmarks are diversified CTA/trend indices, which made roughly 5%/yr over the long run with drawdowns around 20%, a MAR of about 0.25. The longest gold-EA signals on MQL5 are under 2 years old. The user's target (MAR 0.34-0.45) is already **better than the institutional trend-following benchmark**.

### Cited Findings
- **[LIVE-INDEX]** The SG Trend Index (the 10 largest institutional trend-following CTAs, equal-weighted, inception 1 Jan 2000) had its second-largest drawdown since inception, **-20.4% from May 2024 to May 2025**. — [Cambridge Associates](https://publishedresearch.cambridgeassociates.com/?p=19140); index description at [Transtrend](https://transtrend.com/en/strategies/dtp/description-indices/)
- **[LIVE-INDEX, secondary]** Search-result snippets put the SG Trend Index's long-term CAGR at about **4.98%** with a max drawdown of about **20.6%**, and another source gives a historical max DD of about **-22.95%**. I could not open the primary newsletter, so treat these as approximate. — via search summary; see [Cambridge Associates](https://alumni.cambridgeassociates.com/news/1316922)
- **[LIVE-INDEX]** The SG CTA Index returned **+20.13% in 2022**, a record year. — [The Full FX](https://thefullfx.com/?p=3378). A third-party report gives an SG CTA peak-to-valley drawdown of **-16.29% (Apr 2024 to May 2025)** for the Jan 2020 to Nov 2025 window. — [Autumn Gold report](https://www.autumngold.com/includes_new/index_performance_history.php?id=113235) (column alignment ambiguous; verify)
- **[LIVE-INDEX]** The BarclayHedge Financial/Metals Traders Index returned **+1.72% in 2016**, **+3.05% in 2017** and **-3.20% in 2018**. Returns this small are typical of the metals/financial CTA sub-sector in sideways years. — [BarclayHedge Jan 2018 release](https://www.barclayhedge.com/pr_jan_11_2018-cta/); [Opalesque](https://www.opalesque.com/industry-updates/5206/barclay-cta-index-up-in-december.html); [Nasdaq special report](https://www.nasdaq.com/articles/special-report-2016-05-24). I found no 2019-2025 annual figures.
- **[LIVE, qualitative]** Man AHL: in 2025, gold was the **second-most profitable single-market year since 2013** for a traditional trend programme targeting 10% volatility (behind Italian bonds in 2014). Gold volatility, normally about 11% over the medium term, approached about 20% by end-2025. Trend following as a whole had one of its worst drawdowns around June 2025 and finished 2025 only modestly positive. — [Man Group, Views from the Floor (Jan 2026)](https://www.man.com/insights/views-from-the-floor-2026-27-jan)
- **[VENDOR/LIVE, short]** The longest gold-EA MQL5 signal surfaced was "YT GOLD EA": about **86 weeks, about +52% since 2024, 362 trades, 48% win rate**. Other gold signals were weeks to months old, and several were negative in 2026 (for example -20% and -19%). One showed a **27% max balance drawdown**, another **36.9%**. — [YT GOLD EA](https://www.mql5.com/en/signals/2329873); [Gold Trend X](https://mql5.com/en/signals/2248087); [signal 2372521](https://www.mql5.com/en/signals/2372521); [signal 2387828](https://www.mql5.com/en/signals/2387828); [JGP Gold EA](https://www.mql5.com/de/signals/2389339)
- **[VENDOR]** Survivorship warnings: failed EAs get delisted and relaunched under new names, and myfxbook accounts that "restart fresh" hide losing periods. One headline "+722%" record was only about +55% in absolute gain once deposits were counted. Myfxbook's "Track Record Verified" badge means the history was imported straight from the broker. — [dev.to: How to read a myfxbook record](https://dev.to/xauusdrobot/how-to-read-a-myfxbook-record-before-trusting-any-trading-ea-cc7); [MQL5 blog: gain vs drawdown](https://www.mql5.com/en/blogs/post/774361)

### Inferences
- The institutional benchmark is a MAR of about **0.25** (≈5% CAGR / ≈20% DD) for diversified, professionally run trend programs. Running a single market gives up diversification, so a gold-only system that hits MAR 0.34-0.45 over 12 years would be **at or above professional level**, not mediocre.
- The 2024-2026 gold-EA boom ran during gold's strongest trend in decades. Live records that start in 2024 or later say almost nothing about 2015-2023-type regimes.
- Year-to-year consistency for metals CTAs is poor. Flat or slightly negative years (2016-2018 at -3% to +3%) are normal, and gains cluster in trend years (2019-2020, 2024-2025).

### Gaps
- No gold-only CTA or managed-account index with a public 2015-2026 track record was found. BarclayHedge merges metals with financials, and the SG indices are diversified.
- No myfxbook or MQL5 gold account with 5+ years of verified live history was found in search. That is itself informative, but not proof that none exist.
- Full SG CTA, SG Trend and BarclayHedge Financial/Metals year-by-year 2015-2025 tables were not retrievable. The primary SG pages were not fetched.

## Q2. Buy-and-hold gold 2015-2026 by year, and its drawdowns

### Takeaway
Buy-and-hold gold turned about $10k into about $35k from end-2014 to end-2025 (≈12%/yr). Including 2026's loss so far, it is still about $30k+, or ≈10%/yr. Its drawdowns inside the window were about 19-22% (2015, 2020-22) and about 30% (Jan to Nov 2026). Its MAR over the window was therefore roughly 0.3-0.5, about the same as the user's target, but with almost all the return arriving in 2019-2020 and 2023-2025.

### Cited Findings
- **[MARKET]** Calendar-year gold returns (GLD-based, ChartRow): **2015 -10.7%, 2016 +8.0%, 2017 +12.8%, 2018 -1.9%, 2019 +17.9%, 2020 +24.8%, 2021 -4.1%, 2022 -0.8%, 2023 +12.7%, 2024 +26.7%, 2025 +63.7%**. — [ChartRow gold returns](https://chartrow.com/quote/gld/returns). Spot-based alternatives: 2016 +6.8%, 2023 +12.8%, 2024 +27.2% ([JM Bullion](https://www.jmbullion.com/charts/gold-price/10-year/)); 2020 +25.8%, 2021 -3.7%, 2022 +2.1%, 2025 +64.6% ([UpMyInterest](https://www.upmyinterest.com/gold/)).
- **[MARKET]** A second series (MQL5 blog author): 2020 +24.3%, 2021 -6.1%, 2022 +1.4%, 2023 +12.2%, 2024 +27.4%, 2025 +62.6%, **2026 (to 18 Nov) -13.6%**. — [MQL5 blog 781354](https://www.mql5.com/en/blogs/post/781354) (secondary source)
- **[MARKET]** 2025: gold rose about 65%, its best year since 1979, and broke US$4,000. — [Man Group](https://www.man.com/insights/views-from-the-floor-2026-27-jan)
- **[MARKET]** 2026: record high about **$5,595-5,608 around 29 Jan 2026**, then the sharpest one-day drop on 30 Jan, a fall of ≈19% by March, ≈28% below the record by late June (around $4,000, the weakest quarter in over a decade), and a one-year low of **$3,830.74 on 16 Nov 2026**. — [Kitco (WisdomTree)](https://www.kitco.com/news/article/2026-02-10/golds-most-extreme-drawdowns-signal-tactical-reassessments-not-durable); [Kitco analysis](https://www.kitco.com/opinion/2026-05-29/golds-volatile-quarter-record-highs-structural-support); [Advisor Perspectives](https://www.advisorperspectives.com/commentaries/2026/07/08/despite-correction-gold-remains-top-performing-assets); [Axios](https://www.axios.com/2026/06/25/gold-risk-tech-kevin-warsh); [Nation Thailand](https://www.nationthailand.com/business/trading-investment/40073583); ATH figure from [Trading Economics](https://tradingeconomics.com/commodity/gold?refid=refid)
- **[MARKET]** The 2020-2022 drawdown ran from the Aug 2020 high (~$2,051-2,075) to a low of **$1,618.20 on 28 Sep 2022** (LBMA), with an intraday low of $1,615 (WGC). That is **≈-22%**. — [LBMA Q3 2022](https://www.lbma.org.uk/articles/lbma-precious-metals-market-report-q3-2022); [WGC Sept 2022](https://www.gold.org/goldhub/research/gold-market-commentary-september-2022)
- **[MARKET]** Gold futures' largest drawdown was **-44.36%, bottoming 17 Dec 2015**. This was the 2011-2015 bear market, which began before the window. — [PortfoliosLab](https://portfolioslab.com/portfolio/jfc5aj2qksrv7oa9u2ck76a9)
- **[MARKET]** Long run: gold has returned about 9%/yr annualised since 1971. In years when US inflation was 2-5%, it averaged about 10%/yr (data to 31 Dec 2025). Gold's medium-term volatility is about 11%. — [World Gold Council](https://www.gold.org/goldhub/research/relevance-of-gold-as-a-strategic-asset/key-attributes-return); [Man Group](https://www.man.com/insights/views-from-the-floor-2026-27-jan)

### Inferences (my calculations from the ChartRow series)
- Chaining 2015-2025 gives 0.893 × 1.080 × 1.128 × 0.981 × 1.179 × 1.248 × 0.959 × 0.992 × 1.127 × 1.267 × 1.637 ≈ **3.49x (+249%)**, a CAGR of ≈**12.0%/yr** over 11 years. Adding 2026 at ≈-12% to -14% gives ≈3.0-3.1x over ~12 years, a CAGR of ≈**9.7-9.9%/yr**.
- Max drawdown inside the window: 2015 (the slide into the Dec 2015 low; size depends on the Jan 2015 peak, roughly 15-20%, not precisely sourced), 2020-22 ≈22%, and 2026 ≈31% ($5,595 → $3,831). A full-window buy-and-hold MAR is ≈9.8/31 ≈ **0.32**. Through end-2025 it was ≈12/22 ≈ **0.55**.
- Buy-and-hold was also very uneven. 2015-2018 was roughly flat to negative (cumulative ≈+6%), and 2021-2022 was ≈-5%. An EA promising "consistent" yearly gains must earn them in the flat years, which is exactly where trend systems struggle.
- So a target of +120% (6.8%/yr) **trails buy-and-hold gold** for this specific window. It is only attractive if the drawdown is clearly below buy-and-hold's ~22-31%, and it can be (15-20%).

### Gaps
- No authoritative month-end or daily series was retrieved to compute an exact 2015-2026 buy-and-hold max DD. The 2015 in-window drawdown and the end-2025 close are approximate.
- The exact 2026 YTD as of 1 Dec 2026 was not found. -13.6% to 18 Nov comes from a secondary source.

## Q3. Published backtests of robust gold strategies 2015-2026 (return/DD statistics)

### Takeaway
Credible, independent, gold-only backtests with full 2015-2026 statistics are scarce. What exists points to modest CAGRs (≈6% for simple timing rules versus ≈10% for buy-and-hold) and drawdowns of 20-30% in bad regimes such as 2020. Vendor EA backtests with very high returns or drawdowns under 5% should be read as red flags.

### Cited Findings
- **[BACKTEST, reputable blog]** Quantified Strategies' "A Gold Strategy" goes long GLD only when both GLD's and IEF's 12-month total returns are positive, otherwise it holds cash. It returned **≈6% annualised versus ≈10% for buy-and-hold** since GLD's inception (2004), and underperformed in the gold bull market. The drawdown figure was not visible (page not fetchable). — [Quantified Strategies](https://quantifiedstrategies.substack.com/p/a-gold-strategy)
- **[BACKTEST]** Quantified Strategies' multi-asset momentum (SPY/GLD/TLT/DBC, from 2004) had a max DD of -25%. It is not gold-only. — [Quantified Strategies](https://quantifiedstrategies.substack.com/p/a-rules-based-momentum-strategy)
- **[BACKTEST, preprint, suspect]** "Forecast-to-Fill" gold futures 2015-2025 reports Sharpe 2.88, ≈43% CAGR at a 15% vol target, and **max DD 0.52%**. A 0.52% max DD at 15% vol is not plausible, so this is an example of a "too good" backtest. It is a single-author arXiv preprint and was not fetched in full. — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)
- **[BACKTEST, VENDOR]** Golden Sniper XAU v3.0 (MT5 real ticks, $600 start). Out-of-sample 2020-2023: PF 1.29, **relative DD 30.4%** (2020), and 2023 was a losing year (PF 0.91). In-sample 2024-2026: PF 2.7-6.0 with 11-20% DD. The author also found ICT/SMC and opening-range-breakout variants had no stable edge on gold (−0.10R to −0.22R per trade). — [MQL5 blog 781354, 19 Nov 2026](https://www.mql5.com/en/blogs/post/781354)
- **[BACKTEST, VENDOR]** A test of 43 paid MQL5 gold EAs (Jan 2015 to Jul 2026, M15, 1-minute OHLC, $10k, 1:500, default inputs, spreads not stated). **19% "blew up"** (equity DD 60-102%). 40% were rated "excellent" (PF >2, DD <15%), 26% were profitable with DD <40%. Price did not predict performance, and the most expensive ($1,999) had a 99% DD. The 1-minute OHLC model flatters thin-TP scalpers. — [MQL5 blog 773167, 26 Jul 2026](https://www.mql5.com/en/blogs/post/773167)
- **[BACKTEST, community]** A QuantConnect HMM SPY/GLD rotation had a max DD of **41% (2005-2025)** and 27.1% (2019-2025). — [QuantConnect forum](https://www.quantconnect.com/forum/discussion/20417/drawdown-regime-gold-hedge-using-hmm-to-rotate-between-spy-and-gld-20-year-backtest-results/)

### Inferences
- The "40% excellent" share in the 43-EA study almost certainly reflects a 1-minute OHLC model, no stated costs and defaults tuned on recent data. It is not evidence that 40% of gold EAs would deliver PF >2 live.
- Robust, honest gold backtests that include 2020-2023 tend to show at least one year with a 20-30% drawdown or a losing year. A 12-year backtest showing DD ≤15% and every year positive is unusual and should be stress-tested (real ticks, variable spread, commission, slippage, parameter perturbation, walk-forward).

### Gaps
- No independent (non-vendor, non-preprint) gold-only trend/breakout backtest covering 2015-2026 with CAGR, max DD and yearly returns was retrieved. The S&P Gold Futures Dual Trend index brochure returned 403.

## Q4. Is +120% over 12 years with ≤20% DD realistic for a single-market gold system? What ratios are excellent vs suspicious?

### Takeaway
Yes, it is realistic but demanding, and it is not suspicious. MAR 0.34-0.45 sits above the long-run institutional trend-following benchmark (~0.25) and close to gold buy-and-hold's MAR in this window (~0.3-0.55), at far lower drawdown. Industry rules of thumb call a Calmar/MAR above 1 acceptable, above 2 good and above 3 excellent, but those apply to 3-year windows. Over 10+ years with real stress periods, a sustained MAR above about 1 for a single market deserves scrutiny.

### Cited Findings
- Calmar uses 36 months of data, while MAR uses the full history since inception. MAR is therefore structurally lower over long windows because it captures the worst drawdown ever. — [RCM Alternatives](https://www.rcmalternatives.com/?p=2471); [Wikipedia](https://en.wikipedia.org/wiki/Calmar_ratio)
- Common thresholds: Calmar >1 acceptable, >2 good, >3 excellent; "for CTAs, >2.0 over a rolling three-year window is considered strong." The ratio can be "dominated by the absence of one bad episode," so use rolling windows. — [LuxAlgo](https://www.luxalgo.com/library/concept/calmar-ratio.md); [Quantt](https://www.quantt.co.uk/resources/calmar-ratio-explained); [CFI](https://corporatefinanceinstitute.com/resources/uncategorized/calmar-ratio/)
- Institutional long-run reality: SG Trend Index ≈5% CAGR with ≈20-23% max DD; SG CTA Index peak-to-valley drawdown -16.3% (2024-25). — see Q1 sources
- Red flags from MQL5/myfxbook analysis: short records, restarted accounts, headline gain versus absolute gain, high win rates hiding martingale/grid recovery, demo-only tracks, and backtests that skip older regimes. — [dev.to](https://dev.to/xauusdrobot/how-to-read-a-myfxbook-record-before-trusting-any-trading-ea-cc7); [MQL5 blog 773167](https://www.mql5.com/en/blogs/post/773167); [MQL5 blog 777045](https://www.mql5.com/en/blogs/post/777045)

### Inferences (benchmark scale, synthesised from the above; my judgement, not a published standard)
| Full-history MAR (12-yr, incl. 2020-22 and 2026) | Interpretation |
|---|---|
| < 0.2 | Weak; below diversified CTA benchmarks |
| 0.2-0.3 | Institutional trend-following level (SG Trend ≈0.25) |
| **0.34-0.45 (user's target)** | Good; comparable to gold buy-and-hold MAR but with lower DD |
| 0.5-1.0 | Excellent for one market over 12 years; verify with out-of-sample and cost stress |
| > 1.0 sustained, or DD < 5% with double-digit CAGR | Suspicious: likely overfit, optimistic tick modelling, hidden grid/martingale, or a too-short sample (cf. the 0.52% DD preprint and vendor PF 4-6 claims) |

- The target's weaknesses lie elsewhere than the headline ratio. (a) +120% is below buy-and-hold's ≈+200% for the same window, so the value case rests entirely on the lower drawdown. (b) Consistency: buy-and-hold and trend CTAs had flat or negative stretches in 2015-2018 and 2021-2022, so expect 2-4 flat or losing years out of 12 even for a good gold EA. (c) A ≤15% DD target is tight given gold's own 22-31% swings and the 2020 regime, where an honest out-of-sample gold EA hit a 30% DD.
- Leverage check: at about 11% gold volatility (≈20% in late 2025-2026), a 6.8% CAGR system with ≤20% DD implies a modest risk budget (roughly 0.5-1% risk per trade). Returns far above this with a similar DD would require more leverage or curve fitting.

### Gaps
- No academic paper was found that gives a "normal" MAR distribution for single-commodity systematic strategies. The threshold table above is my synthesis.
- Gold-specific Sharpe/MAR for professional single-market trend programs was not published (Man AHL gives only rankings).
