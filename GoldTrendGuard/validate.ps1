# Full re-validation of GoldTrendGuard (run with the Headway terminal CLOSED).
#  A. Full-period backtest with the current default inputs
#  B. Single in-sample / out-of-sample split (parameters chosen on IS only)
#  C. Anchored walk-forward  (IS grows, OOS = next year)
#  D. Rolling walk-forward   (IS = previous 2 years only, OOS = next year)
# Optimisation: 18-combo grid (GTG_sens.set), 1-minute OHLC, custom OnTester criterion.
# Every OOS / final test: real ticks + random execution delay, $10k, 0.5% risk.
$term = "C:\Program Files\Headway MT5 Terminal\terminal64.exe"
$data = "C:\Users\you\AppData\Roaming\MetaQuotes\Terminal\0A509A325471F5C180C55A7585ABD80D"
$out  = Join-Path $PSScriptRoot "validation"
New-Item -ItemType Directory -Force $out | Out-Null
$setDir = "$data\MQL5\Profiles\Tester"
$END = "2026.11.27"

function Invoke-Tester($iniText, $name) {
  $ini = Join-Path $out "$name.ini"
  Set-Content -Path $ini -Value $iniText -Encoding ASCII
  Start-Process $term -ArgumentList "/config:`"$ini`"" -Wait
}

function Get-Summary($htm) {
  if (-not (Test-Path $htm)) { return $null }
  $t = [IO.File]::ReadAllText($htm, [Text.Encoding]::Unicode) -replace '<[^>]+>',' ' -replace '&nbsp;',' ' -replace '\s+',' '
  $g = { param($re) if ($t -match $re) { $Matches[1] -replace ' ','' } else { 'n/a' } }
  [pscustomobject]@{
    Net    = & $g 'Total Net Profit: (-?[\d ]+\.\d+)'
    PF     = & $g 'Profit Factor: ([\d.]+)'
    RF     = & $g 'Recovery Factor: (-?[\d.]+)'
    EqDD   = & $g 'Equity Drawdown Relative: ([\d.]+%)'
    Trades = & $g 'Total Trades: (\d+)'
    Win    = & $g 'Profit Trades \(% of total\): \d+ \(([\d.]+%)\)'
    Sharpe = & $g 'Sharpe Ratio: (-?[\d.]+)'
  }
}

function Write-Set($name, $don, $trail, $be) {
  Set-Content "$setDir\$name" -Encoding ASCII -Value @"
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
}

function Invoke-Test($label, $set, $from, $to) {
  $name = "VAL_$label"
  Invoke-Tester @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuard.ex5
ExpertParameters=$set
Symbol=XAUUSD
Period=H1
Model=4
ExecutionMode=-1
Optimization=0
FromDate=$from
ToDate=$to
ForwardMode=0
Deposit=10000
Currency=USD
Leverage=500
Report=$name
ReplaceReport=1
ShutdownTerminal=1
"@ $name
  Copy-Item "$data\$name*" $out -Force -ErrorAction SilentlyContinue
  Get-Summary "$data\$name.htm"
}

function Invoke-Opt($label, $from, $to) {
  $name = "VAL_${label}_opt"
  Invoke-Tester @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuard.ex5
ExpertParameters=GTG_sens.set
Symbol=XAUUSD
Period=H1
Model=1
Optimization=1
OptimizationCriterion=6
FromDate=$from
ToDate=$to
ForwardMode=0
Deposit=10000
Currency=USD
Leverage=500
Report=$name
ReplaceReport=1
ShutdownTerminal=1
"@ $name
  Copy-Item "$data\$name.xml" $out -Force
  [xml]$x = Get-Content "$data\$name.xml" -Raw
  $ns = New-Object Xml.XmlNamespaceManager($x.NameTable)
  $ns.AddNamespace("ss","urn:schemas-microsoft-com:office:spreadsheet")
  $rows = $x.SelectNodes("//ss:Worksheet/ss:Table/ss:Row",$ns)
  $hdr = @($rows[0].SelectNodes("ss:Cell/ss:Data",$ns) | % { $_.InnerText })
  $all = @($rows | Select -Skip 1 | % { ,@($_.SelectNodes("ss:Cell/ss:Data",$ns) | % { $_.InnerText }) })
  $profitable = @($all | ? { [double]$_[[array]::IndexOf($hdr,'Profit')] -gt 0 }).Count
  $best = $all | Sort-Object { [double]$_[[array]::IndexOf($hdr,'Result')] } -Descending | Select -First 1
  [pscustomobject]@{
    Don = $best[[array]::IndexOf($hdr,'InpDonchian')]
    Trail = $best[[array]::IndexOf($hdr,'InpTrailATR')]
    BE = $best[[array]::IndexOf($hdr,'InpBreakevenR')]
    ProfitableCombos = "$profitable/$($all.Count)"
  }
}

$rows = @()
function Add-Row($test, $period, $params, $s, $extra) {
  $script:rows += [pscustomobject]@{ Test=$test; Period=$period; Params=$params; Net=$s.Net; PF=$s.PF; RF=$s.RF;
    EqDD=$s.EqDD; Trades=$s.Trades; Win=$s.Win; Sharpe=$s.Sharpe; Note=$extra }
  $script:rows[-1] | Format-List | Out-String | Write-Output
}

# A. full period, current defaults (20/4/1)
Write-Set "GTG_val_default.set" 20 4.0 1.0
Add-Row "A Full period (defaults)" "2022.01.01-$END" "20/4/1" (Invoke-Test "A_full" "GTG_val_default.set" "2022.01.01" $END) "in-sample for these params"

# B. single split
$o = Invoke-Opt "B_IS" "2022.01.01" "2024.06.30"
Write-Set "GTG_val_B.set" $o.Don $o.Trail $o.BE
Add-Row "B Split OOS" "2024.07.01-$END" "$($o.Don)/$($o.Trail)/$($o.BE)" (Invoke-Test "B_OOS" "GTG_val_B.set" "2024.07.01" $END) "chosen on 2022.01-2024.06; IS profitable combos $($o.ProfitableCombos)"

# C. anchored walk-forward, D. rolling walk-forward
$folds = @(
  @{ y="2024"; oosF="2024.01.01"; oosT="2024.12.31"; ancF="2022.01.01"; rolF="2022.01.01"; isT="2023.12.31" },
  @{ y="2025"; oosF="2025.01.01"; oosT="2025.12.31"; ancF="2022.01.01"; rolF="2023.01.01"; isT="2024.12.31" },
  @{ y="2026"; oosF="2026.01.01"; oosT=$END;        ancF="2022.01.01"; rolF="2024.01.01"; isT="2025.12.31" }
)
foreach ($f in $folds) {
  foreach ($mode in @(@{k="C"; n="Anchored"; from=$f.ancF}, @{k="D"; n="Rolling"; from=$f.rolF})) {
    $o = Invoke-Opt "$($mode.k)_$($f.y)_IS" $mode.from $f.isT
    $set = "GTG_val_$($mode.k)_$($f.y).set"
    Write-Set $set $o.Don $o.Trail $o.BE
    Add-Row "$($mode.k) $($mode.n) WF OOS $($f.y)" "$($f.oosF)-$($f.oosT)" "$($o.Don)/$($o.Trail)/$($o.BE)" `
      (Invoke-Test "$($mode.k)_$($f.y)_OOS" $set $f.oosF $f.oosT) "IS $($mode.from)-$($f.isT); IS profitable combos $($o.ProfitableCombos)"
  }
}

$rows | Export-Csv (Join-Path $out "validation_summary.csv") -NoTypeInformation
$rows | Format-Table Test,Period,Params,Net,PF,RF,EqDD,Trades,Win,Sharpe -AutoSize | Out-String -Width 250
