# Batch 12: user requests - profit lock after breakeven, and pullback (retest) entries instead of buying the breakout bar.
# Shipped settings (ADX 23, tick BE 0.75R, 1% risk, 25% halt), $10k, 1-minute OHLC + random delay, 2015-2026.
. "$PSScriptRoot\LabRunner.ps1"
$ship = @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.75; InpRiskPct = 1.0; InpMaxDDPct = 25 }
function Run($tag, $over) { $o = $ship.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -Exec -1 -From "2015.01.01" -Deposit 10000 -Over $o }
Run "b_base"     @{}
Run "b_lock05"   @{ InpLabLockGap = 0.5 }
Run "b_lock075"  @{ InpLabLockGap = 0.75 }
Run "b_lock10"   @{ InpLabLockGap = 1.0 }
Run "b_lock15"   @{ InpLabLockGap = 1.5 }
Run "b_pb3"      @{ InpLabPBBars = 3 }
Run "b_pb6"      @{ InpLabPBBars = 6 }
Run "b_pb6_d02"  @{ InpLabPBBars = 6; InpLabPBDepth = 0.2 }
Run "b_pb12"     @{ InpLabPBBars = 12 }
