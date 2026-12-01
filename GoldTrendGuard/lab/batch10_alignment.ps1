# Batch 10: user's request - daily and H1 trend must agree with the trade, faster daily direction, tighter stops.
# Shipped settings: v1.11 + 1% risk + 25% halt, $10k, 1-minute OHLC + random delay, 2015-2026.
. "$PSScriptRoot\LabRunner.ps1"
$ship = @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.75; InpRiskPct = 1.0; InpMaxDDPct = 25 }
function Run($tag, $over) { $o = $ship.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -Exec -1 -From "2015.01.01" -Deposit 10000 -Over $o }
Run "a_base"        @{}
Run "a_d1ema50"     @{ InpLabD1EMA = 50 }
Run "a_d1ema20"     @{ InpLabD1EMA = 20 }
Run "a_di"          @{ InpLabDIDir = "true" }
Run "a_h1ema50"     @{ InpLabH1EMA = 50 }
Run "a_h1ema200"    @{ InpLabH1EMA = 200 }
Run "a_d1e50_h1e50" @{ InpLabD1EMA = 50; InpLabH1EMA = 50 }
Run "a_di_h1e50"    @{ InpLabDIDir = "true"; InpLabH1EMA = 50 }
Run "a_sl15"        @{ InpSLATR = 1.5 }
Run "a_sl20"        @{ InpSLATR = 2.0 }
