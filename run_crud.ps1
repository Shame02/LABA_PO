# JMeter load runs in console mode for several user counts.
# Run: powershell -ExecutionPolicy Bypass -File run_all.ps1
$jmeter   = "C:\jmeter\apache-jmeter-5.6.3\bin\jmeter.bat"
$app      = "C:\notable\notable-node-api-tutorial-master"
$template = Join-Path $PSScriptRoot "notable_crud.jmx"
$out      = Join-Path $PSScriptRoot "results"
New-Item -ItemType Directory -Force $out | Out-Null
Copy-Item (Join-Path $PSScriptRoot "reset_db.js") $app -Force

foreach ($t in 10, 25, 50, 100, 200, 400, 800) {
    Write-Host "=== Users: $t ==="
    Push-Location $app
    node reset_db.js
    Pop-Location

    $jmx  = Join-Path $out ("crud_plan_" + $t + ".jmx")
    $file = Join-Path $out ("crud_threads_" + $t + ".jtl")
    $log  = Join-Path $out ("crud_jmeter_" + $t + ".log")

    # Put the numbers directly into a copy of the plan
    $xml = Get-Content $template -Raw
    $xml = $xml.Replace('${__P(threads,10)}', [string]$t)
    $xml = $xml.Replace('${__P(rampup,5)}', '5')
    $xml = $xml.Replace('${__P(loops,10)}', '10')
    Set-Content -Path $jmx -Value $xml -Encoding ASCII

    if (Test-Path $file) { Remove-Item $file }
    & $jmeter -n -t $jmx -l $file -j $log
    if (Test-Path $file) {
        $rows = (Get-Content $file | Measure-Object -Line).Lines
        Write-Host ("Rows in result file: " + $rows)
    } else {
        Write-Host "Result file was not created"
    }
}
Write-Host ("Done. Results are in: " + $out)
