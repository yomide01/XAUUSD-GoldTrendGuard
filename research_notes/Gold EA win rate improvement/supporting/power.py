import numpy as np
from scipy import stats
from math import comb, sqrt, log, e

Z = stats.norm.ppf

def wilson(k, n, conf=0.95):
    z = Z(1 - (1 - conf) / 2)
    p = k / n
    den = 1 + z * z / n
    c = (p + z * z / (2 * n)) / den
    h = z * sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return c - h, c + h

def cp(k, n, conf=0.95):
    a = 1 - conf
    lo = stats.beta.ppf(a / 2, k, n - k + 1) if k > 0 else 0.0
    hi = stats.beta.ppf(1 - a / 2, k + 1, n - k) if k < n else 1.0
    return lo, hi

print("=== 1. 95% CIs for win rates ===")
for n, p in [(170, 0.42), (340, 0.42), (170, 0.55), (100, 0.55), (85, 0.55), (57, 0.55), (50, 0.55), (30, 0.55), (20, 0.55)]:
    k = round(n * p)
    w = wilson(k, n); c = cp(k, n)
    print(f"n={n:4d} wins={k:4d} p={k/n:.3f}  Wilson [{w[0]:.3f},{w[1]:.3f}] width={w[1]-w[0]:.3f}  Clopper-Pearson [{c[0]:.3f},{c[1]:.3f}]")

print("\n=== 2. One-sample MDE vs fixed baseline 0.42 (alpha=0.05 two-sided, power=0.80) ===")
for n in [170, 113, 100, 85, 57, 50, 30]:
    # solve p1 s.t. power=0.8 using normal approx with separate variances
    p0 = 0.42
    za, zb = Z(0.975), Z(0.80)
    lo, hi = p0, 0.99
    for _ in range(100):
        mid = (lo + hi) / 2
        pw = stats.norm.cdf((abs(mid - p0) * sqrt(n) - za * sqrt(p0 * (1 - p0))) / sqrt(mid * (1 - mid)))
        if pw < 0.8: lo = mid
        else: hi = mid
    print(f"n={n:4d}: detectable p1 >= {hi:.3f} (+{(hi-p0)*100:.1f} pts)")

print("\n=== 3. Two independent groups: n per group to detect p1 vs p2 (alpha=.05 two-sided, power=.8) ===")
def n_two(p1, p2, alpha=0.05, power=0.8):
    za, zb = Z(1 - alpha / 2), Z(power)
    pb = (p1 + p2) / 2
    num = (za * sqrt(2 * pb * (1 - pb)) + zb * sqrt(p1 * (1 - p1) + p2 * (1 - p2))) ** 2
    return num / (p1 - p2) ** 2
for p1, p2 in [(0.42, 0.55), (0.42, 0.50), (0.42, 0.47), (0.35, 0.47), (0.32, 0.47), (0.30, 0.55), (0.225, 0.55)]:
    print(f"{p1:.3f} vs {p2:.3f}: n/group = {n_two(p1,p2):.0f};  with Bonferroni alpha=0.05/60: {n_two(p1,p2,alpha=0.05/60):.0f}")

def power_two(n1, n2, p1, p2, alpha=0.05, one_sided=False):
    za = Z(1 - alpha) if one_sided else Z(1 - alpha / 2)
    pb = (n1 * p1 + n2 * p2) / (n1 + n2)
    se0 = sqrt(pb * (1 - pb) * (1 / n1 + 1 / n2))
    se1 = sqrt(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2)
    return stats.norm.cdf((abs(p2 - p1) - za * se0) / se1)

print("\n=== 4. Arithmetic: kept fraction f, kept win rate pk, removed win rate pr (overall 0.42) ===")
P = 0.42
for f in [0.8, 0.67, 0.6, 0.5, 0.4]:
    print(f"f={f:.2f}: max possible pk (pr=0) = {min(1,P/f):.3f};  pr needed for pk=0.55: {(P - f*0.55)/(1-f):.3f};  pr needed for pk=0.50: {(P - f*0.50)/(1-f):.3f};  pr needed for pk=0.47: {(P - f*0.47)/(1-f):.3f}")

print("\n=== 5. Power of kept-vs-removed test within one 170-trade period ===")
for f, pk in [(2/3, 0.47), (2/3, 0.50), (0.5, 0.50), (0.5, 0.55), (0.6, 0.55), (0.48, 0.55)]:
    n1 = round(170 * f); n2 = 170 - n1
    pr = (P - f * pk) / (1 - f)
    print(f"keep {n1} @ {pk:.2f} vs drop {n2} @ {pr:.3f}: power two-sided a=.05: {power_two(n2,n1,pr,pk):.2f}; one-sided a=.05: {power_two(n2,n1,pr,pk,one_sided=True):.2f}; a=.05/60: {power_two(n2,n1,pr,pk,alpha=0.05/60):.2f}")

