"""Trade-log analysis for GoldTrendGuardLab (standard library only).

usage:
  python analyze.py diag  runs/GTG_trades_<tag>.csv       full diagnostics of one run
  python analyze.py cmp   runs/GTG_trades_<a>.csv  ...      compare runs per era

Eras (by entry time; Headway-Demo intraday history starts in 2015):
  S = 2015-2018  selection period (filters/thresholds are chosen here only)
  V = 2019-2021  untouched validation period
  C = 2022-2026  period the current default parameters were tuned on
All stats are per POSITION (a partially closed position counts once), not per MT5 deal.
"""
import csv
import math
import sys

ERAS = [("S 2015-18", "0000", "2019.01.01"), ("V 2019-21", "2019.01.01", "2022.01.01"), ("C 2022-26", "2022.01.01", "9999")]
NUM = ["hour", "dow", "entry", "sl0", "risk", "lots", "risk_money", "atr", "atr_ratio", "adx_h1", "adx_d1",
       "ext_ema50", "width", "overshoot", "bar_range", "close_pos", "h4_align", "d1_dist_pct", "mom50_pct",
       "spread", "bars_held", "profit", "r_mult", "mfe_r", "mae_r", "partials"]


def era_of(t):
    for name, lo, hi in ERAS:
        if lo <= t < hi:
            return name
    return "?"


def load(path):
    rows = []
    with open(path, newline="", encoding="latin-1") as fh:
        for r in csv.DictReader(fh):
            for k in NUM:
                if k in r and r[k] not in ("", None):
                    r[k] = float(r[k])
            r["era"] = era_of(r["entry_time"])
            r["year"] = r["entry_time"][:4]
            rows.append(r)
    rows.sort(key=lambda r: r["exit_time"])
    return rows


def stats(rows):
    n = len(rows)
    if n == 0:
        return dict(n=0, win=float("nan"), pf=float("nan"), avg_r=float("nan"), net=0.0, dd_r=0.0, tot_r=0.0,
                    ci_lo=float("nan"), ci_hi=float("nan"))
    wins = [r for r in rows if r["profit"] > 0]
    gp = sum(r["r_mult"] for r in rows if r["r_mult"] > 0)
    gl = -sum(r["r_mult"] for r in rows if r["r_mult"] <= 0)
    eq, peak, dd = 0.0, 0.0, 0.0          # drawdown measured in R (size-independent)
    for r in rows:
        eq += r["r_mult"]
        peak = max(peak, eq)
        dd = max(dd, peak - eq)
    p = len(wins) / n
    scr = sum(1 for r in rows if 0 < r["profit"] and r["r_mult"] < 0.1)   # "wins" that are really breakeven scratches
    z = 1.96                               # Wilson 95% interval for the win rate
    den = 1 + z * z / n
    mid = (p + z * z / (2 * n)) / den
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return dict(n=n, win=100 * p, pf=(gp / gl if gl > 0 else float("inf")),
                avg_r=sum(r["r_mult"] for r in rows) / n, tot_r=sum(r["r_mult"] for r in rows),
                net=sum(r["profit"] for r in rows), dd_r=dd, ci_lo=100 * (mid - half), ci_hi=100 * (mid + half),
                scr=100 * scr / n)


def fmt(s):
    if s["n"] == 0:
        return "n=0"
    return ("n={n:4d}  win={win:5.1f}% [{ci_lo:4.1f}-{ci_hi:4.1f}] (scratch {scr:4.1f}%)  PF(R)={pf:5.2f}  "
            "avgR={avg_r:+.3f}  totR={tot_r:+7.1f}  maxDD={dd_r:5.1f}R").format(**s)


def mc(paths, sims=5000, seed=7):
    """Bootstrap the trade sequence: distribution of max drawdown and of 1-year results, in R."""
    import random
    rnd = random.Random(seed)
    for p in paths:
        rows = load(p)
        rs = [r["r_mult"] for r in rows]
        years = max(1.0, (len(set(r["year"] for r in rows))))
        per_year = int(round(len(rs) / years))
        dds, yrs = [], []
        for _ in range(sims):
            seq = [rnd.choice(rs) for _ in range(len(rs))]
            eq = pk = dd = 0.0
            for x in seq:
                eq += x
                pk = max(pk, eq)
                dd = max(dd, pk - eq)
            dds.append(dd)
            yrs.append(sum(rnd.choice(rs) for _ in range(per_year)))
        dds.sort(); yrs.sort()
        q = lambda v, f: v[min(len(v) - 1, int(f * len(v)))]
        lose = 100 * sum(1 for y in yrs if y < 0) / sims
        tag = p.replace("\\", "/").split("/")[-1].replace("GTG_trades_", "").replace(".csv", "")
        print(f"{tag:16} maxDD R: median {q(dds, .5):5.1f}  95th {q(dds, .95):5.1f} | one year ({per_year} trades): "
              f"median {q(yrs, .5):+6.1f}R  5th pct {q(yrs, .05):+6.1f}R  losing years {lose:4.1f}%")


