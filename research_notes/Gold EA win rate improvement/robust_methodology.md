# Overfitting-safe methodology for raising the win rate (precision) of the XAUUSD H1 Donchian-breakout EA with trade-feature filters (research notes, Nov 2026)

Baseline assumed throughout: ~340 trades 2022-2026 (~170 in-sample [IS] Jan 2022-Jun 2024, ~170 out-of-sample [OOS] Jul 2024-Nov 2026), win rate ~42%, profit factor (PF) ~1.6. Numbers tagged **[own calc]** were computed for these notes in Python/scipy, either from the closed-form formulas shown or from a 4,000-run Monte Carlo. They use an assumed trade distribution: losses -1R; wins lognormal with mean 2.21R and sd 1.5R. A mean win of 2.21R is what PF 1.6 at 42% wins implies. Re-run them on the EA's real trade list before relying on exact values. Evidence-quality tags: **[Academic]** peer-reviewed or academic working paper; **[Proponent]** research by the method's own promoters; **[Practitioner]** vendor or blog; **[Forum]**; **[Own calc]**.

## 1. Meta-labeling: how a secondary filter raises precision at the cost of recall, reported gains, sample sizes, and simple versions for ~170 trades

### Takeaway
Meta-labeling keeps the EA's existing Donchian + daily-trend logic as the "primary model", which decides the side of the trade. A secondary take/pass (or sizing) model is then trained only on the primary's trades. Kept trades have higher precision (win rate) and recall falls, because some winners get filtered out too. The documented gains come mostly from the method's proponents and are modest: one out-of-sample precision gain of +6 points on a trend-following rule, with no trade counts reported. No source gives a minimum sample size. For a realistic weak feature, the standard prediction-model sample-size criteria call for hundreds to thousands of trades. With ~170 training trades, only the simplest forms are defensible: one pre-registered threshold or tertile rule, or a heavily penalized logistic regression on at most 1-3 pre-chosen features, ideally used to tilt position size rather than as a hard veto.

