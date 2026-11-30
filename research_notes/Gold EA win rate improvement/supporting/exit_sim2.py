"""Illustrative Monte Carlo of trade-management rules on synthetic price paths (v2).

v2 fixes a discretisation bias: barrier exits (stop/BE/trail/TP/partial) are detected with an exact
Brownian-bridge crossing test inside each sub-step and filled at the barrier, i.e. continuous
monitoring (like real-tick fills). Under a driftless random walk every rule should then show
gross expectancy ~0 (net = -cost), which is the optional-stopping theorem.

Units: price in ATR units (ATR = 1). Initial stop 2.5 ATR = 1R. Chandelier = highest high since
entry minus TRAIL ATR, updated at bar close. Breakeven moves the stop to BE_OFF (covers cost and
leaves +0.01R net, mimicking 'BE + spread'). Round-trip cost COST_R per position. Max hold 600 bars.
The EA's regime-flip exit is NOT modelled.

Market models (drift is in the trade's direction):
  RW    : driftless random walk (no edge)
  TREND : constant positive drift for every trade (calibrated so BASE PF ~1.6)
  MIX   : 30% of trades are real trends (drift muT for an exponential duration, mean 120 bars),
          70% are failed breakouts (drift -0.01 ATR/bar for 48 bars, then 0). muT calibrated.
"""
import numpy as np

SIG_BAR = 0.625          # per-bar sd in ATR units (Gaussian bar range ~1.6 sd ~ 1 ATR)
SUB = 4                  # sub-steps per bar
SIG_SUB = SIG_BAR / np.sqrt(SUB)
S2 = SIG_SUB ** 2
BARS = 600
T = BARS * SUB
R = 2.5                  # 1R = 2.5 ATR
COST_R = 0.02            # round-trip cost in R
BE_OFF = (COST_R + 0.01) * R   # breakeven stop level in ATR (nets +0.01R)


def make_model(model, N, rng, p):
    if model == "RW":
        return np.zeros(N), np.full(N, float(BARS))
    if model == "TREND":
        return np.full(N, p["mu"]), np.full(N, float(BARS))
    if model == "MIX":
        tr = rng.random(N) < 0.30
        mu = np.where(tr, p["muT"], -0.01)
        dur = np.where(tr, rng.exponential(120.0, N), 48.0)
        return mu, dur
    raise ValueError(model)


def simulate(Z, mu, dur, cfg, seedU=99):
    N = Z.shape[1]
    rngU = np.random.default_rng(seedU)
    pos = np.zeros(N)
    alive = np.ones(N, bool)
    size = np.ones(N)
    realized = np.zeros(N)
    exposure = np.zeros(N)          # size-weighted bars in the market
    stop = np.full(N, -R)
    hh = np.zeros(N)
    barhi = np.zeros(N)
    mfe = np.zeros(N)
    part_done = np.zeros(N, bool)
    part_amt = np.zeros(N)
    exit_bar = np.full(N, float(BARS))
    tp = cfg.get("tp")
    part = cfg.get("part")
    be = cfg.get("be")
    trail = cfg.get("trail", 4.0)
    ts = cfg.get("ts")
    beoff = (COST_R + cfg.get("be_lock", 0.01)) * R   # BE stop level; be_lock = net R locked in
    for t in range(T):
        b = t // SUB
        U1 = rngU.random(N)
        U2 = rngU.random(N)
        prev = pos.copy()
        pos += Z[t] * SIG_SUB + np.where(b < dur, mu, 0.0) / SUB
        exposure += np.where(alive, size, 0.0) / SUB
        # lower barrier (stop / BE / trail), exact bridge crossing test
        d0 = np.maximum(prev - stop, 0.0)
        d1 = np.maximum(pos - stop, 0.0)
        hit = alive & ((pos <= stop) | (U1 < np.exp(-2.0 * d0 * d1 / S2)))
        if hit.any():
            realized[hit] += size[hit] * stop[hit]
            alive[hit] = False
            exit_bar[hit] = b
        if tp is not None:
            u = tp * R
            e0 = np.maximum(u - prev, 0.0)
            e1 = np.maximum(u - pos, 0.0)
            h = alive & ((pos >= u) | (U2 < np.exp(-2.0 * e0 * e1 / S2)))
            if h.any():
                realized[h] += size[h] * u
                alive[h] = False
                exit_bar[h] = b
        if part is not None:
            lvl, frac = part
            u = lvl * R
            e0 = np.maximum(u - prev, 0.0)
            e1 = np.maximum(u - pos, 0.0)
            h = alive & ~part_done & ((pos >= u) | (U2 < np.exp(-2.0 * e0 * e1 / S2)))
            if h.any():
                realized[h] += frac * u
                part_amt[h] = frac * u
                size[h] -= frac
                part_done[h] = True
                if cfg.get("be_after_part", True):
                    stop[h] = np.maximum(stop[h], beoff)
        np.maximum(mfe, pos, out=mfe)
        if be is not None:
            h = alive & (mfe >= be * R)
            stop[h] = np.maximum(stop[h], beoff)
        np.maximum(barhi, pos, out=barhi)
        if (t + 1) % SUB == 0:
            np.maximum(hh, barhi, out=hh)
            stop = np.where(alive, np.maximum(stop, hh - trail), stop)
            barhi[:] = pos
            # if the new stop is above the close, exit at market (the close)
            g = alive & (pos <= stop)
            if g.any():
                realized[g] += size[g] * pos[g]
                alive[g] = False
                exit_bar[g] = b + 1
            if ts is not None and b + 1 == ts[0]:
                h = alive & (pos < ts[1] * R)
                realized[h] += size[h] * pos[h]
                alive[h] = False
                exit_bar[h] = b + 1
        if not alive.any():
            break
    h = alive
    realized[h] += size[h] * pos[h]
    netR = realized / R - COST_R
    frac = part[1] if part is not None else 0.0
    return netR, part_done, part_amt / R, frac, exit_bar, exposure


