# Combining Trend-Following with a Low-Correlation Second Strategy on Gold (XAUUSD)

Research date: 2026-12-01. Research scope: 15 tool calls (searches and fetches). Several primary sources (Harvey et al. PDF at duke.edu, Price Action Lab blog) could not be fetched, so some findings rely on search-result summaries. Evidence quality is marked for each finding: [A] = primary research or the author's own words, read in full; [B] = primary source seen only via search summary, or a re-implementation by a third party; [C] = vendor, marketing or forum material.

## Q1. Evidence that trend + mean-reversion ensembles improve Sharpe/MAR and reduce flat years

### Takeaway
The diversification argument is sound, and practitioners report it: trend and mean reversion have low or negative return correlation, so a blend raises Sharpe. However, the best-known "fast mean reversion" evidence for futures (Carver, AFTS 2023) was later retracted by its author because of a backtest bug. A mean-reversion sleeve on gold has to earn its place out of sample after costs. It cannot be assumed.

### Cited Findings
- Carver says a simple mean-reversion rule is "not the world's greatest standalone signal" but shows promise when added to trend following because of its negative correlation with trend [B] — [qoppac 2023 index](https://qoppac.blogspot.com/2023/)
- Carver (Feb 2023) argues that fast mean-reversion strategies (Part 4 of *Advanced Futures Trading Strategies*, AFTS) are highly diversifying relative to medium and slow trend following [B] — [qoppac Feb 2023](https://qoppac.blogspot.com/2023/02/)
- **Key retraction [A]:** In March 2025 Carver wrote that the AFTS mean-reversion strategies (about 1-week horizon) had reported a backtested Sharpe above 2. After he fixed a forward-fill bug they show "basically no statistically significant return at all." — [qoppac, Very slow mean reversion (Mar 2025)](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- Same post [A]: absolute 3-year mean reversion had an overall Sharpe of -0.48 (median per instrument -0.06). Relative-value mean reversion (AFTS strategy 22) has a standalone Sharpe of about 0 but positive alpha, and it improves the combined Sharpe when added to trend and carry — [qoppac Mar 2025](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- Same post, Carver's summary by speed [A]: mean reversion works at horizons over 2 years and at 2–30 minutes (best at 4–8 minutes). Trend works from about 1 hour to 2 years, with the best Sharpe at about 3 weeks to 3 months. Costs make horizons of a few hours to several days largely unattractive for most futures traders — [qoppac Mar 2025](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- A commenter on that post reports a commodity signal with Sharpe of about 0.25 and "0 correlation with trend" [C, anecdotal] — [qoppac Mar 2025 comments](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- In Carver's 2022–23 live futures account, mean reversion was one of only two rule groups that were decently profitable (with relative carry), while most other groups had small net losses [B] — [qoppac May 2023 performance](https://qoppac.blogspot.com/2023/05/trading-and-investing-performance-year.html)
- Carver's clustering of trading-rule P&L splits cleanly into "convergent" (mean reversion, skew, carry) and "divergent" (trend) at N=2 clusters [A, no numeric correlations given] — [qoppac Clustering trading rule p&l](https://qoppac.blogspot.com/2023/05/clustering-trading-rule-p.html)
- A QuantConnect re-implementation of AFTS reports that a 40% convergent / 60% divergent weighting gave the highest Sharpe. It is not reviewed or endorsed by Carver [B] — [QuantConnect forum 16001](https://quantconnect.com/forum/discussion/16001)
- Price Action Lab reports that trend (Sharpe 0.65) and mean reversion (Sharpe 0.65) at equal allocation gave an ensemble Sharpe of 0.91, "due to a low correlation of returns" [B, snippet only; page not fetchable] — [Price Action Lab](https://priceactionlab.com/Blog/?p=67828)
- Price Action Lab also cautions that the divergent/convergent split breaks down: the same trend strategy behaves as both in simple up-and-down cycles [B] — [Price Action Lab](https://priceactionlab.com/Blog/?p=66549)
- Quantified Strategies' combined trend + mean-reversion system on QQQ reports 14.8% CAGR and 28% max drawdown, with 0.03% per-trade costs and 75% time in market. Component stats, correlation and test period are not disclosed (paywalled) [C] — [Quantified Strategies](https://quantifiedstrategies.substack.com/p/trend-following-and-mean-reversion)
- Cesar Alvarez (ex-Connors Research) blends mean reversion, breakout, momentum and volatility styles to avoid correlation, rotates strategies systematically, and reportedly found mean reversion works best without stops. No drawdown figures are published in the sources found [B] — [Algorithmic Advantage ep. 045](https://thealgorithmicadvantage.substack.com/p/episode-045-cesar-alvarez-a-novel)
- Top Traders Unplugged SI335 (Carver) is titled "Trend Following or Mean Reversion: What Works Best When?". The content was not reviewed [C] — [Metacast SI335](https://metacast.app/podcast/top-traders-unplugged/r2USbk07/si335-trend-following-or-mean-reversion-what-works-best-when-ft-rob-carver/oegx3MFU)
- AQR (Hurst, Ooi, Pedersen, "A Century of Evidence on Trend-Following Investing") reports a diversified time-series momentum strategy since 1880 that was "consistently profitable" over 110 years and performed well in 8 of the 10 largest 60/40 crisis drawdowns. A secondary summary mentions drawdowns of up to about 25%. This is multi-asset, not gold-only [B] — [AQR](https://www.aqr.com/insights/research/journal-article/a-century-of-evidence-on-trend-following-investing); [Alpha Architect summary](https://alphaarchitect.com/time-series-momentum-aka-trend-following-the-historical-evidence/)

### Inferences
- Standard portfolio arithmetic: two sub-strategies with equal Sharpe S, equal risk and correlation ρ have a combined Sharpe of S·√(2/(1+ρ)). At ρ = 0 the gain is ×1.41, at ρ = -0.2 it is ×1.58 and at ρ = 0.3 it is ×1.24. The Price Action Lab figure (0.65 → 0.91, ×1.40) implies ρ ≈ 0. The gain shrinks quickly if the second sleeve's Sharpe is lower than the first. Adding a Sharpe-0.2 sleeve to a Sharpe-0.6 trend sleeve only helps meaningfully if ρ is clearly below about 0.3 and the weight is risk-based, not equal-capital.
- Fewer flat years: when two sleeves of similar Sharpe are blended at ρ ≈ 0, the annual Sharpe rises about 40%. With a trend sleeve at annual Sharpe 0.6, the normal-approximation probability of a positive year moves from about 73% to about 80% (Φ(0.6)=0.73 vs Φ(0.85)=0.80). This is a derived estimate, not an empirical gold result.
- For an H1 gold EA, Carver's cost analysis matters. Holding periods of "a few hours to several days" are where he finds mean reversion unattractive after costs. That is exactly where a typical H1 RSI/Bollinger fade sits, so the XAUUSD spread and commission must be modeled realistically.

### Gaps
- No published, cost-inclusive, out-of-sample study was found that combines trend and mean reversion on **gold alone** and reports MAR or the percentage of profitable years.
- Clenow's and Kaufman's specific views on combining trend with mean reversion were not found in this search budget. Kaufman's *Trading Systems and Methods* is the likely place to look.
- No Robot Wealth article on this exact combination was found.

## Q2. Volatility targeting / ATR position sizing: effects on drawdown and return for gold

### Takeaway
For commodities, volatility targeting mainly cuts tail risk and stabilizes drawdowns. It does little for Sharpe. Its main value in a two-sleeve EA is to make the sleeves risk-comparable (inverse-vol / ATR sizing), so the blend's diversification benefit is actually realized.

### Cited Findings
- Harvey et al. (2018, *JPM*, "The Impact of Volatility Targeting"): for commodities, volatility scaling has a negligible effect on realized Sharpe ratios but reduces the likelihood of extreme returns. Gains are large for equities and credit [B, via search summary; PDF not fetchable] — [Harvey et al. PDF](https://people.duke.edu/~charvey/Research/Published_Papers/P135_The_impact_of.pdf); [Alpha Architect](https://alphaarchitect.com/?p=47376)
- Moreira & Muir (NBER 2016): volatility-managed factor portfolios raise Sharpe by 50–100% for equity factors. This is not commodity evidence [B] — [NBER w22208](https://www.nber.org/papers/w22208.pdf)
- Devanathan, Tzikas & Boyd (Stanford manuscript, 2026): in a 50/30/20 stock/bond/gold portfolio, simple volatility control improved all risk-adjusted and drawdown metrics over 2006–2026. It is a portfolio result, not gold-only, and a preprint [B] — [Stanford Boyd](https://web.stanford.edu/~boyd/papers/stock_bond_gold_portfolios.html)
- PIMCO: since 2010, managed-volatility strategies lagged static indexes except for U.S. managed volatility. A caution that vol-targeting is not a free lunch [B] — [PIMCO](https://pimco.com/be/en/documents/a273450b-0f08-40c5-86ad-b8f019ce7f64)
- FXEmpire claims inverse 30-day realized-vol sizing for gold improves before-cost risk-adjusted returns [C, no data shown] — [FXEmpire](https://www.fxempire.com/education/article/how-to-trade-precious-metals-1520091)
- An arXiv paper on gold futures (2015–2025) uses vol-targeted, Kelly-style sizing and reports a net Sharpe of 2.88 with a 0.52% max drawdown at a 15% vol target. This is implausibly good for a directional gold strategy and is treated with heavy skepticism [B, red-flag] — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)

### Inferences
- Gold's realized volatility varies by regime (low in 2017–2019, high in 2020 and 2024–2026). Fixed-lot sizing therefore over-weights the high-vol years in the equity curve. ATR- or vol-based sizing (risk a fixed % of equity per trade, with the stop distance as a multiple of ATR) equalizes the risk taken each year. It should mostly reduce worst-year drawdown, not raise CAGR/MaxDD much, which is consistent with Harvey et al. for commodities.
- An EA that already sizes from stop distance and percent risk (fixed fractional with ATR stops) is already doing per-trade vol normalization. A further portfolio-level vol target adds little on a single market.

### Gaps
- No gold-only, cost-inclusive study of vol-targeting's effect on MaxDD was found. The commodity result is from Harvey et al. and was seen only via summary.

## Q3. Typical correlation between trend and short-term mean-reversion returns (commodities/gold)

### Takeaway
Qualitatively, the correlation is near zero to negative (Carver: "negative correlation"; Price Action Lab: "low"; a practitioner commodity signal at ~0). No reliable published gold-specific number was found. The user should measure it directly from their own sleeve daily P&L.

### Cited Findings
- Carver describes mean-reversion returns as negatively correlated with trend [B] — [qoppac 2023](https://qoppac.blogspot.com/2023/)
- Carver's rule clustering cleanly separates convergent (mean reversion) from divergent (trend) P&L [A] — [qoppac clustering](https://qoppac.blogspot.com/2023/05/clustering-trading-rule-p.html)
- A commenter's commodity signal had about 0 correlation with trend [C] — [qoppac Mar 2025](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- Academic work ("Black was right") finds price-return autocorrelation changes sign around 2 years: trend dominates below that, reversion above [B] — [arXiv 1711.04717](https://ar5iv.labs.arxiv.org/html/1711.04717)
- An MQL5 practitioner post states the qualitative mechanism: breakout systems "bleed in ranges" while band/mean-reversion systems earn in ranges and get "steamrolled" by real trends [C] — [MQL5 blog](https://www.mql5.com/en/blogs/post/773030)

### Inferences
- The negative correlation is regime-driven, so it is not stable. In a persistent gold trend such as 2024–2026, mean-reversion shorts lose while trend wins. If the mean-reversion sleeve fades in both directions, it can be positively correlated with trend losses during choppy reversals. A common fix is to let mean reversion trade only in the direction of the higher-timeframe trend (buy dips in uptrends). That raises win rate but also raises correlation with trend, maybe to +0.2–0.4. The diversification gain then mostly comes from different timing, not opposite exposure.

### Gaps
- No published numeric correlation for trend vs short-term mean reversion on gold/XAUUSD was found.

## Q4. Pitfalls: overfitting two systems, combined drawdown, conflicting positions; how to run two sleeves in one MT5 EA

### Takeaway
The biggest risks are a mean-reversion sleeve whose edge is a backtest artifact (see Carver's own bug), overfitting with twice as many parameters, and sleeves that open at the same time and double exposure in the moments that matter. In MT5, two sleeves on one symbol need a **hedging** account (or a single net-position design), a separate magic number per sleeve, per-sleeve risk budgets, and an account-level risk cap and drawdown halt that apply to both sleeves.

### Cited Findings
- Backtest bugs can manufacture mean-reversion edges: Carver's Sharpe > 2 fell to non-significant after a forward-fill fix [A] — [qoppac Mar 2025](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- Trend-following parameters chosen to maximize simulated reward/risk inflate results ("cherry-picked signals") [B] — [arXiv 2504.10914](https://arxiv.org/html/2504.10914v8)
- An MQL5 author's out-of-sample check on a gold robot found its trend rules "did not survive" as repeatable rules on XAUUSD [C] — [MQL5 blog 781354](https://www.mql5.com/en/blogs/post/781354)
- On netting accounts MT5 merges all trades on a symbol into one position, so magic numbers do not separate strategies. On hedging accounts each position has its own ticket and magic, and opposite positions can coexist [B, consistent across broker/vendor sources] — [MQL5 blog: Hedging vs netting](https://www.mql5.com/en/blogs/post/774939); [MetaQuotes article 2299](https://www.mql5.com/en/articles/2299?print=); [EarnForex](https://earnforex.com/guides/hedging-accounts-in-metatrader-5)
- Filter positions by both symbol and magic number, or one module will modify another's trades [C] — [fxnx](https://fxnx.com/en/blog/mql5-magic-numbers-running-several-eas-one-account)
- MQL5 articles show multi-strategy EAs built as modules, each with its own magic number input (e.g. MagicNumber_A) [B] — [MQL5 article 15509](https://www.mql5.com/en/articles/15509); [MQL5 article 770](https://www.mql5.com/en/articles/770)
- An MQL5 article on combining two strategies uses an ADX regime switch: run the trend algorithm when trending and the flat algorithm otherwise [B] — [MQL5 article 2179](https://www.mql5.com/en/articles/2179)
- When strategies trade the same market and open together, total account exposure "may become significantly higher". One write-up uses a shared equity layer where a daily drawdown limit halts all strategies [C] — [MQL5 blog 775935](https://www.mql5.com/en/blogs/post/775935)
- A commercial XAUUSD multi-strategy EA gives each sub-strategy its own risk setting, magic number and one-position limit, so each can be tested separately in the Strategy Tester [C, marketing] — [Ninja Trinity XAU](https://www.mql5.com/ja/blogs/post/772854)
- Mean-reversion strategies perform well in calm markets but carry significant tail risk in crises [B] — [Harbourfront Quant](https://harbourfrontquant.substack.com/p/understanding-mean-reversion-to-enhance)

### Inferences (design guidance)
- **Magic numbers:** use base magic + sleeve id (for example 1101 trend, 1102 mean reversion). Every loop over positions, every breakeven/trailing routine, and every daily-trade counter filters by symbol and magic.
- **Account mode:** require a hedging account. Check this in OnInit with `ACCOUNT_MARGIN_MODE == ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`. Otherwise run in single-sleeve mode or compute one net target position.
- **Conflict policy:** pick one of three and test it in the Strategy Tester:
  - Allow opposite positions; they partially hedge, at extra spread and swap cost.
  - Block mean-reversion entries against an open trend position.
  - Only allow mean-reversion entries in the trend direction.
- **Max concurrent risk:** each sleeve risks R_i per trade. Add a portfolio cap of open risk ≤ R_trend + R_mr, or a lower cap such as 1.5× the single-sleeve risk. Keep the existing account-level equity drawdown halt (keyed by account login) covering both sleeves.
- **Allocation:** use inverse-volatility or "equal risk" weights between the sleeves (risk parity on sleeve-level daily P&L vol), not equal capital. A Carver-style prior is 60% risk to trend and 40% to the convergent sleeve, shrunk toward equal weights, and never optimized in-sample.
- **Validation:**
  - Fix the mean-reversion parameters on a training window.
  - Test the combined EA walk-forward.
  - Require the mean-reversion sleeve to be positive after costs on its own out of sample.
  - Report the sleeve-level correlation of daily or weekly P&L.
  - Limit the number of free parameters in the second sleeve to a few.

### Gaps
- No rigorous (non-vendor) MQL5 study quantifying how combined drawdown behaves when two gold sleeves overlap was found.

## Q5. Realistic return-over-drawdown (CAGR/MaxDD, MAR) for robust single-market gold systems

### Takeaway
No credible published benchmark for single-market gold MAR was found. Claims of very high Sharpe or near-zero drawdown in gold papers and vendor EAs fail basic plausibility checks. Diversified trend programs historically produce Sharpe of about 0.5–1 with drawdowns in the 20%+ range. A single market should be expected to do worse than diversified ones, so a long-run MAR of roughly 0.3–0.8 is a reasonable working expectation for a robust single-market gold system. This range is an inference, not a cited figure.

### Cited Findings
- AQR's century-long diversified trend portfolio was consistently profitable but had drawdowns of up to about 25% (secondary summary) [B] — [Alpha Architect](https://alphaarchitect.com/time-series-momentum-aka-trend-following-the-historical-evidence/)
- Carver: the median single-instrument Sharpe for his optimal-speed trend strategy is about 0.30 [A] — [qoppac Mar 2025](https://qoppac.blogspot.com/2025/03/very-slow-mean-reversion-and-some.html)
- The gold arXiv paper's Sharpe 2.88 / MaxDD 0.52% (2015–2025) is an outlier and should not be used as a benchmark [B] — [arXiv 2511.08571](https://arxiv.org/html/2511.08571v1)
- Gold had long trendless or bearish stretches (about 1980–2001; the 2013 selloff), so single-market drawdowns can be long [B] — [SentimenTrader](https://sentimentrader.com/blog/golds-rally-has-been-sharpe-too)
- A 2025 CTA-replication paper finds short-term trend sleeves beat classic multi-month breakouts on Sharpe and drawdown efficiency after costs (multi-asset, 2010–2025) [B] — [arXiv 2507.15876](https://arxiv.org/html/2507.15876v1)

### Inferences
- With a single-instrument Sharpe of about 0.3–0.5 and a 10–15% vol target, the expected CAGR is about 3–7%. Expected MaxDD over 10+ years is often 2–3× annual vol (about 20–40%), giving a MAR of about 0.15–0.35. MAR above 1 sustained over 10+ years on one market is rare and is usually a sign of overfitting or of a favorable sample (for example, gold's 2019–2026 bull run).
- Adding a genuinely uncorrelated sleeve with similar Sharpe could raise the combined Sharpe by about 1.3–1.4×. Because drawdown scales roughly with vol/Sharpe, MAR would rise by a similar or somewhat larger factor at constant vol. These are estimates, not observed results.

### Gaps
- No gold-specific, long-history, cost-inclusive MAR or percentage-of-profitable-years statistic was found, including AutumnGold CTA data (the figures were not visible).
- AQR's exact decade-by-decade results and Sharpe were not retrieved.
