# Helper functions for GoldTrendGuardLab experiments (dot-source this file).
# Run only with the Headway terminal CLOSED: every test starts terminal64.exe /config.
$script:Term    = "C:\Program Files\Headway MT5 Terminal\terminal64.exe"
$script:Data    = "C:\Users\you\AppData\Roaming\MetaQuotes\Terminal\0A509A325471F5C180C55A7585ABD80D"
$script:Common  = "C:\Users\you\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
$script:RunsDir = Join-Path $PSScriptRoot "runs"
New-Item -ItemType Directory -Force $script:RunsDir | Out-Null

# Every input is written explicitly so the tester can never reuse a value from a previous run.
function Get-LabBase {
  [ordered]@{
    InpMagic=20261127; InpSignalTF=16385; InpDirection=0; InpComment="GTG"
    InpRiskPct=0.5; InpMaxLot=5.0; InpMaxMarginUse=30.0; InpDailyLossPct=2.0; InpMaxDDPct=15.0; InpMaxTradesPerDay=2
    InpRegimeMA=200; InpMomentumDays=50
    InpDonchian=20; InpATRPeriod=14; InpMinATRPoints=0
    InpSLATR=2.5; InpTrailATR=4.0; InpBreakevenR=1.0; InpTPR=0.0; InpExitOnRegimeFlip="true"; InpMaxHoldBars=600
    InpMaxSpreadPts=60; InpStartHour=1; InpEndHour=22; InpFridayFilter="true"; InpFridayCutHour=19; InpWeekendFlat="false"; InpWeekendFlatHour=21; InpSlippagePts=30; InpResetHalt="false"
    InpNewsFilter="true"; InpNewsBefore=30; InpNewsAfter=30; InpNewsCurrency="USD"
    InpShowPanel="false"; InpPanelX=12; InpPanelY=28
    InpLabLog="true"; InpLabTag="base"
    InpLabADXMin=0; InpLabADXD1Min=0; InpLabMaxExt=0; InpLabMinWidth=0; InpLabMaxWidth=0; InpLabMaxOver=0
    InpLabMaxBarRange=0; InpLabMinClosePos=0; InpLabH4Align="false"; InpLabMinATRRatio=0; InpLabMaxATRRatio=0
    InpLabSkipHours=""; InpLabSkipDays=""
    InpLabD1EMA=0; InpLabDIDir="false"; InpLabH1EMA=0; InpLabTickBE="false"; InpLabPartialR=0; InpLabPartialFrac=0.5; InpLabPartialBE="true"; InpLabTimeStopBars=0; InpLabTimeStopMinR=0.5; InpLabLockGap=0; InpLabPBBars=0; InpLabPBDepth=0
    InpMR="false"; InpMRTF=16388; InpMREntry=0; InpMRRsiLo=10; InpMRRsiHi=90; InpMRBBDev=2.0; InpMRExitMA=5; InpMRMaxBars=5
    InpMRStopATR=2.5; InpMRADXMax=20; InpMRTrendMode=0; InpMRRisk=0.5
    InpDT="false"; InpDTRisk=1.0; InpDTStopATR=3.0; InpDTLongOnly="true"
  }
}

function Get-ReportSummary($htm) {
  if (-not (Test-Path $htm)) { return $null }
  $t = [IO.File]::ReadAllText($htm, [Text.Encoding]::Unicode) -replace '<[^>]+>',' ' -replace '&nbsp;',' ' -replace '\s+',' '
  $g = { param($re) if ($t -match $re) { $Matches[1] -replace ' ','' } else { 'n/a' } }
  [pscustomobject]@{
    Net = & $g 'Total Net Profit: (-?[\d ]+\.\d+)'; PF = & $g 'Profit Factor: ([\d.]+)'
    RF = & $g 'Recovery Factor: (-?[\d.]+)'; EqDD = & $g 'Equity Drawdown Relative: ([\d.]+%)'
    Deals = & $g 'Total Trades: (\d+)'; DealWin = & $g 'Profit Trades \(% of total\): \d+ \(([\d.]+%)\)'
  }
}

# Every input of the PRODUCTION EA (GoldTrendGuard.ex5 v1.10) with its default.
function Get-ProdBase {
  [ordered]@{
    InpMagic=20261127; InpSignalTF=16385; InpDirection=0; InpComment="GTG"
    InpRiskPct=0.5; InpMaxLot=5.0; InpMaxMarginUse=30.0; InpDailyLossPct=2.0; InpMaxDDPct=15.0; InpMaxTradesPerDay=2
    InpRegimeMA=200; InpMomentumDays=50; InpMinDailyADX=23
    InpDonchian=20; InpATRPeriod=14; InpMinATRPoints=0; InpMaxRangeATR=3.3
    InpSLATR=2.5; InpTrailATR=4.0; InpBreakevenR=0.5; InpLockGapR=1.5; InpPullbackBars=0; InpTPR=0.0; InpExitOnRegimeFlip="true"; InpMaxHoldBars=600
    InpMaxSpreadPts=60; InpStartHour=1; InpEndHour=22; InpFridayFilter="true"; InpFridayCutHour=19; InpWeekendFlat="false"; InpWeekendFlatHour=21; InpSlippagePts=30; InpResetHalt="false"
    InpNewsFilter="true"; InpNewsBefore=30; InpNewsAfter=30; InpNewsCurrency="USD"
    InpShowPanel="false"; InpPanelX=12; InpPanelY=28; InpChartColors="false"; InpWatermark="false"
  }
}

