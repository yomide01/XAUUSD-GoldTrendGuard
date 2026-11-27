# Anchored walk-forward for GoldTrendGuard (run with the Headway terminal CLOSED).
# For each fold: optimise the 18-combo grid on the in-sample (IS) window with 1-minute OHLC,
# pick the top pass by the custom OnTester criterion, then test it ONCE on the unseen
# out-of-sample (OOS) window with real ticks + random delay.
$term = "C:\Program Files\Headway MT5 Terminal\terminal64.exe"
$data = "C:\Users\you\AppData\Roaming\MetaQuotes\Terminal\0A509A325471F5C180C55A7585ABD80D"
$out  = Join-Path $PSScriptRoot "walkforward"
New-Item -ItemType Directory -Force $out | Out-Null
$setDir = "$data\MQL5\Profiles\Tester"

$folds = @(
  @{ n=1; isFrom="2022.01.01"; isTo="2023.12.31"; oosFrom="2024.01.01"; oosTo="2024.12.31" },
  @{ n=2; isFrom="2022.01.01"; isTo="2024.12.31"; oosFrom="2025.01.01"; oosTo="2025.12.31" },
  @{ n=3; isFrom="2022.01.01"; isTo="2025.12.31"; oosFrom="2026.01.01"; oosTo="2026.11.20" }
)

function Invoke-Tester($iniText, $name) {
  $ini = Join-Path $out "$name.ini"
  Set-Content -Path $ini -Value $iniText -Encoding ASCII
  Start-Process $term -ArgumentList "/config:`"$ini`"" -Wait
}

function Get-Summary($htm) {
  $t = [IO.File]::ReadAllText($htm, [Text.Encoding]::Unicode) -replace '<[^>]+>',' ' -replace '&nbsp;',' ' -replace '\s+',' '
  $g = { param($re) if ($t -match $re) { $Matches[1] -replace ' ','' } else { 'n/a' } }
  [pscustomobject]@{
    NetProfit = & $g 'Total Net Profit: (-?[\d ]+\.\d+)'
    PF        = & $g 'Profit Factor: ([\d.]+)'
    RF        = & $g 'Recovery Factor: (-?[\d.]+)'
    EqDD      = & $g 'Equity Drawdown Relative: ([\d.]+%)'
    Trades    = & $g 'Total Trades: (\d+)'
    WinPct    = & $g 'Profit Trades \(% of total\): \d+ \(([\d.]+%)\)'
  }
}

$results = @()
foreach ($f in $folds) {
  $n = $f.n
  # --- 1. optimise on IS
  $optName = "WF${n}_IS_opt"
  Invoke-Tester @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuard.ex5
ExpertParameters=GTG_sens.set
Symbol=XAUUSD
Period=H1
Model=1
Optimization=1
OptimizationCriterion=6
FromDate=$($f.isFrom)
ToDate=$($f.isTo)
ForwardMode=0
Deposit=10000
Currency=USD
Leverage=500
Report=$optName
ReplaceReport=1
ShutdownTerminal=1
"@ $optName
  [xml]$x = Get-Content "$data\$optName.xml" -Raw
  $ns = New-Object Xml.XmlNamespaceManager($x.NameTable)
  $ns.AddNamespace("ss","urn:schemas-microsoft-com:office:spreadsheet")
  $rows = $x.SelectNodes("//ss:Worksheet/ss:Table/ss:Row",$ns)
  $hdr = @($rows[0].SelectNodes("ss:Cell/ss:Data",$ns) | % { $_.InnerText })
  $best = $rows | Select -Skip 1 | % { ,@($_.SelectNodes("ss:Cell/ss:Data",$ns) | % { $_.InnerText }) } |
          Sort-Object { [double]$_[[array]::IndexOf($hdr,'Result')] } -Descending | Select -First 1
  $don   = $best[[array]::IndexOf($hdr,'InpDonchian')]
  $trail = $best[[array]::IndexOf($hdr,'InpTrailATR')]
  $be    = $best[[array]::IndexOf($hdr,'InpBreakevenR')]
  Copy-Item "$data\$optName.xml" $out -Force

  # --- 2. single OOS test with chosen params, real ticks
  $setName = "GTG_WF$n.set"
  Set-Content "$setDir\$setName" -Encoding ASCII -Value @"
InpDonchian=$don
InpTrailATR=$trail
InpBreakevenR=$be
InpSLATR=2.5
InpRiskPct=0.5
InpMaxHoldBars=600
InpDailyLossPct=2.0
InpMaxDDPct=15.0
InpShowPanel=false
"@
  $oosName = "WF${n}_OOS"
  Invoke-Tester @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuard.ex5
ExpertParameters=$setName
Symbol=XAUUSD
Period=H1
Model=4
ExecutionMode=-1
Optimization=0
FromDate=$($f.oosFrom)
ToDate=$($f.oosTo)
ForwardMode=0
Deposit=10000
Currency=USD
Leverage=500
Report=$oosName
ReplaceReport=1
ShutdownTerminal=1
"@ $oosName
  Copy-Item "$data\$oosName*" $out -Force
  $s = Get-Summary "$data\$oosName.htm"
  $r = [pscustomobject]@{ Fold=$n; IS="$($f.isFrom)-$($f.isTo)"; OOS="$($f.oosFrom)-$($f.oosTo)";
        Donchian=$don; Trail=$trail; BE=$be; OOS_Net=$s.NetProfit; OOS_PF=$s.PF; OOS_RF=$s.RF;
        OOS_EqDD=$s.EqDD; OOS_Trades=$s.Trades; OOS_Win=$s.WinPct }
  $r | Format-List | Out-String | Write-Output
  $results += $r
}
$results | Export-Csv (Join-Path $out "walkforward_summary.csv") -NoTypeInformation
$results | Format-Table -AutoSize | Out-String -Width 250
