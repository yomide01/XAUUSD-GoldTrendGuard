# Batch 13: profit lock + pullback entry together, with neighbouring settings (robustness).
. "$PSScriptRoot\LabRunner.ps1"
$ship = @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.75; InpRiskPct = 1.0; InpMaxDDPct = 25 }
function Run($tag, $over) { $o = $ship.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -Exec -1 -From "2015.01.01" -Deposit 10000 -Over $o }
Run "c_l15_p12"  @{ InpLabLockGap = 1.5;  InpLabPBBars = 12 }
Run "c_l125_p12" @{ InpLabLockGap = 1.25; InpLabPBBars = 12 }
Run "c_l20_p12"  @{ InpLabLockGap = 2.0;  InpLabPBBars = 12 }
Run "c_l15_p9"   @{ InpLabLockGap = 1.5;  InpLabPBBars = 9 }
Run "c_l15_p18"  @{ InpLabLockGap = 1.5;  InpLabPBBars = 18 }
Run "c_l15_p24"  @{ InpLabLockGap = 1.5;  InpLabPBBars = 24 }