# Run one single test of the PRODUCTION EA and return the MT5 report summary.
function Invoke-ProdRun {
  param([string]$Tag, [hashtable]$Over = @{}, [int]$Model = 1, [string]$From = "2015.01.01",
        [string]$To = "2026.11.27", [int]$Deposit = 10000, [int]$Exec = -1, [int]$Visual = 0, [switch]$NoWait)
  $p = Get-ProdBase
  # v1.11 shipped defaults (Get-ProdBase still lists the v1.10 values)
  $p["InpMaxRangeATR"] = 0; $p["InpBreakevenR"] = 0.75; $p["InpRiskPct"] = 1.0; $p["InpMaxDDPct"] = 25
  if ($Visual) { $p["InpShowPanel"] = "true" }
  foreach ($k in $Over.Keys) { $p[$k] = $Over[$k] }
  $setName = "GTGProd_$Tag.set"
  ($p.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) | Set-Content "$script:Data\MQL5\Profiles\Tester\$setName" -Encoding ASCII
  $rep = "GTGProd_$Tag"
  $ini = Join-Path $script:RunsDir "$rep.ini"
  @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuard.ex5
ExpertParameters=$setName
Symbol=XAUUSD
Period=H1
Model=$Model
ExecutionMode=$Exec
Optimization=0
FromDate=$From
ToDate=$To
ForwardMode=0
Deposit=$Deposit
Currency=USD
Leverage=500
Report=$rep
ReplaceReport=1
ShutdownTerminal=1
Visual=$Visual
"@ | Set-Content $ini -Encoding ASCII
  if ($NoWait) { Start-Process $script:Term -ArgumentList "/config:`"$ini`""; return "started $rep" }
  Start-Process $script:Term -ArgumentList "/config:`"$ini`"" -Wait
  Copy-Item "$script:Data\$rep.htm" $script:RunsDir -Force -ErrorAction SilentlyContinue
  $s = Get-ReportSummary "$script:Data\$rep.htm"
  "{0,-16} net {1,10}  PF {2,5}  RF {3,6}  eqDD {4,7}  trades {5,4}  win {6}" -f $Tag, $s.Net, $s.PF, $s.RF, $s.EqDD, $s.Deals, $s.DealWin
}

# Run one single test of the lab EA. $over = hashtable of input overrides.
function Invoke-LabRun {
  param([string]$Tag, [hashtable]$Over = @{}, [int]$Model = 1, [string]$From = "2022.01.01",
        [string]$To = "2026.11.27", [int]$Deposit = 100000, [int]$Exec = 0)
  $p = Get-LabBase
  foreach ($k in $Over.Keys) { $p[$k] = $Over[$k] }
  $p["InpLabTag"] = $Tag
  $setName = "GTGLab_$Tag.set"
  ($p.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) | Set-Content "$script:Data\MQL5\Profiles\Tester\$setName" -Encoding ASCII
  $rep = "GTGLab_$Tag"
  $ini = Join-Path $script:RunsDir "$rep.ini"
  @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuardLab.ex5
ExpertParameters=$setName
Symbol=XAUUSD
Period=H1
Model=$Model
ExecutionMode=$Exec
Optimization=0
FromDate=$From
ToDate=$To
ForwardMode=0
Deposit=$Deposit
Currency=USD
Leverage=500
Report=$rep
ReplaceReport=1
ShutdownTerminal=1
Visual=0
"@ | Set-Content $ini -Encoding ASCII
  Start-Process $script:Term -ArgumentList "/config:`"$ini`"" -Wait
  Copy-Item "$script:Data\$rep.htm" $script:RunsDir -Force -ErrorAction SilentlyContinue
  Copy-Item "$script:Common\GTG_trades_$Tag.csv" $script:RunsDir -Force -ErrorAction SilentlyContinue
  $s = Get-ReportSummary "$script:Data\$rep.htm"
  "{0,-22} net {1,10}  PF {2,5}  RF {3,6}  eqDD {4,7}  deals {5,4}  dealWin {6}" -f $Tag, $s.Net, $s.PF, $s.RF, $s.EqDD, $s.Deals, $s.DealWin
}