def metrics(netR, part_done, part_amtR, frac, exit_bar, exposure):
    W = netR > 1e-9
    L = netR < -1e-9
    gp, gl = netR[W].sum(), -netR[L].sum()
    out = dict(
        WR=W.mean(),
        WR_real=(netR > 0.10).mean(),          # wins larger than +0.1R (BE scratches excluded)
        scratch=((netR > -0.1) & (netR < 0.1)).mean(),
        avgW=netR[W].mean() if W.any() else 0.0,
        avgL=-netR[L].mean() if L.any() else 0.0,
        PF=gp / gl if gl > 0 else np.inf,
        E=netR.mean(),
        SE=netR.std() / np.sqrt(len(netR)),
        SD=netR.std(),
        bars=exit_bar.mean(),
        expo=exposure.mean(),
        skew=((netR - netR.mean()) ** 3).mean() / netR.std() ** 3,
    )
    out["payoff"] = out["avgW"] / out["avgL"] if out["avgL"] > 0 else np.inf
    out["E100"] = 100 * out["E"] / out["bars"]
    # MT5-style: each partial close is a separate closing deal ('trade'); cost split by volume
    if part_done.any():
        d1 = part_amtR[part_done] - COST_R * frac
        rem = netR.copy()
        rem[part_done] = netR[part_done] - d1
        deals = np.concatenate([d1, rem])
    else:
        deals = netR
    dw, dl = deals[deals > 1e-9], deals[deals < -1e-9]
    out["WR_mt5"] = (deals > 1e-9).mean()
    out["PF_mt5"] = dw.sum() / -dl.sum() if dl.size else np.inf
    # max drawdown (in R) over blocks of 300 consecutive trades, median across blocks
    nb = len(netR) // 300
    blk = netR[: nb * 300].reshape(nb, 300)
    eq0 = np.concatenate([np.zeros((nb, 1)), np.cumsum(blk, axis=1)], axis=1)
    dd = (np.maximum.accumulate(eq0, axis=1) - eq0).max(axis=1)
    out["DD300_med"] = np.median(dd)
    return out


