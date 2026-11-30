# Batch 5: robustness of the leading candidate (ADX D1>=23 + channel width<=3.3 ATR + tick breakeven at 0.5R).
# Every parameter is moved to its neighbours; a real effect should degrade gracefully, not collapse.
. "$PSScriptRoot\LabRunner.ps1"
$F = "2015.01.01"; $T = "2026.11.27"
$cand = @{ InpMaxDDPct = 0; InpLabADXD1Min = 23; InpLabMaxWidth = 3.3; InpLabTickBE = "true"; InpBreakevenR = 0.5 }
function Run($tag, $over, $model = 1) { $o = $cand.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model $model -From $F -To $T -Over $o }

Run "z_w30"    @{ InpLabMaxWidth = 3.0 }
Run "z_w36"    @{ InpLabMaxWidth = 3.6 }
Run "z_w40"    @{ InpLabMaxWidth = 4.0 }
Run "z_a20"    @{ InpLabADXD1Min = 20 }
Run "z_a26"    @{ InpLabADXD1Min = 26 }
Run "z_be04"   @{ InpBreakevenR = 0.4 }
Run "z_be06"   @{ InpBreakevenR = 0.6 }
Run "z_be075"  @{ InpBreakevenR = 0.75 }
Run "z_tr3"    @{ InpTrailATR = 3.0 }
Run "z_tr5"    @{ InpTrailATR = 5.0 }
Run "z_don15"  @{ InpDonchian = 15 }
Run "z_don30"  @{ InpDonchian = 30 }
# tick-model sensitivity: same candidate with MT5 "Every tick" generation instead of 1-minute OHLC
Run "z_model0" @{} 0
