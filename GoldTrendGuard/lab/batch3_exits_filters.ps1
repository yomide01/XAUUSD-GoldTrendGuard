# Batch 3: pre-registered exit-management and entry-filter experiments, 2015-2026, M1 OHLC, $100k.
# Max-drawdown halt off for research so every trade is recorded.
. "$PSScriptRoot\LabRunner.ps1"
$F = "2015.01.01"; $T = "2026.11.27"
$base = @{ InpMaxDDPct = 0 }
function Run($tag, $over) { $o = $base.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -From $F -To $T -Over $o }

Run "x_base"      @{}
# exits: breakeven checked every tick instead of once per H1 bar
Run "x_tbe10"     @{ InpLabTickBE = "true"; InpBreakevenR = 1.0 }
Run "x_tbe075"    @{ InpLabTickBE = "true"; InpBreakevenR = 0.75 }
Run "x_tbe05"     @{ InpLabTickBE = "true"; InpBreakevenR = 0.5 }
# exits: partial close + breakeven (tick BE at 1R stays on underneath)
Run "x_p05"       @{ InpLabTickBE = "true"; InpLabPartialR = 0.5;  InpLabPartialFrac = 0.5 }
Run "x_p075"      @{ InpLabTickBE = "true"; InpLabPartialR = 0.75; InpLabPartialFrac = 0.5 }
Run "x_p10"       @{ InpLabTickBE = "true"; InpLabPartialR = 1.0;  InpLabPartialFrac = 0.5 }
Run "x_p05_33"    @{ InpLabTickBE = "true"; InpLabPartialR = 0.5;  InpLabPartialFrac = 0.33 }
Run "x_p05_noBE"  @{ InpLabTickBE = "true"; InpLabPartialR = 0.5;  InpLabPartialFrac = 0.5; InpLabPartialBE = "false" }
# exits: time stop for trades that never get going
Run "x_ts10"      @{ InpLabTickBE = "true"; InpLabTimeStopBars = 10; InpLabTimeStopMinR = 0.3 }
# entries: filters suggested by the first diagnostic (consistent direction in every period)
Run "x_adxd1"     @{ InpLabADXD1Min = 23 }
Run "x_width"     @{ InpLabMaxWidth = 3.3 }
