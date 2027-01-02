param([Parameter(Mandatory=$true)][string]$Exe,[Parameter(Mandatory=$true)][string]$Log)
$ErrorActionPreference="Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [Console]::OutputEncoding
$p=Start-Process -FilePath $Exe -ArgumentList "--headless --log-file `"$Log`" -- --verificar" -WindowStyle Hidden -PassThru
if (!$p.WaitForExit(100000)) { $p.Kill(); throw "Timeout do executável" }
Get-Content -LiteralPath $Log
if ($p.ExitCode -ne 0 -or (Select-String -LiteralPath $Log -Pattern 'ERROR:')) { throw "Falha do executável" }
if ($Exe.Contains("Setup")) {
    if (!(Select-String -LiteralPath $Log -SimpleMatch "Instalador OK")) { throw "Instalador não verificado" }
} else {
    if (!(Select-String -LiteralPath $Log -Pattern 'CENA Progressao.* [1-9][0-9]* XP') -or !(Select-String -LiteralPath $Log -SimpleMatch "Atlas offline OK")) { throw "Progressão ou atlas ausente" }
}
Write-Output "QA WINDOWS OK"
