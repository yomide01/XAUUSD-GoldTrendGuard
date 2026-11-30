# Batch 2: 20-year diagnostic on the Headway-Demo history (M1 OHLC model).
# Max-drawdown halt is switched off for research so every trade is recorded (the guard would stop the test early).
. "$PSScriptRoot\LabRunner.ps1"
Invoke-LabRun -Tag "diag20y" -Model 1 -From "2006.05.01" -To "2026.11.27" -Over @{ InpMaxDDPct = 0 }