### Cited Findings
- **Original recipe [Academic book, via Proponent summary].** In *Advances in Financial Machine Learning* (2018), the primary model sets the bet's side, and a secondary ML model learns when to act on it. That secondary model is a purely binary take-or-pass decision on each primary signal. The recipe has two steps: build a primary model with high recall even if its precision is low, then apply meta-labeling to the primary's positive predictions to correct that low precision. The secondary model filters false positives and does not generate new trades. Claimed benefits: it can sit on top of white-box or discretionary rules; it limits overfitting because ML only sizes and does not choose the side; it allows separate long and short models; and it focuses on sizing. The book also warns that high accuracy on small bets combined with low accuracy on large bets is ruinous. The summary page also says meta-labeling particularly helps when the goal is a higher F1 score — [Hudson & Thames, Meta Labeling (A Toy Example)](https://hudsonthames.org/meta-labeling-a-toy-example/)
- **Toy example has no numbers in the text [Proponent].** The same page's toy example uses non-financial data (MNIST digits 3 vs 5, a 90/10 train/validation split). Its precision, recall and F1 figures appear only in an image, and no sample size is given — [Hudson & Thames toy example](https://hudsonthames.org/meta-labeling-a-toy-example/)
- **Only financial application found with numbers [Proponent; WorldQuant University MSFE capstone by Singh & Joubert].** The test used E-mini S&P 500 futures, CUSUM-filtered events and triple-barrier labels. The meta-model was a random forest, tuned with grid-search CV and with the minority class upsampled.
  - Trend following (20/50 SMA crossover): validation precision rose from 0.37 to 0.42 and accuracy from 37% to 56%. Out-of-sample (Jan 2018-Jan 2019), precision rose from 0.48 to 0.54 and accuracy from 48% to 55%.
  - Mean reversion (Bollinger 1.5 sd): out-of-sample precision rose from 0.17 to 0.20 and accuracy from 17% to 63%.
  - Not reported: trade counts and recall, F1, Sharpe or drawdown figures (these are in images only). No bet sizing was applied, and thresholds were tuned by hand.
  - The authors caution that their primary models are weak, and that with a weak primary, meta-labeling mostly just reduces the downside.
  - Source: [Hudson & Thames, Does Meta-Labeling Add to Signal Efficacy?](https://hudsonthames.org/does-meta-labeling-add-to-signal-efficacy/)
- **The JFDS paper series [Proponent; abstract-level summaries only].**
  - Joubert (2022), *Theory and Framework*: describes meta-labeling as an ML layer on top of a primary strategy that can size positions, filter false positives, and improve Sharpe ratio and maximum drawdown. It decomposes the method into three components, tested in a controlled experiment.
  - Meyer, Joubert & Alfeus (2022), *Model Architectures*: proposes heterogeneous architectures and "inverse meta-labeling".
  - Meyer, Barziy & Joubert (2023), *Calibration and Position Sizing*: compares six sizing algorithms, including a new "sigmoid optimal position sizing". Fixed-function sizing methods improve significantly once probabilities are calibrated, while methods that fit their sizing function from training data gain no significant advantage.
  - Thumm, Barucca & Joubert (2022), *Ensemble Meta-Labeling*: finds ensembles most useful when the data have multiple regimes and are nonlinear.
  - The repository page gives no numeric results and does not say whether the data were synthetic or real.
  - Sources: [Hudson & Thames meta-labeling code repository](https://github.com/hudson-and-thames/meta-labeling). Bibliographic details: Joubert, JFDS 4(3):31-44 (Summer 2022); Meyer/Barziy/Joubert, JFDS 5(2):23-40 (Spring 2023), from a wiki mirror that also notes the DOIs were flagged as inactive in April 2025 — [Draft:Meta-Labeling (wiki mirror)](https://wikiless.lunar.icu/wiki/Draft:Meta-Labeling?lang=en)
- **Criticism [Forum].** F. Baldisserri argues that meta-labeling can help rule-based or discretionary primaries, but cannot improve an end-to-end ML primary trained on the same data. In his own grid search over using or not using a meta-model across several seeds, the meta-model widened the spread of results and lowered average Sharpe. Another user found that a meta-model on top of an ExtraTrees primary made results significantly worse. Further points from the thread:
  - M. Meyer notes the method suits high-recall primaries.
  - Primary and secondary models must be trained on strictly separate data, or the secondary becomes over-confident.
  - With symmetric payoffs, acting on low-confidence signals (around 0.2) implies negative expected value.
  - Source: [QuantConnect forum, Why Meta-Labeling Is Not a Silver Bullet](https://www.quantconnect.com/forum/discussion/14706/why-meta-labeling-is-not-a-silver-bullet/)
- **Sample-size criteria for a logistic secondary model [Academic, clinical-prediction literature].** Riley et al. (2019), Part II (binary outcomes), set the minimum sample size by three criteria: global shrinkage factor ≥0.9; a gap of ≤0.05 between apparent and optimism-adjusted Nagelkerke R²; and precise estimation of the overall outcome risk. Their worked examples needed between ≥4.8 and ≥23 events per parameter, and they advise against fixed rules of thumb — [Riley et al. 2019, Keele repository](https://keele-repository.worktribe.com/output/415204)
- **The "10 events per variable" rule [Academic].** It comes from Peduzzi et al. (1996). Vittinghoff & McCulloch (2007) found it may be too conservative, while other simulations found problems even above 10 EPV. van Smeden et al. (2016) concluded the evidence for EPV rules in logistic regression is weak — [One in ten rule (Wikipedia)](https://en.wikipedia.org/wiki/One_in_ten_rule); [Vittinghoff & McCulloch 2007 (PubMed)](https://pubmed.ncbi.nlm.nih.gov/17182981/); [van Smeden et al. 2016, BMC Med Res Methodol](https://bmcmedresmethodol.biomedcentral.com/track/pdf/10.1186/s12874-016-0267-3)

### Inferences
- **Mapping to the EA.** The primary model is the current entry logic, and its trade list is the universe. A filter can only remove trades.
  - Precision = win rate of the kept trades.
  - Recall = winners kept ÷ all baseline winners.
  - For a trend-follower, recall matters more than F1 suggests, because a few large winners carry the profit. Losing one 6R winner cancels the benefit of avoiding six 1R losers. Meta-labeling's F1 framing is therefore the wrong objective here. The objective should be expectancy × trade count, or risk-adjusted return.
- **Precision and recall example [own calc].** Of 170 trades, 71 win.
  - Keeping 113 trades at 47% gives ~53 winners: precision 0.47, recall 0.75.
  - Keeping 82 trades at 55% gives ~45 winners: precision 0.55, recall 0.63.
- **How much "signal" a filter represents [own calc].** The Cox-Snell R² of a binary or tertile filter, for a feature that leaves the overall win rate at 42%:
  - Worst tertile at 32% vs the rest at 47%: R²_CS ≈ 0.021.
  - Worst tertile at 26% vs the rest at 50%: R²_CS ≈ 0.053.
  - Halves at 29% vs 55% (needed to reach a 55% win rate): R²_CS ≈ 0.068.
- **Riley criterion (i) applied [own calc].** The formula is n ≥ p / ((S−1)·ln(1 − R²_CS/S)) with S = 0.9. It is reproduced from the paper's criterion (i); verify against Riley et al. before quoting.

  | Anticipated R²_CS | p = 1 predictor | p = 3 | p = 5 | p = 10 |
  |---|---|---|---|---|
  | 0.01 | 895 trades | 2,685 | 4,475 | 8,950 |
  | 0.02 | 445 | 1,335 | 2,225 | 4,450 |
  | 0.04 | 220 | 660 | 1,100 | 2,200 |
  | 0.08 | 107 | 322 | 537 | 1,074 |

  With ~170 IS trades, even a one-variable logistic model is under-powered unless the effect is strong (R²_CS ≳ 0.08). A 20-feature logistic regression or random forest on 170 trades would be badly overfit. Defensible options:
  - (a) A single pre-registered binary or tertile rule.
  - (b) Ridge or L2-penalized logistic regression on 1-3 pre-chosen features, with coefficients shrunk toward zero.
  - (c) Turning the score into a sizing tilt (for example, half size in the "bad" bucket) rather than skipping trades. This matches the AFML framing of meta-labeling as a sizing layer, and it reduces the cost of being wrong.
- **The EA already has a meta-filter.** The daily trend filter already plays that role over raw Donchian breakouts. Further filters operate on a pre-filtered set, so the remaining headroom is smaller.
- **Accuracy is a misleading metric.** In the capstone's mean-reversion case, accuracy jumped from 17% to 63% mostly because the meta-model said "pass" on most signals. Precision moved only from 0.17 to 0.20. Judge filters on precision, the expectancy of kept vs removed trades, and total R, never on accuracy.

### Gaps
- The JFDS papers' numerical results (Sharpe or drawdown improvements, data sets, sample sizes) could not be accessed: they are paywalled, and the repository and summaries give no numbers.
- No source states a minimum trade count for meta-labeling.
- No independent (non-proponent) replication of meta-labeling on FX, metals or breakout systems was found.
- It is unknown whether the capstone's results are net of transaction costs.

## 2. Multiple-testing control: Deflated Sharpe Ratio, Probability of Backtest Overfitting, White's Reality Check / Hansen SPA, Harvey-Liu-Zhu t ≥ 3; how to count trials and apply them to filter selection

### Takeaway
Every feature × bucket × direction × exit variant examined is a trial and must be counted, including the ones discarded. When 60 noise-only tertile filters are searched, the best one shows naive in-sample significance in 96% of simulations. The usable toolkit for a few hundred trades:
- a small pre-registered family of hypotheses;
- family-wise or false-discovery-rate correction (Holm or BHY), or HLZ-style |t| ≥ 3;
- a "best-of-search" bootstrap or permutation test with the unfiltered EA as the benchmark (White's Reality Check, Hansen SPA, Romano-Wolf StepM);
- PBO via CSCV over the P&L matrix of every variant tried.

The DSR is a useful sanity check that the selected variant's Sharpe exceeds what selection alone would produce. It barely discriminates between filters, though, because the baseline is already significantly positive. The question that matters is the increment over the baseline.

### Cited Findings
- **What the DSR corrects for [Academic].** The DSR (Bailey & López de Prado, Journal of Portfolio Management, 2014) corrects for two sources of inflated performance: selection bias under multiple testing, and non-normal returns. It is the Probabilistic Sharpe Ratio (PSR) evaluated against SR₀, the expected maximum Sharpe ratio across N independent unskilled trials. The paper's own code computes that expected maximum as √V[SRₙ] · ((1−γ)·Φ⁻¹(1−1/N) + γ·Φ⁻¹(1−1/(N·e))), with γ = 0.5772156649 (the Euler-Mascheroni constant). The PSR form, with Sharpe measured per observation over T observations, is PSR(SR*) = Φ((ŜR − SR*)·√(T−1) / √(1 − γ₃·ŜR + ((γ₄−1)/4)·ŜR²)), where γ₃ is skewness and γ₄ is non-excess kurtosis. The PDF's equations did not extract as text, so the PSR form above is the standard published one and should be checked against the paper — [Bailey & López de Prado, The Deflated Sharpe Ratio (PDF)](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf); [SSRN abstract](https://papers.ssrn.com/abstract=2460551)
- **The paper's worked example [Academic].** A strategist backtests treasury auction-seasonality variants and finds an annualized SR of 2.5 over 5 years of daily data (T = 1,250, non-annualized with 250 observations per year). After accounting for the number of trials, the trials' Sharpe variance and the non-normal returns, an investor would have only about 90% confidence that the true SR is above zero, which fails at 95%. With only 46 independent trials the DSR would have been 0.9505, and with normal returns up to 88 trials would have passed. The N, variance, skew and kurtosis values of the main case did not extract from the PDF — [DSR paper](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf)
- **Counting trials [Academic].** N must be the number of *independent* trials. Using M correlated trials overstates SR₀. The paper uses the average correlation between trials to interpolate between ρ→1 (N = 1) and ρ→0 (N = M). The interpolation is N̂ = ρ̂ + (1−ρ̂)·M; the exact typeset formula did not extract and is reconstructed here. The paper also says multiple-testing exercises should be planned in advance to avoid unnecessary trials, and that "Investment theory, not computational power, should motivate what experiments are worth conducting." It proposes an optimal-stopping (1/e) heuristic: sample roughly 37% of the theoretically justifiable configurations at random, then keep drawing until one beats all of those, and stop there — [DSR paper](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf)
- **R implementation [Practitioner].** The R package quantstrat implements the DSR with arguments for the number of trials and the variance of the trials' Sharpe ratios — [quantstrat deflatedSharpe docs](https://www.rdocumentation.org/packages/quantstrat/versions/0.16.7/topics/deflatedSharpe)
- **PBO via CSCV: definition and steps [Academic; Bailey, Borwein, López de Prado & Zhu, working paper revised Feb 2015].** The abstract notes that standard hold-out methods are unreliable for investment backtests. PBO is defined as the probability that the configuration that is best in-sample ranks below the median out-of-sample.
  - **Step 1.** Build a T×N matrix M from the P&L series of all N trials. Rows must be synchronous across trials, so configurations that trade at different frequencies must be aggregated to a common time index.
  - **Step 2.** Split the rows into an even number S of equal disjoint blocks.
  - **Step 3.** Form all C(S, S/2) combinations of blocks as IS sets, each with its complement as the OOS set.
  - **Step 4.** In each combination, take the IS-best configuration, find its OOS relative rank ω, and compute the logit λ = ln(ω/(1−ω)).
  - **Step 5.** PBO is the share of combinations with λ ≤ 0.
  - For S = 16 the paper's text says 12,780 combinations; C(16,8) is actually 12,870 [own calc].
  - Source: [Bailey et al., The Probability of Backtest Overfitting (PDF)](https://www.davidhbailey.com/dhbpapers/backtest-prob.pdf)
- **PBO limitations stated by its authors [Academic].**
  - The researcher must disclose every trial actually run, or the file-drawer problem understates overfitting.
  - Configurations that are obviously flawed should never have been tried.
  - A high PBO can occur when all N configurations are similarly skillful. That is directly relevant to filter variants of one profitable base strategy.
  - CSCV must not be used as the objective that guides the search, because that misuse would itself overfit.
  - Source: [PBO paper](https://www.davidhbailey.com/dhbpapers/backtest-prob.pdf)
- **Minimum backtest length [Academic].** With 5 years of daily data, no more than about 45 independent variations should be tried; with 2 years, no more than about 7. Beyond that, a zero-skill configuration is expected to show an IS Sharpe of about 1. If a backtest does not report how many configurations were tried, its overfitting risk cannot be assessed — [Bailey & López de Prado 2022 presentation (CDAR, Berkeley)](https://cdar.berkeley.edu/sites/default/files/dhb-risk-2022.pdf); [Bailey, Borwein, López de Prado & Zhu 2014, Pseudo-Mathematics and Financial Charlatanism (PDF)](https://carmamaths.org/jon/backtest.pdf)
- **Harvey-Liu-Zhu [Academic, Review of Financial Studies 29(1), 2016].** Given extensive data mining (at least 316 factors tested), a newly discovered factor should clear a t-ratio of about 3.0 rather than 2.0. The authors also argue that most claimed findings in financial economics are likely false — [NBER w20592](https://nber.org/papers/w20592); [Man Group, Backtesting (C. Harvey)](https://www.man.com/insights/backtesting). A later paper by Harvey & Sancetta also recommends a t cutoff of at least 3.0 — [NBER w34898](https://www.nber.org/system/files/working_papers/w34898/w34898.pdf)
- **Harvey & Liu haircut [Academic/Practitioner].** Convert the Sharpe ratio to a t-ratio, compute a p-value adjusted for multiple testing, convert it back to an adjusted t-ratio and then to a Sharpe ratio. The haircut is the percentage gap between the original and adjusted Sharpe. It is nonlinear: high Sharpe ratios are penalized only moderately and marginal ones heavily. The authors call a flat 50% haircut a serious mistake — [Man Group, Backtesting](https://www.man.com/insights/backtesting). According to a secondary summary, the corrections are Bonferroni and Holm (family-wise error rate) and BHY (false discovery rate), with BHY preferred in finance — [Harvey & Liu, Evaluating Trading Strategies (PDF)](https://people.duke.edu/~charvey/Research/Published_Papers/P116_Evaluating_trading_strategies.pdf) (secondary summary; not verified in the PDF)
- **White's Reality Check [Academic].** Sullivan, Timmermann & White (Journal of Finance 1999) used the Reality Check bootstrap to measure and correct for data-snooping bias across the full universe of technical rules. They expanded Brock-Lakonishok-LeBaron's 26 rules and used 100 years of daily DJIA data — [EconPapers record](https://econpapers.repec.org/RePEc:bla:jfinan:v:54:y:1999:i:5:p:1647-1691)
- **Hansen SPA, StepM and MCS [Practitioner software documentation, arch package].**
  - Hansen's SPA tests the null that no model beats the benchmark. Inputs are a T-vector of benchmark losses and a T×k matrix of model losses. It reports lower, consistent and upper p-values, and the consistent one is recommended. The default is 1,000 bootstrap replications.
  - Romano-Wolf StepM uses the same null but identifies which models beat the benchmark.
  - The Model Confidence Set finds the models that are statistically indistinguishable from the best while controlling the family-wise error rate.
  - Source: [arch multiple-comparison docs](https://arch.readthedocs.io/en/latest/multiple-comparison/multiple-comparison_examples.html)
- **Combining signals [Academic].** Strategies selected by combining several signals suffer severe overfitting bias — [Novy-Marx, NBER w21329](https://www.nber.org/papers/w21329.pdf) (from a search summary; the full text was not read)
- **ML funds [Practitioner/Academic].** López de Prado lists ten recurring errors behind failed ML funds, including backtest overfitting, wrong labeling, weighting of non-IID samples and cross-validation leakage. He has also warned that ML algorithms will always find a pattern, even when none exists — [GARP white paper](https://www.garp.org/white-paper/the-10-reasons-most-machine-learning-funds-fail); [Quantpedia summary](https://quantpedia.com/why-machine-learning-funds-fail/); [Bloomberg 2018](https://www.bloomberg.com/news/articles/2018-10-09/the-big-problem-with-machine-learning-algorithms)

### Inferences
- **Counting trials for this project.** M = number of features × bucket rules × directions × exit variants actually looked at, plus every re-run after peeking at OOS.
  - 20 features × 3 "drop one tertile" rules = 60.
  - A decile threshold scan in both directions = 440.
  - Correlated features (ATR ratio, Donchian width, ADX, distance from the EMA are all volatility or trend-strength measures) lower the effective N, using N_eff = ρ + (1−ρ)M. With M = 60 [own calc]:

    | Average correlation ρ | N_eff |
    |---|---|
    | 0.3 | 42 |
    | 0.6 | 25 |
    | 0.9 | 7 |

  - Record every trial in a log, because PBO and DSR are only as honest as that record.
- **Per-test significance after Bonferroni at 5% family-wise [own calc].** At about 20 independent tests, Bonferroni gives z ≈ 3.0, which is where HLZ's t ≥ 3 sits.

  | Tests (m) | Two-sided z | One-sided z |
  |---|---|---|
  | 5 | 2.58 | 2.33 |
  | 10 | 2.81 | 2.58 |
  | 20 | 3.02 | 2.81 |
  | 60 | 3.34 | 3.14 |
  | 120 | 3.53 | 3.34 |

- **HLZ t ≥ 3 as a win-rate threshold [own calc].** Against a fixed 42% baseline, t = (p̂ − 0.42)/√(0.42·0.58/n). The kept-trade win rate must reach:

  | Kept trades (n) | Needed for t ≥ 3 | Needed for t ≥ 2 |
  |---|---|---|
  | 170 | 53.4% | 49.6% |
  | 113 | 55.9% | 51.3% |
  | 100 | 56.8% | 51.9% |
  | 85 | 58.1% | 52.7% |
  | 57 | 61.6% | 55.1% |

  This treats the baseline as known. Since it is itself estimated, the true bar is higher.
- **What selection alone can produce [own calc].** The best of N zero-skill configurations has an expected per-trade Sharpe over T = 170 trades of:

  | N | Expected best per-trade SR |
  |---|---|
  | 10 | 0.12 |
  | 20 | 0.15 |
  | 60 | 0.18 |
  | 100 | 0.19 |
  | 200 | 0.21 |

  The illustrative baseline per-trade SR is about 0.19, roughly what the best of 60 random strategies would show on one half of the data. Annualized, the minimum-backtest-length formula (MinBTL = [(1−γ)Φ⁻¹(1−1/N) + γΦ⁻¹(1−1/(Ne))]² / SR²) gives the expected best annual SR of N zero-skill configurations as:

  | N | 4.9 years (whole sample) | 2.4 years (IS only) |
  |---|---|---|
  | 5 | — | 0.77 |
  | 10 | — | 1.02 |
  | 20 | 0.86 | 1.23 |
  | 45 | 1.01 | — |
  | 60 | 1.06 | 1.51 |
  | 100 | 1.14 | — |
  | 440 | 1.36 | — |

  The same formula reproduces the paper's figures of 7 trials → ~1.9 years and 45 trials → 5.0 years. For comparison, the baseline's annual SR is roughly 0.19 × √69 trades/yr ≈ 1.56 (illustrative). **The IS half alone cannot reliably tell apart more than about 5-10 independent variants.**
- **Why the DSR barely discriminates between filters [own calc].** With skew 1.5 and kurtosis 6 assumed, the baseline's PSR(0) at T = 170 is already 0.997, and filtered variants inherit high DSRs:
  - N = 60, cross-variant SR sd 0.05: SR₀ = 0.117. A best variant with per-trade SR 0.25 on 100 trades has DSR 0.94; at SR 0.30, 0.99.
  - N = 200: SR₀ = 0.138, giving DSR 0.91 for SR 0.25 on 100 trades.

  So report the DSR as a sanity check, but base the decision on the *improvement over the baseline*.
- **Applying SPA or Reality Check to filters.**
  - **Setup.** Use the unfiltered EA as the benchmark and aggregate each variant's P&L to a common weekly or monthly index. Removed trades contribute 0.
    - Benchmark loss = −baseline P&L.
    - Model-k loss = −filtered P&L.
  - **What it tests.** A filter's per-trade P&L differential from the baseline is simply minus the R of the trades it removes. So the null "no filter beats the baseline in total P&L" is the null "the removed trades' mean R is ≥ 0 for every candidate". SPA or StepM tests this with the best-of-search correction built in.
  - **Trade-level equivalent.** Shuffle feature values across trades, or permute the win/loss labels, about 10,000 times. Each time, re-run the *entire* selection procedure (all candidates, take the best) and use the distribution of the best statistic as the null. This is a "max-statistic" permutation test.
- **Applying PBO to filters.** Build M with ~250 weekly P&L rows (2022-2026) × all tried variants, including the baseline. With S = 10 there are 252 splits; with S = 16 there are 12,870 splits of about 15 weeks per block.
  - A high PBO here means "which filter wins is not identifiable". It does not mean the base EA is overfit (see the authors' limitation about similarly skillful configurations).
  - Never pick the filter that minimizes PBO.

### Gaps
- The DSR paper's main numerical-example inputs (N, variance, skew, kurtosis) and its typeset PSR formula could not be extracted. The PSR form and the N_eff interpolation above are the standard published versions, reconstructed.
- The headline results of Sullivan-Timmermann-White (1999) — whether the best rule survived the Reality Check and out-of-sample — were not verified here; the PDF fetch failed.
- No source applies SPA, PBO or DSR specifically to trade-level filter selection on a single strategy; the constructions above are my own.
- HLZ's t ≥ 3 was derived for cross-sectional factor research. Applying it to mining filters for one strategy is an analogy.

## 3. Statistical power with ~170 trades: detectable win-rate differences, binomial confidence intervals, bootstrap, minimum trades per bucket

### Takeaway
With 170 trades, a 42% win rate is only known to within about ±7.4 points (95% CI 34.6-49.3%). A 100-trade filtered subset at 55% has a CI of 45-64%, which overlaps the baseline. The correct test for a filter is kept trades vs removed trades, and it needs large gaps.
- Comparing 42% with 55% in two independent groups needs about 231 trades per group (80% power, two-sided α = 0.05), or about 515 per group under a Bonferroni correction for 60 tests.
- Searching 20 pure-noise features for the best filter lifts the in-sample win rate to about 48% (tertiles), or about 52.5% when thresholds are optimized, with 95th percentiles of 55-60%. All of it falls back to 42% out-of-sample.
- A realistic real effect has only about 59% power to be confirmed on 170 OOS trades.

### Cited Findings
- **Precision of Sharpe estimates [Academic].** The PSR and DSR show that the precision of a Sharpe-ratio estimate depends on the number of observations T and on skewness and kurtosis. Positive skew (typical of trend-following trade P&L) raises the PSR at a given Sharpe ratio, and fat tails lower it — [DSR paper](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf)
- **MAE/MFE sample sizes [Practitioner].** Practitioner explainers of MAE/MFE analysis warn that optimizing a stop on about 30 trades is overfitting and suggest waiting for 200+. They also warn that fitting a stop to last year's MAE silently assumes next year's volatility. The attribution between these two pages could not be confirmed — [LuxAlgo, MAE/MFE-informed management](https://www.luxalgo.com/library/concept/mae-mfe-informed-management.md); [NexusFi MAE wiki](https://nexusfi.com/wiki/trading-wiki/Maximum-Adverse-Excursion)
- **Sample size for weak predictors [Academic].** Riley et al.'s criteria imply that weak predictors need far more outcomes than rules of thumb suggest (see Section 1) — [Riley et al. 2019](https://keele-repository.worktribe.com/output/415204)

### Inferences

#### Worked numbers [own calc]
**Notation.** In all formulas below, p̂ is the observed win rate, n the number of trades, z the normal critical value, and q = 1 − p.

**95% confidence intervals for win rate.** Wilson interval: (p̂ + z²/2n ± z·√(p̂(1−p̂)/n + z²/4n²)) / (1 + z²/n). Clopper-Pearson exact intervals are also given.

| Trades | Wins | Win rate | Wilson 95% CI | Clopper-Pearson 95% CI |
|---|---|---|---|---|
| 170 | 71 | 41.8% | 34.6-49.3% | 34.3-49.6% |
| 340 | 143 | 42.1% | 36.9-47.4% | 36.8-47.5% |
| 170 | 94 | 55.3% | 47.8-62.6% | 47.5-62.9% |
| 100 | 55 | 55.0% | 45.2-64.4% | 44.7-65.0% |
| 85 | 47 | 55.3% | 44.7-65.4% | 44.1-66.1% |
| 57 | 31 | 54.4% | 41.6-66.6% | 40.7-67.6% |
| 50 | 28 | 56.0% | 42.3-68.8% | 41.3-70.0% |
| 30 | 16 | 53.3% | 36.1-69.8% | 34.3-71.7% |
| 20 | 11 | 55.0% | 34.2-74.2% | 31.5-76.9% |

**Smallest win rate detectable against a fixed 42%** (α = 0.05 two-sided, power 0.80). This is optimistic because the baseline is itself estimated.

| Trades tested | Detectable win rate |
|---|---|
| 170 | 52.6% |
| 113 | 55.0% |
| 100 | 55.9% |
| 85 | 57.0% |
| 57 | 60.3% |
| 50 | 61.5% |
| 30 | 66.9% |

**Two independent groups (kept vs removed): trades needed per group** (α = 0.05 two-sided, power 0.8). Formula: n = [z_{α/2}√(2p̄q̄) + z_β√(p₁q₁+p₂q₂)]² / (p₁−p₂)², where p̄ is the average of p₁ and p₂.

| Win rate A vs B | n per group | n per group under Bonferroni (60 tests) |
|---|---|---|
| 42% vs 55% | 231 | 515 |
| 42% vs 50% | 608 | 1,357 |
| 42% vs 47% | 1,550 | 3,456 |
| 32% vs 47% | 166 | 370 |
| 30% vs 55% | 60 | 135 |
| 22.5% vs 55% | 34 | 77 |

**Key identity.** Let f be the fraction of trades kept, p_k the kept win rate and p_r the removed win rate. Then p_k − p_all = (1 − f)·(p_k − p_r). Kept-vs-all comparisons overlap and so overstate significance. Test kept vs removed (two disjoint sets) with Fisher's exact test or a two-proportion test for win rate, and a bootstrap or Welch test for mean R.

**What the removed trades must look like (overall win rate 42%).**

| Kept fraction f | Max kept win rate (if every removed trade lost) | Removed win rate needed for kept 55% | for 50% | for 47% |
|---|---|---|---|---|
| 0.80 | 52.5% | impossible (−10%) | 10.0% | 22.0% |
| 0.67 | 62.7% | 15.6% | 25.8% | 31.8% |
| 0.60 | 70.0% | 22.5% | 30.0% | 34.5% |
| 0.50 | 84.0% | 29.0% | 34.0% | 37.0% |
| 0.40 | 100% | 33.3% | 36.7% | 38.7% |

Reaching 55% while keeping most trades is arithmetically impossible. It requires discarding about half the trades, and those discarded trades must win only about 29-30% of the time.

**Power of a kept-vs-removed test inside one 170-trade period.**

| Kept | Removed | Two-sided α=.05 | One-sided α=.05 | α=.05/60 |
|---|---|---|---|---|
| 113 at 47% | 57 at 32% | 0.46 | 0.59 | 0.06 |
| 113 at 50% | 57 at 26% | 0.87 | 0.93 | 0.35 |
| 85 at 50% | 85 at 34% | 0.56 | 0.68 | 0.11 |
| 85 at 55% | 85 at 29% | 0.94 | 0.97 | 0.54 |
| 82 at 55% | 88 at 30% | 0.92 | 0.96 | 0.48 |

**Power to confirm out-of-sample** (one-sided α = 0.05; keep 2/3 at 47% vs drop 1/3 at 32%).

| OOS trades | Power |
|---|---|
| 170 | 0.59 |
| 340 | 0.85 |
| 500 | 0.95 |
| 750 | 0.99 |

For a strong effect (keep 2/3 at 50% vs drop 1/3 at 26%), power with 170 OOS trades is 0.93.

**Monte Carlo of the data-mining bias.** 4,000 runs (1,500 for the threshold scan). IS and OOS each have 170 trades with p = 0.42 and the payoff model above, and there are 20 candidate features. In each run, the filter with the best IS win rate is chosen, its IS-fitted cutoffs are frozen, and it is applied OOS.

**Full OOS rule.** A filter is accepted only if all three hold:
- OOS one-sided p < 0.05 for kept vs removed;
- the removed trades' OOS mean R is below the kept trades' mean R;
- OOS total R is at least the baseline's.

**Scenarios simulated.**
- **A1:** pure noise, "drop one tertile" rule (60 candidates).
- **A2:** pure noise, threshold scan (cuts at the 10-60% quantiles, both sides, keeping ≥40% of trades; 440 candidates).
- **B1:** one real modest feature (worst tertile at 32% vs the rest at 47%) plus 19 noise features, 60 candidates.
- **B2:** as B1, but only 3 pre-registered features (the real one plus 2 noise), 9 candidates.
- **B3:** one real strong feature (26% vs 50%) plus 19 noise features, 60 candidates.
- **B4:** as B3, but only 3 pre-registered features.

**What the selection does in-sample, and what survives out-of-sample.** Trades kept: about two-thirds in the tertile scenarios and 43% in the threshold scan.

| Scenario | IS win rate of best filter (5th-95th pct) | IS expectancy, filter vs baseline | OOS win rate, filter vs baseline | OOS expectancy, filter vs baseline |
|---|---|---|---|---|
| A1 | 48.2% (41.6-54.9%) | 0.55R vs 0.35R | 42.1% vs 42.1% | 0.35R vs 0.35R |
| A2 | 52.5% (45.6-60.0%) | 0.68R vs 0.35R | 41.8% vs 41.8% | 0.34R vs 0.34R |
| B1 | 48.8% | 0.57R vs 0.35R | 43.8% vs 42.0% | 0.41R vs 0.35R |
| B2 | 47.6% | 0.53R vs 0.35R | 45.2% vs 42.0% | 0.45R vs 0.35R |
| B3 | 50.4% | 0.62R vs 0.35R | 47.7% vs 41.9% | 0.53R vs 0.35R |
| B4 | 50.1% | 0.61R vs 0.35R | 48.8% vs 41.9% | 0.56R vs 0.34R |

**Pure-noise scenarios: how often each test is fooled.**

| Scenario | Naive IS p < 0.05 | IS p < 0.05/60 | OOS same direction | OOS p < 0.05 | Full OOS rule passes |
|---|---|---|---|---|---|
| A1 | 96% | 5% | 49% | 5% | 2.5% |
| A2 | 96% | 7% | 49% | 6% | 1.3% |

**Scenarios with one real feature: does the pipeline find it?**

| Scenario | Real feature selected | Real accepted (full rule) | Noise accepted | Share of accepted filters that are noise |
|---|---|---|---|---|
| B1 (modest, 60 candidates) | 39% | 14.1% | 2.1% | ~13% |
| B2 (modest, 3 pre-registered) | 74% | 25.1% | 0.6% | ~2% |
| B3 (strong, 60 candidates) | 79% | 53.8% | 0.6% | ~1% |
| B4 (strong, 3 pre-registered) | 94% | 65.0% | 0.1% | ~0.2% |

**What the simulation shows.**
- (1) An in-sample result of "55-60% win rate after filtering", found by scanning about 20 features, is fully consistent with zero real edge.
- (2) Checking only that the OOS effect has the same direction is nearly useless against noise (49% pass).
- (3) The IS-select plus single-OOS-confirm pipeline controls false positives well (about 2.5% per search). Its weakness is power: a real modest filter is accepted only 14-25% of the time.
- (4) Pre-registering a few hypotheses roughly doubles the chance of selecting a real effect and cuts false acceptances 3-4×.
- (5) Re-using the OOS period erodes that control. Re-mining after a failed OOS test and re-checking on the same OOS compounds the false-acceptance rate: 1 − 0.975^k gives about 12% after 5 attempts and about 22% after 10 (about 40% after 10 if each attempt has 5%).

**Expectancy precision.** In the illustrative model, per-trade expectancy E = 0.348R with sd ≈ 1.86R (per-trade SR 0.187).

| Trades | t-stat of expectancy | 95% CI of E |
|---|---|---|
| 170 | 2.44 | 0.07-0.63R |
| 340 | 3.45 | 0.15-0.55R |

**Minimum track record length (MinTRL).** Formula: MinTRL = 1 + (1 − γ₃·SR + ((γ₄−1)/4)·SR²)·(z_α / (SR − SR*))². It comes from Bailey & López de Prado's PSR framework; the formula was not re-verified in this session. At 95% confidence:

| Goal | Trades needed |
|---|---|
| Show SR > 0 (skew 1.5, kurtosis 6) | ~60 |
| Show SR > 0 (normal returns) | ~80 |
| Show a filtered per-trade SR of 0.22 beats 0.187 | 1,842 |
| Show 0.25 beats 0.187 | 484 |
| Show 0.30 beats 0.187 | 142 |

#### Practical rules derived
- **Minimum trades per bucket.** The 95% half-width of a bucket's win rate is about ±17 points at 30 trades, ±13 at 50 and ±10 at 100. With ~170 IS trades, tertiles (~57 trades each) or halves are the finest defensible split. Quintiles (~34) and deciles (~17) are noise. If tertiles are used, set the edges once from IS data and freeze them.
- **Bootstrap the trade list correctly.**
  - (a) Resample trades with replacement, or in blocks of consecutive trades or calendar months to keep regime clustering. Recompute kept-vs-removed differences in win rate, mean R and total R, and report percentile CIs.
  - (b) For any *searched* filter, use the max-statistic permutation test described in Section 2. A bootstrap of the chosen filter alone ignores the search.
  - (c) Bootstrap the pair (baseline, filtered) on the same resampled trades, because they share trades.
- **Distinguish the two questions.** "Is the filter real?" needs kept vs removed. "Is it worth it?" needs total R, drawdown, and the removed trades' expectancy (Section 5).

### Gaps
- No authoritative trading-specific source sets minimum trades per bucket; the guidance above comes from binomial arithmetic.
- The payoff distribution is assumed. Real XAUUSD trades (fat right tail from the chandelier trail, scratch trades at breakeven) will change the sd, skew and every number derived from them.
- Serial correlation of outcomes (regime clustering in gold) would widen all intervals; a block bootstrap on the real list is needed.

## 4. Good practice for feature/bucket analysis of trade logs (pre-registration, mechanism, same sign in-sample and out-of-sample, coarse buckets, stability across years, MFE/MAE studies)

### Takeaway
Treat the trade log as a tool for *confirming* a handful of written-down, mechanism-backed hypotheses, not as a search space. Each hypothesis should be dated and committed in advance, state its direction, use coarse frozen buckets, and use only information available at entry. Judge each on the expectancy and total R of kept vs removed trades, not on win rate alone. Require the same sign and similar size of effect in-sample, out-of-sample, for longs and shorts, and in most calendar years. Use MFE/MAE only to inform exit hypotheses, never as entry filters, and only with 200+ trades.

### Cited Findings
- **Build Alpha signal breakdown [Practitioner/vendor].** Comparing how often a signal appears in winning vs losing trades can suggest filters to add or exclude, but normal IS/OOS testing is still required — [Build Alpha, Signal Breakdown update (Medium)](https://medium.com/build-alpha/testing-across-markets-trigger-signals-signal-breakdown-new-update-83593d446036)
- **Build Alpha noise test [Practitioner/vendor].** It generates about 1,000 altered price series by adding and subtracting noise and re-runs the strategy on each. If the original backtest is much better than the noise-test distribution, the strategy is fitting noise. Build Alpha calls OOS testing the first and most obvious check but says it may not be enough on its own. No independent validation of the test's predictive power was found — [Build Alpha blog, Noise Test](https://buildalpha.blogspot.com/2019/09/noise-test.html); [See It Market, The Noise Test and Lying Backtests](https://seeitmarket.com/?p=48626)
- **Trial disclosure [Academic].** Researchers must disclose all trials actually run to avoid the file-drawer problem, and configurations that are obviously flawed should never be tried. The same paper's rule of thumb is to backtest as many *theoretically reasonable* configurations as possible, which keeps the family honest rather than cherry-picked — [PBO paper](https://www.davidhbailey.com/dhbpapers/backtest-prob.pdf). The DSR paper says testing should be planned in advance and motivated by investment theory — [DSR paper](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf)
- **Kevin Davey [Forum, unverified].** In a forum AMA, Davey describes keeping strategies to 5 rules or fewer and using a randomly chosen in-sample portion of the data of about 20% — [NexusFi/futures.io AMA thread](https://futures.io/trading-reviews-vendors/26335-kj-trading-systems-kevin-davey-ask-me-anything-ask-me-anything-5.html?nojs=1)
- **Sweeney's MAE [Practitioner book].** John Sweeney's *Maximum Adverse Excursion* (Wiley, January 1997, 176 pp.; some sources date it to 1996) introduced MAE (worst open loss during a trade) and MFE (best open profit). Plotting MAE against trade outcome helps place stops — [Wiley](https://www.wiley-vch.de/en/areas-interest/finance-economics-law/maximum-adverse-excursion-978-0-471-14152-5)
- **MAE stop-zone guidance [Practitioner].** Community guides describe an "optimal stop zone": the MAE level that keeps about 90-95% of eventual winners while cutting many eventual losers. They also note that winners in a well-calibrated system cluster at low MAE and high MFE — [NexusFi MAE wiki](https://nexusfi.com/wiki/trading-wiki/Maximum-Adverse-Excursion)
- **Circular regime definitions [Practitioner].** One ADX-filter study notes that defining "sideways" markets by low ADX makes an ADX test circular, so it used a separate efficiency-ratio measure to define regimes — [AlgoLab ADX filter backtest (Korean)](https://algolab.co.kr/blog/adx-filter-trend-breakout-backtest-2026)
- **ADX lag [Practitioner].** ADX lags: it tends to confirm a trend after much of the move has happened, which is a mechanism-level reason to doubt "strong trend" entry filters on breakouts — [Tradeify, Trend Following](https://tradeify.co/education/trend-following)

### Inferences
**Pre-registration file.** Write a dated markdown file and commit it to git *before* running any analysis. For each hypothesis it records:
- the mechanism, in one or two sentences;
- the exact feature definition, using only data from completed bars at entry time;
- the expected direction;
- the bucket rule, for example "drop the worst IS tertile" with edges set from IS data, or a binary condition;
- the success criteria (Section 5).

Anything not in the file is exploratory: it counts toward M and needs fresh-data confirmation.

**Limit the family by clustering the 20 features into about 5 families**, and pre-register at most one representative per family:
- (1) volatility regime: ATR ratio or Donchian width;
- (2) trend strength or extension: ADX or distance from the EMA;
- (3) timing: session (Asia / London / New York), not hour or weekday cells;
- (4) breakout quality: overshoot or close location;
- (5) higher-timeframe alignment.

This gives M ≈ 5-8 hypotheses instead of 60-440. Hour × weekday alone is 24 × 5 = 120 cells, so use session buckets backed by a liquidity mechanism.

**MFE/MAE are outcomes, not entry features.** They become known only after entry, so using them as filters is look-ahead leakage. Their legitimate use is designing exits: breakeven trigger, trailing distance, time stop. Those exit variants are trials too and must be counted.

**Coarse and monotone.** Use tertiles fixed from the IS distribution. Expect a monotone pattern across them (T1 < T2 < T3 or the reverse) when the mechanism implies one. A single odd middle bucket, or a U-shape without a mechanism, is a red flag. Never optimize thresholds; prefer rules that are flat over neighboring edges (±10 percentile points).

**Judge filters on R, not win rate.** For each rule report, for kept and removed trades separately: n, win rate, mean R, median R, total R, and the largest winners removed. If a filter removes any of the top ~10 trades by R, scrutinize it, because trend systems live on those trades.

**Stability checks.**
- Same sign in each calendar year 2022-2026, for longs and shorts separately, and in IS and OOS.
- Under the null each check is a coin flip. Seeing the specified direction in ≥4 of 5 years happens with probability 6/32 ≈ 0.19 by chance, and 5 of 5 with 1/32 ≈ 0.03 [own calc].
- These checks are better used as vetoes than as proof.

**No interactions or two-feature combinations** at this sample size. There are 190 feature pairs × buckets, and research on combining signals reports severe selection bias.

**Define the outcome labels before analysis.** With a breakeven stop, many exits land near 0R (slightly negative after costs). Classify them as a separate "scratch" category, or fix a rule such as win = R > +0.1R. Otherwise "win rate" can be changed cosmetically, for example by moving the breakeven lock to +0.1R, without changing expectancy.

### Gaps
- Davey's and Sweeney's own texts were not accessed. Their positions above come from a forum post and the publisher page.
- No academic protocol specifically for "trade-log bucket analysis" was found; the practices above are adapted from multiple-testing and clinical pre-registration principles.
- The Build Alpha noise test lacks independent validation.

## 5. Walk-forward and holdout design for comparing variants; acceptance rules; why filters that cut trade count can raise win rate while lowering total profit

### Takeaway
- **Hold-out.** Use the IS half only to screen pre-registered hypotheses, then freeze the rules. Confirm once on the OOS half.
- **Walk-forward.** Then run an anchored walk-forward in which bucket edges are re-estimated only from past trades. Walk-forward efficiency (WFE) ≥ 50% is a widely used convention, not a standard.
- **Acceptance.** Base it on expectancy, total R, drawdown and risk-adjusted return at re-scaled size, not on win rate.
- **Why total profit can fall.** In a positively skewed trend system, the trades a filter removes usually still have positive expectancy. A filter keeping a fraction f of trades must lift per-trade expectancy by 1/f just to hold total profit at the same position size. It raises total profit only if the removed trades' mean R is below zero.

### Cited Findings
- **TradeStation's walk-forward criteria [Practitioner documentation].** WFE ≥ 50% indicates a successful walk-forward analysis, ≥100% earns the top "with distinction" rating, and < 50% is a fail — [TradeStation WFO docs, Test Results - Criteria](https://help.tradestation.com/09_01/tswfo/topics/walkforward_test_results.htm)
- **Origin and definition of WFE [Practitioner/encyclopedic].** Walk-forward analysis was created by Robert Pardo in 1992 — [Walk forward optimization (Wikipedia)](https://Www.wikipedia.org/wiki/Walk_forward_optimization). A secondary blog credits Pardo with recommending WFE above 50% as the minimum; this is unverified against his book — [BacktRex, WFE thresholds](https://backtrex.com/en/blog/walk-forward-efficiency-ratio-thresholds). Implementations differ on the measure used (net profit rate, return or a risk-adjusted figure), so quoted thresholds are conventions — [LuxAlgo, Walk-forward analysis](https://www.luxalgo.com/library/concept/walk-forward-analysis.md)
- **Limits of hold-out and walk-forward [Academic/Practitioner].** Standard hold-out is unreliable for investment backtests — [PBO paper abstract](https://www.davidhbailey.com/dhbpapers/backtest-prob.pdf). López de Prado has warned that a repeated cycle of backtest, tweak and backtest is data mining even when each backtest is walk-forward or out-of-sample. This is per a search summary of his blog/white-paper writing; the exact source text was not read — [Oxford Business Law Blog, ML funds and investment malpractice](https://blogs.law.ox.ac.uk/business-law-blog/blog/2018/03/machine-learning-funds-and-investment-malpractice); [GARP white paper](https://www.garp.org/white-paper/the-10-reasons-most-machine-learning-funds-fail)
- **Win rate and profit factor can move independently [Practitioner].**
  - 50-session breakout, 2-ATR stop, 12 futures markets, 2016-2026: an ADX ≥ 25 filter left win rate flat (27.8% → 27.6%) on fewer trades, while PF rose from 1.19 to 1.26 — [Tradeify](https://tradeify.co/education/trend-following)
  - 22 tickers: an ADX > 25 filter lowered win rate (29.5% → 27.8%) but raised expectancy (2.00% → 2.72% per trade) — [AlgoLab](https://algolab.co.kr/blog/adx-filter-trend-breakout-backtest-2026)
- **OOS alone may not be enough [Practitioner].** OOS testing is necessary but may not be sufficient against curve-fitting — [Build Alpha, Noise Test](https://buildalpha.blogspot.com/2019/09/noise-test.html)

### Inferences

#### Worked numbers [own calc]
**Baseline arithmetic.** Payoff ratio b = PF·(1−p)/p = 1.6 × 0.58/0.42 = 2.21. Expectancy E = 0.42 × 2.21 − 0.58 = **0.348R per trade** (average loss = 1R). The breakeven win rate at b = 2.21 is 1/(1+b) = 31.2%.

**How far the average win can fall at a higher win rate while keeping E = 0.348R** (b' = (E + 1 − p')/p').

| Win rate | Minimum average win | Implied PF |
|---|---|---|
| 47% | 1.87R | 1.66 |
| 50% | 1.70R | 1.70 |
| 55% | 1.45R | 1.77 |
| 60% | 1.25R | 1.87 |

Exit changes that raise win rate (earlier breakeven, fixed targets, a tighter trail) cut the right tail. Check them against these floors using the MFE distribution.

**Total profit at fixed position size.** ΔTotal R = −Σ(R of removed trades). A filter raises total profit if and only if the removed trades' mean R < 0. Keeping a fraction f requires E_kept ≥ E/f:

| Kept fraction f | Required E_kept | Multiple of baseline E |
|---|---|---|
| 0.8 | 0.435R | ×1.25 |
| 0.67 | 0.52R | ×1.49 |
| 0.6 | 0.58R | ×1.67 |
| 0.5 | 0.70R | ×2.0 |

**Example where win rate rises but profit falls.** The payoff ratio is assumed unchanged by the filter. Of 170 trades, keep 113 at a 47% win rate and remove 57 at 32%.
- Removed trades' expectancy = 0.32 × 2.21 − 0.68 = **+0.027R**.
- Win rate rises 42% → 47% and per-trade expectancy rises 0.348 → 0.509R (+46%).
- Total R *falls* from 59.2R to about 57.5R.

By contrast, a filter removing trades that win 26% of the time (E_removed = −0.165R) lifts total R to about 68.6R. The removed win rate at which total profit is unchanged is about 31%, the breakeven win rate.

**Risk-adjusted view when size can be re-scaled.** Annual Sharpe ≈ per-trade SR × √(trades per year). A filter improves it only if SR_kept > SR_all/√f, which means ×1.12 for f = 0.8, ×1.22 for f = 0.67 and ×1.41 for f = 0.5.

#### Synthesized protocol (recommended for this EA)
**Stage 0 — freeze and define.** Freeze the baseline: code hash, costs and spread model, IS/OOS dates. Define outcome labels (win / scratch / loss) and the primary metrics: mean R, total R, max drawdown in R, annual Sharpe or MAR, and win rate as a secondary metric. Log all ~20 features at entry for every trade, plus MFE/MAE. Also log "shadow" features for later forward testing.

**Stage 1 — pre-register.** Commit the pre-registration file described in Section 4:
- ≤5 entry hypotheses, one per feature family, each a "drop worst IS tertile" or binary rule with a stated direction;
- ≤3 exit hypotheses informed by mechanism, not by fitting MAE;
- the trial count M and the planned corrections.

Everything else is exploratory and needs new data later.

**Stage 2 — IS screen (Jan 2022-Jun 2024, ~170 trades).** For each hypothesis compute kept-vs-removed n, win rate, mean R and total R, with a block-bootstrap CI. Run the max-statistic permutation test over the whole pre-registered family and apply Holm (for m = 5, the smallest p must be < 0.01). Require:
- monotone tertiles;
- the same sign in each IS calendar year and for longs and shorts;
- removed trades' mean R below the kept trades', preferably ≤ 0.

Expect 0-2 survivors. Report PBO (CSCV on weekly P&L of all variants tried) and DSR as diagnostics.

**Stage 3 — single OOS confirmation (Jul 2024-Nov 2026, ~170 trades), rules frozen.** Accept only if all of these hold:
- (a) the same direction as IS;
- (b) one-sided kept-vs-removed p < 0.05 on mean R or win rate;
- (c) OOS expectancy and PF ≥ baseline OOS;
- (d) OOS total R ≥ baseline, or annual Sharpe/MAR better at re-scaled size, with max drawdown not worse;
- (e) no single removed trade accounts for most of the difference.

With only about 59% power for realistic effects, a failure means "not proven". It is not a licence to re-mine on the same OOS data.

**Stage 4 — robustness.**
- Anchored walk-forward: re-estimate the tertile edges every 6 months from past trades only, then concatenate the OOS segments. WFE ≥ 50% on mean R or total R, and positive improvement in most segments.
- Edge perturbation: ±10 percentile points.
- Spread and slippage stress.
- Hansen SPA or StepM of all variants vs the baseline (consistent p-value).
- PBO; values well below 0.5 are wanted.

**Stage 5 — deploy conservatively.**
- Implement the filter first as a size tilt (for example, 0.5× in the bad bucket) rather than a veto.
- Keep logging the filtered-out trades as shadow trades in demo or live, so kept-vs-removed evidence keeps accumulating. Re-evaluate at ≥300 new trades. On H1 that is several years, so consider paper-trading the same logic on correlated instruments (XAGUSD, other USD pairs) as an extra out-of-sample check.
- Once used, the OOS period becomes IS for any later round of research.

### Gaps
- No academic source gives filter-specific acceptance thresholds. The thresholds above are a synthesis.
- The 50% WFE convention's attribution to Pardo is unverified.
- No source quantifies how much walk-forward re-estimation of bucket edges reduces bias for trade-level filters.

## 6. Realistic expectations: how much do well-chosen filters raise the win rate of trend-following breakout systems?

### Takeaway
The available evidence is weak and mostly practitioner backtests. Filters on breakout and trend systems seldom raise win rates by more than a few points. Gains, when they exist, tend to show up as higher PF or expectancy on fewer trades. A popular filter (ADX) did *not* raise win rate in the two direct tests found. Arithmetic makes 55-60% from a 42% base implausible: it requires discarding about half the trades, which would have to win only about 29-30% of the time, an effect stronger than any documented. A realistic, validated target is +3 to +6 win-rate points (to about 45-48%) with equal or higher expectancy. Any result claiming 55-60% from searching 170 IS trades should be presumed overfit until it is confirmed on ≥300 fresh trades.

### Cited Findings
- **ADX on a futures breakout [Practitioner].** On a 50-session breakout with a 2-ATR stop across 12 futures markets (2016-2026), the win rate was 27.8% unfiltered and 27.6% with ADX ≥ 25 (fewer trades; PF 1.19 → 1.26). The lowest-ADX bucket (< 20) had the *highest* win rate, 29.9%, and PF 1.34. The author attributes this to ADX lagging the move — [Tradeify, Trend Following](https://tradeify.co/education/trend-following)
- **ADX across 22 tickers [Practitioner].** With a −5% stop, win rates were 29.5% unfiltered, 28.3% with ADX > 20 and 27.8% with ADX > 25, while expectancy rose from about 2.00% to 2.72% per trade at ADX 25 — [AlgoLab (Korean)](https://algolab.co.kr/blog/adx-filter-trend-breakout-backtest-2026)
- **No reliable published win rate [Practitioner].** No reliable published win rate exists for Donchian + ADX that holds across markets and cost assumptions — [The Right Trader](https://therighttrader.com/learn/indicator-strategies/donchian-channels-and-adx-strategy). A broker marketing page claims 58.5% with a 200-EMA trend filter on EURUSD; low credibility — [TakeProfit](https://takeprofitapp.com/en/learn/donchian-channels-trading)
- **Best documented meta-labeling gain [Proponent].** The largest documented "filter" gain found is the meta-labeling capstone's trend-following result: out-of-sample precision 0.48 → 0.54 (+6 points), with no trade counts reported — [Hudson & Thames](https://hudsonthames.org/does-meta-labeling-add-to-signal-efficacy/)
- **Skeptical prior [Academic].** HLZ argue that most claimed research findings in financial economics are likely false, which argues for strong skepticism toward large discovered improvements — [NBER w20592](https://nber.org/papers/w20592)

### Inferences
- **The baseline is already high.** A 42% win rate is high for a Donchian breakout; the cited tests show about 28-30%. This probably reflects the daily trend filter, which is already acting as a meta-filter, and breakeven exits turning some losers into scratches. The easy precision gains have likely been taken.
- **Arithmetic ceiling [own calc, Section 3].**
  - A filter keeping 80% of trades cannot exceed 52.5% even if it removes only losers.
  - 55% needs f ≈ 0.5 with removed trades winning ≤29%, an effect with Cox-Snell R² ≈ 0.07. By the Riley criterion that would need about 100+ trades per predictor merely to estimate reliably.
  - A plausible "good" single feature (worst tertile at 32% vs 47%) lifts the kept-trade win rate to about 47% and per-trade expectancy by about 45%. Total profit is unchanged or slightly lower unless the removed trades' expectancy is below zero.
- **Simulation [own calc].**
  - With a modest real feature, the OOS win rate of the selected filter averaged 43.8% when 60 candidates were searched, and 45.2% with 3 pre-registered features.
  - With a strong real feature, 47.7-48.8%.
  - The IS-reported numbers were 48-50%. Expect OOS to give back roughly half or more of the IS improvement, even when the effect is real.
- **Recommended objective.** Make the target "higher expectancy and MAR/Sharpe at the same or lower drawdown, with win rate as a by-product". If a higher win rate is wanted for psychological or prop-firm reasons, a size tilt or partial profit-taking can be evaluated, but each exit variant is a counted trial and usually lowers expectancy in a trend system.

### Gaps
- No peer-reviewed study was found that quantifies win-rate gains from entry filters on breakout or trend-following systems, and none specific to gold (XAUUSD).
- The two direct ADX tests use different markets, stops and exits, and are vendor or blog material without full methodology.
- No reliable published distribution of "filter effect sizes" exists to serve as a prior.
