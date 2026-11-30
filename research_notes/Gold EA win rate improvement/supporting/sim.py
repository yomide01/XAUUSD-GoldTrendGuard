import numpy as np
from scipy import stats

rng = np.random.default_rng(20261130)
N_IS, N_OOS, P, K, REPS = 170, 170, 0.42, 20, 4000
B_MEAN, B_SD = 2.21, 1.5  # avg win in R and its dispersion (lognormal), loss = -1R
sig2 = np.log(1 + (B_SD / B_MEAN) ** 2); mu = np.log(B_MEAN) - sig2 / 2

def draw(n, pwin):
    win = rng.random(n) < pwin
    r = np.where(win, rng.lognormal(mu, np.sqrt(sig2), n), -1.0)
    return win, r

def make_period(n, real=None):
    """real: (p_low, p_high) -> feature 0 is real: lowest tertile has p_low, others p_high."""
    X = rng.standard_normal((n, K))
    if real is None:
        win, r = draw(n, P)
    else:
        q = np.quantile(X[:, 0], 1 / 3)
        pw = np.where(X[:, 0] <= q, real[0], real[1])
        win = rng.random(n) < pw
        r = np.where(win, rng.lognormal(mu, np.sqrt(sig2), n), -1.0)
    return X, win, r

def one_sided_p(k1, n1, k2, n2):
    # H1: p1 > p2 (kept > removed)
    p1, p2 = k1 / n1, k2 / n2
    pb = (k1 + k2) / (n1 + n2)
    se = np.sqrt(pb * (1 - pb) * (1 / n1 + 1 / n2))
    z = (p1 - p2) / np.where(se > 0, se, np.nan)
    return 1 - stats.norm.cdf(z)

def candidates_tertile(X):
    """keep mask for 'drop one tertile' filters: 3 per feature -> 60 candidates. returns list of (feature, cutlo, cuthi, dropped tertile)."""
    out = []
    for j in range(K):
        q1, q2 = np.quantile(X[:, j], [1 / 3, 2 / 3])
        for t in range(3):
            out.append((j, q1, q2, t))
    return out

def keep_mask(X, cand):
    j, q1, q2, t = cand
    x = X[:, j]
    tert = np.where(x <= q1, 0, np.where(x <= q2, 1, 2))
    return tert != t

def candidates_threshold(X):
    out = []
    for j in range(K):
        for qq in np.arange(0.1, 0.61, 0.05):  # keep >= 40% of trades
            c = np.quantile(X[:, j], qq)
            out.append((j, c, 'above'))   # keep x > c (drops bottom qq)
            c2 = np.quantile(X[:, j], 1 - qq)
            out.append((j, c2, 'below'))  # keep x <= c2 (drops top qq)
    return out

def keep_mask_thr(X, cand):
    j, c, side = cand
    return X[:, j] > c if side == 'above' else X[:, j] <= c

def run(real=None, mode='tertile', prereg=None, reps=REPS):
    res = dict(is_wr=[], oos_wr=[], is_E=[], oos_E=[], base_is_wr=[], base_oos_wr=[], base_is_E=[], base_oos_E=[],
               picked_real=[], is_p=[], acc_dir=[], acc_sig=[], acc_full=[], keep_frac=[])
    for _ in range(reps):
        Xi, wi, ri = make_period(N_IS, real)
        Xo, wo, ro = make_period(N_OOS, real)
        if mode == 'tertile':
            cands = candidates_tertile(Xi); km = keep_mask
        else:
            cands = candidates_threshold(Xi); km = keep_mask_thr
        if prereg is not None:
            cands = [c for c in cands if c[0] in prereg]
        best, best_wr = None, -1
        for c in cands:
            m = km(Xi, c)
            wr = wi[m].mean()
            if wr > best_wr:
                best, best_wr = c, wr
        m_is = km(Xi, best); m_oos = km(Xo, best)
        res['is_wr'].append(wi[m_is].mean()); res['oos_wr'].append(wo[m_oos].mean())
        res['is_E'].append(ri[m_is].mean()); res['oos_E'].append(ro[m_oos].mean())
        res['base_is_wr'].append(wi.mean()); res['base_oos_wr'].append(wo.mean())
        res['base_is_E'].append(ri.mean()); res['base_oos_E'].append(ro.mean())
        res['keep_frac'].append(m_is.mean())
        res['picked_real'].append(best[0] == 0)
        res['is_p'].append(one_sided_p(wi[m_is].sum(), m_is.sum(), wi[~m_is].sum(), (~m_is).sum()))
        k1, n1, k2, n2 = wo[m_oos].sum(), m_oos.sum(), wo[~m_oos].sum(), (~m_oos).sum()
        dir_ok = (k1 / n1) > (k2 / n2) if n2 > 0 else False
        sig_ok = one_sided_p(k1, n1, k2, n2) < 0.05 if n2 > 0 else False
        e_ok = ro[~m_oos].mean() < ro[m_oos].mean() if n2 > 0 else False
        res['acc_dir'].append(dir_ok); res['acc_sig'].append(sig_ok)
        res['acc_full'].append(sig_ok and e_ok and (ro[m_oos].sum() >= ro.sum()))
    return {k: np.array(v, dtype=float) for k, v in res.items()}