print("\n=== 6. Expectancy / payoff arithmetic (R units) ===")
pf, p = 1.6, 0.42
b = pf * (1 - p) / p
E = p * b - (1 - p)
print(f"payoff ratio b = PF*(1-p)/p = {b:.3f}; expectancy E = {E:.3f} R/trade (avg loss = 1R)")
for p2 in [0.47, 0.50, 0.55, 0.60]:
    b2 = (E + 1 - p2) / p2
    pf2 = p2 * b2 / (1 - p2)
    print(f"to keep E={E:.3f} at win rate {p2:.2f}: avg win must be >= {b2:.3f}R (PF={pf2:.2f}); breakeven win rate at b={b:.2f} is {1/(1+b):.3f}")
for f in [0.8, 0.67, 0.6, 0.5]:
    print(f"keep fraction {f:.2f}: per-trade E must rise to {E/f:.3f}R (x{1/f:.2f}) to keep TOTAL profit at same size")

print("\n=== 7. Per-trade Sharpe, t-stat, MinTRL, DSR ===")
# two-point + dispersion model of trade R
sd_win = 1.5
EX2 = p * (b ** 2 + sd_win ** 2) + (1 - p) * 1.0
var = EX2 - E ** 2
sd = sqrt(var)
sr = E / sd
print(f"trade R sd ~ {sd:.3f} (wins sd {sd_win}R, losses -1R); per-trade SR = {sr:.3f}")
for n in [170, 340]:
    print(f"n={n}: t-stat of expectancy = {sr*sqrt(n):.2f}; 95% CI of E (normal approx) = [{E-1.96*sd/sqrt(n):.3f}, {E+1.96*sd/sqrt(n):.3f}] R")
# HLZ t>=3 thresholds for win rate vs fixed 0.42
for n in [170, 113, 100, 85, 57]:
    print(f"HLZ t=3 vs fixed 42%: n={n}: kept win rate must be >= {0.42 + 3*sqrt(0.42*0.58/n):.3f}; t=2: >= {0.42 + 2*sqrt(0.42*0.58/n):.3f}")

def psr(sr_hat, sr_star, T, skew, kurt):
    return stats.norm.cdf((sr_hat - sr_star) * sqrt(T - 1) / sqrt(1 - skew * sr_hat + (kurt - 1) / 4 * sr_hat ** 2))

def min_trl(sr_hat, sr_star, skew, kurt, conf=0.95):
    return 1 + (1 - skew * sr_hat + (kurt - 1) / 4 * sr_hat ** 2) * (Z(conf) / (sr_hat - sr_star)) ** 2

def exp_max_sr(N, var_sr):
    g = 0.5772156649
    return sqrt(var_sr) * ((1 - g) * Z(1 - 1 / N) + g * Z(1 - 1 / (N * e)))

skew, kurt = 1.5, 6.0
print(f"PSR(SR*=0) baseline T=170 skew={skew} kurt={kurt}: {psr(sr,0,170,skew,kurt):.3f}; T=340: {psr(sr,0,340,skew,kurt):.3f}")
print(f"MinTRL to show SR>0 at 95%: {min_trl(sr,0,skew,kurt):.0f} trades; normal returns: {min_trl(sr,0,0,3):.0f}")
for sr_new in [0.22, 0.25, 0.30]:
    print(f"MinTRL to show SR={sr_new} beats SR*={sr:.3f} at 95%: {min_trl(sr_new,sr,skew,kurt):.0f} trades")
print("Expected max per-trade SR among N null strategies, T=170 (sd of SR est ~ 1/sqrt(T)):")
for N in [5, 10, 20, 60, 100, 200]:
    em = exp_max_sr(N, 1 / 170)
    print(f"  N={N:4d}: E[max SR] = {em:.3f} (per trade) ; factor = {em*sqrt(170):.2f} sd")
# DSR examples: filtered variant
for N, vsr in [(10, 0.03**2), (60, 0.03**2), (60, 0.05**2), (200, 0.05**2)]:
    sr0 = exp_max_sr(N, vsr)
    for sr_best, T in [(0.25, 100), (0.30, 100), (0.30, 170)]:
        print(f"DSR: N={N}, sd(SR across trials)={sqrt(vsr):.2f}, SR0={sr0:.3f}; best SR={sr_best} T={T}: DSR={psr(sr_best, sr0, T, skew, kurt):.3f}")

print("\n=== 8. Effective number of trials N = rho + (1-rho) M ===")
for M, rho in [(60, 0.0), (60, 0.3), (60, 0.6), (60, 0.9)]:
    print(f"M={M}, avg corr={rho}: N_eff={rho + (1-rho)*M:.1f}")

print("\n=== 9. Bonferroni / Sidak per-test thresholds ===")
for m in [1, 5, 10, 20, 60, 120]:
    a = 0.05 / m
    print(f"m={m:4d}: alpha/m={a:.5f}, z (two-sided)={Z(1-a/2):.2f}, z (one-sided)={Z(1-a):.2f}")

print("\nC(16,8) =", comb(16, 8), "; C(10,5) =", comb(10, 5), "; C(8,4) =", comb(8, 4))