def cmp(paths):
    for p in paths:
        rows = load(p)
        tag = p.replace("\\", "/").split("/")[-1].replace("GTG_trades_", "").replace(".csv", "")
        print(f"== {tag}")
        print("   ALL        " + fmt(stats(rows)))
        for name, _, _ in ERAS:
            print(f"   {name:10} " + fmt(stats([r for r in rows if r["era"] == name])))
        sub = [r for r in rows if r["dir"][:2] in ("mr", "dt")]
        if sub:
            groups = [("H1 trend", [r for r in rows if r["dir"][:2] not in ("mr", "dt")]),
                      ("MR", [r for r in rows if r["dir"].startswith("mr")]),
                      ("D1 trend", [r for r in rows if r["dir"].startswith("dt")])]
            for lab, sel in [g for g in groups if g[1]]:
                print(f"   -- {lab} sleeve: " + fmt(stats(sel)))
                for name, _, _ in ERAS:
                    s = [r for r in sel if r["era"] == name]
                    print(f"      {name:10} n={len(s):4d} totR={sum(r['r_mult'] for r in s):+7.1f} net={sum(r['profit'] for r in s):+10.2f}")


def quantiles(vals, q):
    v = sorted(vals)
    return [v[min(len(v) - 1, int(len(v) * i / q))] for i in range(1, q)]


def line(sel):
    out = []
    for name, _, _ in ERAS:
        s = stats([r for r in sel if r["era"] == name])
        out.append(f"{name[0]}: n={s['n']:4d} win={s['win']:5.1f}% avgR={s['avg_r']:+.2f}")
    return " | ".join(out)


def bucket_table(rows, key, q=3):
    sel_rows = [r for r in rows if r["era"] == ERAS[0][0]]
    cuts = quantiles([r[key] for r in sel_rows], q)
    edges = [-math.inf] + cuts + [math.inf]
    print(f"\n-- {key}  (tertile edges from era A: {', '.join(f'{c:.2f}' for c in cuts)})")
    for i in range(len(edges) - 1):
        lo, hi = edges[i], edges[i + 1]
        sel = [r for r in rows if (r[key] <= hi if i == 0 else lo < r[key] <= hi)]
        print(f"   {'(%.2f, %.2f]' % (lo, hi):>18}  {line(sel)}")


def group_table(rows, key, label=None):
    print(f"\n-- {label or key}")
    for v in sorted(set(r[key] for r in rows)):
        sel = [r for r in rows if r[key] == v]
        s = stats(sel)
        print(f"   {str(v):>10}  ALL n={s['n']:4d} win={s['win']:5.1f}% avgR={s['avg_r']:+.2f} || {line(sel)}")


def diag(path):
    rows = load(path)
    cmp([path])
    group_table(rows, "year")
    group_table(rows, "dir")
    group_table(rows, "exit_reason")

    los = [r for r in rows if r["profit"] <= 0]
    win = [r for r in rows if r["profit"] > 0]
    print(f"\n-- MFE of LOSING trades (n={len(los)}): how far they went in our favour before losing")
    for t in (0.25, 0.5, 0.75, 1.0, 1.5):
        k = sum(1 for r in los if r["mfe_r"] >= t)
        print(f"   reached >= {t:4.2f}R : {k:4d}  ({100 * k / max(1, len(los)):5.1f}% of losers)")
    print(f"\n-- MAE of WINNING trades (n={len(win)}): how far they went against us before winning")
    for t in (0.1, 0.25, 0.5, 0.75, 1.0):
        k = sum(1 for r in win if r["mae_r"] >= t)
        print(f"   dipped >= {t:4.2f}R : {k:4d}  ({100 * k / max(1, len(win)):5.1f}% of winners)")
    print("\n-- R-multiple distribution of all trades")
    for lo, hi in ((-9, -0.9), (-0.9, -0.5), (-0.5, -0.0001), (-0.0001, 0.25), (0.25, 1), (1, 2), (2, 4), (4, 99)):
        k = [r for r in rows if lo < r["r_mult"] <= hi]
        print(f"   ({lo:5.2f},{hi:5.2f}] n={len(k):4d}  sumR={sum(r['r_mult'] for r in k):+8.2f}")

    group_table(rows, "hour", "entry hour (server time)")
    group_table(rows, "dow", "entry weekday (1=Mon .. 5=Fri)")
    for key in ("atr_ratio", "adx_h1", "adx_d1", "ext_ema50", "width", "overshoot", "bar_range", "close_pos",
                "d1_dist_pct", "mom50_pct", "spread"):
        bucket_table(rows, key, 3)
    group_table(rows, "h4_align", "H4 EMA50 aligned (1=yes)")


if __name__ == "__main__":
    mode, files = sys.argv[1], sys.argv[2:]
    if mode == "diag":
        diag(files[0])
    elif mode == "mc":
        mc(files)
    else:
        cmp(files)
