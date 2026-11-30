# Batch 1: sanity check (lab build must reproduce the known baseline) + diagnostic trade logs.
. "$PSScriptRoot\LabRunner.ps1"
# Known reference (sensitivity sweep, M1 OHLC, $10k, 2022.01.01-2026.11.20, 20/4/1): net 4484.63, 348 deals, PF 1.62
Invoke-LabRun -Tag "sanity10k" -Model 1 -To "2026.11.20" -Deposit 10000
Invoke-LabRun -Tag "base_m1"   -Model 1
Invoke-LabRun -Tag "diag_rt"   -Model 4
