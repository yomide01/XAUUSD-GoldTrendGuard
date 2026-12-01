# Batch 9: daily trend-position sleeve, alone and combined with the v1.11 H1 sleeve.
# $10k, 1-minute OHLC + random delay, 2015-2026, 15% halt ON.
. "$PSScriptRoot\LabRunner.ps1"
$trend = @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.75 }
function Run($tag, $over) { $o = $trend.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -Exec -1 -From "2015.01.01" -Deposit 10000 -Over $o }
Run "d_alone_r1"   @{ InpLabADXD1Min = 999; InpDT = "true"; InpDTRisk = 1.0 }
Run "d_combo_r1"   @{ InpDT = "true"; InpDTRisk = 1.0 }
Run "d_combo_r15"  @{ InpDT = "true"; InpDTRisk = 1.5 }
Run "d_combo_r2"   @{ InpDT = "true"; InpDTRisk = 2.0 }
Run "d_combo_ls"   @{ InpDT = "true"; InpDTRisk = 1.0; InpDTLongOnly = "false" }
Run "d_combo_t4"   @{ InpDT = "true"; InpDTRisk = 1.0; InpDTStopATR = 4.0 }
