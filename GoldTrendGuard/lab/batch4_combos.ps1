# Batch 4: robustness of the daily-ADX filter + combinations with win-rate-raising exits.
. "$PSScriptRoot\LabRunner.ps1"
$F = "2015.01.01"; $T = "2026.11.27"
$base = @{ InpMaxDDPct = 0 }
function Run($tag, $over) { $o = $base.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -From $F -To $T -Over $o }

# threshold neighbourhood (a robust filter should not depend on one exact number)
Run "y_adx20"          @{ InpLabADXD1Min = 20 }
Run "y_adx26"          @{ InpLabADXD1Min = 26 }
# ADX filter + exits that raise the win rate
Run "y_adx_tbe05"      @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.5 }
Run "y_adx_tbe075"     @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.75 }
Run "y_adx_p05"        @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpLabPartialR = 0.5; InpLabPartialFrac = 0.5 }
Run "y_adx_p05noBE"    @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpLabPartialR = 0.5; InpLabPartialFrac = 0.5; InpLabPartialBE = "false" }
# ADX + tight-range filter
Run "y_adx_w"          @{ InpLabADXD1Min = 23; InpLabMaxWidth = 3.3 }
Run "y_adx_w_tbe05"    @{ InpLabADXD1Min = 23; InpLabMaxWidth = 3.3; InpLabTickBE = "true"; InpBreakevenR = 0.5 }
# ADX + session filter suggested by the session research (skip late-Asia lull 05:00-08:59 server)
Run "y_adx_skip58"     @{ InpLabADXD1Min = 23; InpLabSkipHours = "5,6,7,8" }
