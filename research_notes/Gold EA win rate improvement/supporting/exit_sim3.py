"""Combination rules aimed at a 55-60% per-position win rate, same engine/models as exit_sim2."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import exit_sim2 as S

COMBOS = [
    ("BASE (BE 1R, chand 4ATR)", dict(be=1.0)),
    ("Chandelier 5 ATR", dict(be=1.0, trail=5.0)),
    ("Chandelier 6 ATR", dict(be=1.0, trail=6.0)),
    ("P33% @1R +BE, chand 5", dict(be=1.0, part=(1.0, 0.33), trail=5.0)),
    ("P25% @0.75R +BE, chand 5", dict(be=1.0, part=(0.75, 0.25), trail=5.0)),
    ("P33% @0.75R +BE, chand 5", dict(be=1.0, part=(0.75, 0.33), trail=5.0)),
    ("P50% @1R +BE, chand 5", dict(be=1.0, part=(1.0, 0.5), trail=5.0)),
    ("P33% @1R +BE, chand 6", dict(be=1.0, part=(1.0, 0.33), trail=6.0)),
    ("BE @0.75R lock +0.1R, chand 5", dict(be=0.75, be_lock=0.10, trail=5.0)),
    ("BE @1R lock +0.2R, chand 4", dict(be=1.0, be_lock=0.20)),
]

if __name__ == "__main__":
    N = 12000
    S.fmt(S.run_model("RW", {}, N, 11, COMBOS), "RW (no edge): combinations, N=12000")
    S.fmt(S.run_model("TREND", {"mu": 0.02}, N, 11, COMBOS), "TREND drift 0.02 ATR/bar: combinations, N=12000")
    S.fmt(S.run_model("MIX", {"muT": 0.08}, N, 11, COMBOS), "MIX (30% trends 0.08 ATR/bar): combinations, N=12000")