def report(name, r, real):
    print(f"--- {name} ---")
    print(f" baseline IS wr {r['base_is_wr'].mean():.3f}; best-filter IS wr mean {r['is_wr'].mean():.3f} "
          f"(5th-95th pct {np.percentile(r['is_wr'],5):.3f}-{np.percentile(r['is_wr'],95):.3f}); keep frac {r['keep_frac'].mean():.2f}")
    print(f" best-filter OOS wr mean {r['oos_wr'].mean():.3f} vs OOS baseline {r['base_oos_wr'].mean():.3f}")
    print(f" IS expectancy: best {r['is_E'].mean():.3f}R vs base {r['base_is_E'].mean():.3f}R; OOS: best {r['oos_E'].mean():.3f}R vs base {r['base_oos_E'].mean():.3f}R")
    print(f" share of runs where best IS filter has naive one-sided p<0.05 (kept vs removed): {(r['is_p']<0.05).mean():.2f}; p<0.05/60: {(r['is_p']<0.05/60).mean():.2f}")
    if real is not None:
        print(f" P(selected filter is the REAL feature): {r['picked_real'].mean():.2f}")
        pr = r['picked_real'] == 1
        if pr.any():
            print(f"   given real picked: OOS same-direction {r['acc_dir'][pr].mean():.2f}, OOS p<.05 one-sided {r['acc_sig'][pr].mean():.2f}, full rule {r['acc_full'][pr].mean():.2f}")
        if (~pr).any():
            print(f"   given noise picked: OOS same-direction {r['acc_dir'][~pr].mean():.2f}, OOS p<.05 one-sided {r['acc_sig'][~pr].mean():.2f}, full rule {r['acc_full'][~pr].mean():.2f}")
        acc = r['acc_full'] == 1
        print(f"   overall: accept-real rate {(acc & pr).mean():.3f}, accept-noise rate {(acc & ~pr).mean():.3f}")
    else:
        print(f" OOS same-direction pass {r['acc_dir'].mean():.2f}; OOS p<.05 one-sided pass {r['acc_sig'].mean():.2f}; full rule pass {r['acc_full'].mean():.3f}")

print("Model: n_IS=n_OOS=170, p=0.42, wins lognormal mean 2.21R sd 1.5R, losses -1R; 20 features")
r = run(None, 'tertile'); report("A1 pure noise, drop-one-tertile, 60 candidates, pick best IS win rate", r, None)
r = run(None, 'threshold', reps=1500); report("A2 pure noise, threshold scan (deciles, keep>=40%), 440 candidates", r, None)
real = (0.32, 0.47)  # lowest tertile 32%, rest 47% -> overall 42%
r = run(real, 'tertile'); report("B1 one real feature (drop low tertile: 32% vs 47%) + 19 noise, 60 candidates", r, real)
r = run(real, 'tertile', prereg={0, 1, 2}); report("B2 same but PRE-REGISTERED 3 features (real + 2 noise), 9 candidates", r, real)
real2 = (0.26, 0.50)  # strong: lowest tertile 26%, rest 50%
r = run(real2, 'tertile'); report("B3 strong real feature (26% vs 50%) + 19 noise, 60 candidates", r, real2)
r = run(real2, 'tertile', prereg={0, 1, 2}); report("B4 strong real feature, PRE-REGISTERED 3 features", r, real2)

# OOS sample needed to confirm a 1/3-vs-2/3 split
def power_unequal(n, f, pk, pr, alpha=0.05):
    n1, n2 = n * f, n * (1 - f)
    pb = f * pk + (1 - f) * pr
    se0 = np.sqrt(pb * (1 - pb) * (1 / n1 + 1 / n2)); se1 = np.sqrt(pk * (1 - pk) / n1 + pr * (1 - pr) / n2)
    return stats.norm.cdf(((pk - pr) - stats.norm.ppf(1 - alpha) * se0) / se1)
for pk, pr in [(0.47, 0.32), (0.50, 0.26)]:
    for n in [170, 340, 500, 750]:
        print(f"OOS confirmation power (one-sided a=.05), keep 2/3 @ {pk} vs drop 1/3 @ {pr}, n_OOS={n}: {power_unequal(n, 2/3, pk, pr):.2f}")
