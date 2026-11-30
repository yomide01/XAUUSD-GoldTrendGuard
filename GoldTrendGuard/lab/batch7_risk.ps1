# Batch 7: same strategy, different risk per trade, to compare v1.10 and v1.00 at similar drawdown.
. "$PSScriptRoot\LabRunner.ps1"
Invoke-ProdRun -Tag "new_r075" -Over @{ InpRiskPct = 0.75 }
Invoke-ProdRun -Tag "new_r100" -Over @{ InpRiskPct = 1.0 }
