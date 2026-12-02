# Batch 11: real-tick validation of the shipped EA (v1.11, 1% risk, 25% halt) on Headway-Real ticks (available from 2023.06).
#  IS  = 2023.06.01-2025.06.30 with current defaults
#  OOS = 2025.07.01-2026.11.27 with current defaults
#  WF  = rolling 12-month optimisation (Donchian x Min Daily ADX), then a single real-tick test on the next 6 months.
. "$PSScriptRoot\LabRunner.ps1"
"== in-sample / out-of-sample (real ticks, random delay, `$10k)"
Invoke-ProdRun -Tag "RT_IS"  -Model 4 -From "2023.06.01" -To "2025.06.30"
Invoke-ProdRun -Tag "RT_OOS" -Model 4 -From "2025.07.01" -To "2026.11.27"
Invoke-ProdRun -Tag "RT_ALL" -Model 4 -From "2023.06.01" -To "2026.11.27"

function Invoke-ProdOpt($tag, $from, $to) {
  $p = Get-ProdBase
  $p["InpMaxRangeATR"] = 0; $p["InpBreakevenR"] = 0.75; $p["InpRiskPct"] = 1.0; $p["InpMaxDDPct"] = 25
  $lines = $p.GetEnumerator() | % { "$($_.Key)=$($_.Value)" }
  $lines = $lines | % { if ($_ -like "InpDonchian=*") { "InpDonchian=20||15||5||30||Y" } elseif ($_ -like "InpMinDailyADX=*") { "InpMinDailyADX=23||20||3||26||Y" } else { $_ } }
  $lines | Set-Content "$script:Data\MQL5\Profiles\Tester\GTGOpt_$tag.set" -Encoding ASCII
  $ini = Join-Path $script:RunsDir "GTGOpt_$tag.ini"
  @"
[Tester]
Expert=GoldTrendGuard\GoldTrendGuard.ex5
ExpertParameters=GTGOpt_$tag.set
Symbol=XAUUSD
Period=H1
Model=4
Optimization=1
OptimizationCriterion=6
FromDate=$from
ToDate=$to
Deposit=10000
Currency=USD
Leverage=500
Report=GTGOpt_$tag
ReplaceReport=1
ShutdownTerminal=1
"@ | Set-Content $ini -Encoding ASCII
  Start-Process $script:Term -ArgumentList "/config:`"$ini`"" -Wait
  [xml]$x = Get-Content "$script:Data\GTGOpt_$tag.xml" -Raw
  $ns = New-Object Xml.XmlNamespaceManager($x.NameTable); $ns.AddNamespace("ss","urn:schemas-microsoft-com:office:spreadsheet")
  $rows = $x.SelectNodes("//ss:Worksheet/ss:Table/ss:Row",$ns)
  $hdr = @($rows[0].SelectNodes("ss:Cell/ss:Data",$ns) | % { $_.InnerText })
  $best = $rows | Select -Skip 1 | % { ,@($_.SelectNodes("ss:Cell/ss:Data",$ns) | % { $_.InnerText }) } | Sort-Object { [double]$_[[array]::IndexOf($hdr,'Result')] } -Descending | Select -First 1
  @{ Don = $best[[array]::IndexOf($hdr,'InpDonchian')]; Adx = $best[[array]::IndexOf($hdr,'InpMinDailyADX')] }
}

"== walk-forward (optimise 12 months, test next 6 months, real ticks)"
$folds = @( @("WF1","2023.07.01","2024.06.30","2024.07.01","2024.12.31"), @("WF2","2024.01.01","2024.12.31","2025.01.01","2025.06.30"),
            @("WF3","2024.07.01","2025.06.30","2025.07.01","2025.12.31"), @("WF4","2025.01.01","2025.12.31","2026.01.01","2026.11.27") )
foreach ($f in $folds) {
  $b = Invoke-ProdOpt $f[0] $f[1] $f[2]
  "$($f[0]) chosen on $($f[1])-$($f[2]): Donchian $($b.Don), Min Daily ADX $($b.Adx)"
  Invoke-ProdRun -Tag "RT_$($f[0])" -Model 4 -From $f[3] -To $f[4] -Over @{ InpDonchian = $b.Don; InpMinDailyADX = $b.Adx }
  Invoke-ProdRun -Tag "RT_$($f[0])_def" -Model 4 -From $f[3] -To $f[4]
}
