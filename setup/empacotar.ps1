$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    $opcoes = '/nologo','/target:winexe','/platform:x64','/optimize+','/win32icon:tools\Logistics.ico','/r:System.IO.Compression.dll','/r:System.IO.Compression.FileSystem.dll'
    & $csc @opcoes /define:REMOVER /out:build\0.5.1\Remover.exe setup\Instalador.cs
    if ($LASTEXITCODE -ne 0) { throw 'Falha no removedor' }
    $hashJogo = (Get-FileHash -LiteralPath build\0.5.1\LogisticsEmpire.exe -Algorithm SHA256).Hash
    ('static class Assinatura { internal const string SHA = "' + $hashJogo + '"; }') | Set-Content -Encoding ASCII -LiteralPath build\0.5.1\Assinatura.cs
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $fs = [IO.File]::Create("$root\build\0.5.1\Jogo.zip")
    $zip = [IO.Compression.ZipArchive]::new($fs,[IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach($nome in @('LogisticsEmpire.exe','Remover.exe')) {
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,"$root\build\0.5.1\$nome",$nome,[IO.Compression.CompressionLevel]::Optimal) | Out-Null
        }
        foreach($nome in @('lore','jogar','tecnica','animacoes','arte','geografia','legislacao','economia','testes','historico')) {
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,"$root\docs\$nome.md","docs/$nome.md") | Out-Null
        }
    } finally { $zip.Dispose(); $fs.Dispose() }
    & $csc @opcoes /out:build\0.5.1\LogisticsEmpire_Setup.exe /resource:build\0.5.1\Jogo.zip,Jogo.zip /resource:build\0.5.1\Terminal.png,Terminal.png setup\Instalador.cs build\0.5.1\Assinatura.cs
    if ($LASTEXITCODE -ne 0) { throw 'Falha no instalador' }
    $confere = Start-Process -FilePath "$root\build\0.5.1\LogisticsEmpire_Setup.exe" -WorkingDirectory "$root\build\0.5.1" -ArgumentList '--verificar' -PassThru -WindowStyle Hidden -Wait
    Get-Content -LiteralPath 'build\0.5.1\teste_instalador.log'
    if ($confere.ExitCode -ne 0) { throw 'Falha na verificação do instalador' }
    Get-Item build\0.5.1\LogisticsEmpire.exe,build\0.5.1\LogisticsEmpire_Setup.exe | Select-Object Name,Length
} finally { Pop-Location }

