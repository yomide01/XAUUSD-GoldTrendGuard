# Batch 8: v1.11 trend sleeve + candidate mean-reversion sleeves (trade only when daily ADX < 20).
# $10k, 0.5% risk per sleeve, 1-minute OHLC + random delay, 2015-2026, 15% halt ON (as shipped).
. "$PSScriptRoot\LabRunner.ps1"
$trend = @{ InpLabADXD1Min = 23; InpLabTickBE = "true"; InpBreakevenR = 0.75 }
function Run($tag, $over) { $o = $trend.Clone(); foreach ($k in $over.Keys) { $o[$k] = $over[$k] }; Invoke-LabRun -Tag $tag -Model 1 -Exec -1 -From "2015.01.01" -Deposit 10000 -Over $o }
# TF codes: H1=16385, H4=16388, D1=16408
Run "m_none"      @{}
Run "m_rsi_d1"    @{ InpMR = "true"; InpMRTF = 16408; InpMREntry = 0; InpMRExitMA = 5;  InpMRMaxBars = 5 }
Run "m_rsi_h4"    @{ InpMR = "true"; InpMRTF = 16388; InpMREntry = 0; InpMRExitMA = 5;  InpMRMaxBars = 6 }
Run "m_rsi_h1"    @{ InpMR = "true"; InpMRTF = 16385; InpMREntry = 0; InpMRRsiLo = 5; InpMRRsiHi = 95; InpMRExitMA = 5; InpMRMaxBars = 12 }
Run "m_bb_h4"     @{ InpMR = "true"; InpMRTF = 16388; InpMREntry = 1; InpMRExitMA = 20; InpMRMaxBars = 10 }
Run "m_bb_h1"     @{ InpMR = "true"; InpMRTF = 16385; InpMREntry = 1; InpMRExitMA = 20; InpMRMaxBars = 12 }
Run "m_rsi_d1_tr" @{ InpMR = "true"; InpMRTF = 16408; InpMREntry = 0; InpMRExitMA = 5;  InpMRMaxBars = 5; InpMRTrendMode = 1 }
Run "m_rsi_h4_tr" @{ InpMR = "true"; InpMRTF = 16388; InpMREntry = 0; InpMRExitMA = 5;  InpMRMaxBars = 6; InpMRTrendMode = 1 }