VARIANTS = [
    ("BASE (BE 1R, chand 4ATR)", dict(be=1.0)),
    ("No breakeven", dict(be=None)),
    ("BE at 0.5R", dict(be=0.5)),
    ("BE at 1.5R", dict(be=1.5)),
    ("Partial 50% @0.5R +BE", dict(be=1.0, part=(0.5, 0.5))),
    ("Partial 50% @0.75R +BE", dict(be=1.0, part=(0.75, 0.5))),
    ("Partial 50% @1R +BE", dict(be=1.0, part=(1.0, 0.5))),
    ("Partial 33% @1R +BE", dict(be=1.0, part=(1.0, 0.33))),
    ("Partial 30% @0.5R +BE", dict(be=1.0, part=(0.5, 0.30))),
    ("Partial 50% @1R, no BE", dict(be=None, part=(1.0, 0.5), be_after_part=False)),
    ("TP 1R", dict(be=1.0, tp=1.0)),
    ("TP 1.5R", dict(be=1.0, tp=1.5)),
    ("TP 2R", dict(be=1.0, tp=2.0)),
    ("TP 3R", dict(be=1.0, tp=3.0)),
    ("Time stop: <+0.5R at bar 24", dict(be=1.0, ts=(24, 0.5))),
    ("Time stop: <+0.5R at bar 48", dict(be=1.0, ts=(48, 0.5))),
    ("Time stop: <0R at bar 12", dict(be=1.0, ts=(12, 0.0))),
    ("Chandelier 3 ATR", dict(be=1.0, trail=3.0)),
    ("Chandelier 5 ATR", dict(be=1.0, trail=5.0)),
    ("Combo: 50%@0.75R+BE, TS48", dict(be=1.0, part=(0.75, 0.5), ts=(48, 0.5))),
]


def run_model(model, p, N, seed, variants):
    rng = np.random.default_rng(seed)
    mu, dur = make_model(model, N, rng, p)
    Z = rng.standard_normal((T, N), dtype=np.float32)
    res = []
    for name, cfg in variants:
        r = simulate(Z, mu, dur, cfg)
        res.append((name, metrics(*r)))
    return res


def calibrate(model, key, grid, N=4000):
    best = None
    for g in grid:
        r = run_model(model, {key: g}, N, 7, VARIANTS[:1])[0][1]
        print(f"  calib {model} {key}={g}: WR={r['WR']:.3f} PF={r['PF']:.2f} E={r['E']:.3f}R payoff={r['payoff']:.2f}")
        if best is None or abs(r["PF"] - 1.6) < abs(best[1] - 1.6):
            best = (g, r["PF"])
    return best[0]


def fmt(res, title):
    print(f"\n### {title}")
    print("| Variant | WR (net>0) | WR (>+0.1R) | WR MT5 deals | Scratch % | AvgW R | AvgL R | Payoff | PF | E R/trade (SE) | E per 100 bars | SD R | Skew | Med maxDD R / 300 tr | Bars held | Size-wtd bars |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    for name, m in res:
        print(f"| {name} | {m['WR']:.1%} | {m['WR_real']:.1%} | {m['WR_mt5']:.1%} | {m['scratch']:.1%} | {m['avgW']:.2f} | {m['avgL']:.2f} | {m['payoff']:.2f} | {m['PF']:.2f} | {m['E']:+.3f} ({m['SE']:.3f}) | {m['E100']:+.3f} | {m['SD']:.2f} | {m['skew']:.2f} | {m['DD300_med']:.1f} | {m['bars']:.0f} | {m['expo']:.0f} |")


if __name__ == "__main__":
    N = 12000
    print("Calibrating drift so BASE PF ~1.6 ...")
    mu_tr = calibrate("TREND", "mu", [0.015, 0.02, 0.025, 0.03])
    mu_mix = calibrate("MIX", "muT", [0.06, 0.08, 0.10, 0.12])
    print(f"chosen TREND mu={mu_tr} ATR/bar; MIX muT={mu_mix} ATR/bar")
    fmt(run_model("RW", {}, N, 11, VARIANTS), "RW: driftless random walk (no edge), N=12000")
    fmt(run_model("TREND", {"mu": mu_tr}, N, 11, VARIANTS), f"TREND: constant drift {mu_tr} ATR/bar, N=12000")
    fmt(run_model("MIX", {"muT": mu_mix}, N, 11, VARIANTS), f"MIX: 30% trends drift {mu_mix} ATR/bar (exp. duration mean 120 bars), 70% failed breakouts drift -0.01 ATR/bar for 48 bars, N=12000")
