# Batch 6: final validation of the PRODUCTION EA v1.10 on Headway-Demo history (M1 OHLC + random execution delay, $10k).
# "old" = v1.10 with the new filters switched off and breakeven back at 1R (= the v1.00 strategy, plus the tick-breakeven fix).
# Max-drawdown halt off in both so whole periods are measured; production default (15%) is reported separately.
. "$PSScriptRoot\LabRunner.ps1"
$old = @{ InpMinDailyADX = 0; InpMaxRangeATR = 0; InpBreakevenR = 1.0; InpMaxDDPct = 0 }
$new = @{ InpMaxDDPct = 0 }
$periods = @( @("full", "2015.01.01", "2026.11.27"), @("S1518", "2015.01.01", "2018.12.31"),
              @("V1921", "2019.01.01", "2021.12.31"), @("C2226", "2022.01.01", "2026.11.27") )
foreach ($p in $periods) {
  Invoke-ProdRun -Tag "old_$($p[0])" -Over $old -From $p[1] -To $p[2]
  Invoke-ProdRun -Tag "new_$($p[0])" -Over $new -From $p[1] -To $p[2]
}
# production defaults exactly as shipped (15% max-drawdown halt on), full period
Invoke-ProdRun -Tag "ship_full" -From "2015.01.01" -To "2026.11.27"
