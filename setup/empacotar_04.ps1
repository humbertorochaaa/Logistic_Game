param([Parameter(Mandatory=$true)][string]$Godot)
$ErrorActionPreference='Stop'
$raiz=Split-Path -Parent $PSScriptRoot
$build=Join-Path $raiz 'build\0.6.0'
$palco=Join-Path $raiz ('build\setup-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $palco | Out-Null
Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Godot') -File |
    Where-Object { $_.Name -notin 'pacote.bin','resumo.txt' } |
    Copy-Item -Destination $palco
Add-Type -AssemblyName System.IO.Compression.FileSystem
$mapa=[ordered]@{'LogisticsEmpire.exe'=(Join-Path $build 'LogisticsEmpire.exe')}
foreach($doc in (Get-ChildItem -LiteralPath (Join-Path $raiz 'docs') -Filter '*.md')){
    $mapa['docs/'+$doc.Name]=$doc.FullName
}
$hashes=@{}
$zip=[IO.Compression.ZipFile]::Open((Join-Path $palco 'pacote.bin'),[IO.Compression.ZipArchiveMode]::Create)
try {
    foreach($par in $mapa.GetEnumerator()){
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$par.Value,$par.Key,[IO.Compression.CompressionLevel]::Optimal) | Out-Null
        $hashes[$par.Key]=(Get-FileHash -LiteralPath $par.Value -Algorithm SHA256).Hash.ToLowerInvariant()
    }
} finally { $zip.Dispose() }
$hashes | ConvertTo-Json -Compress | Set-Content -LiteralPath (Join-Path $palco 'resumo.txt') -Encoding Ascii
& $Godot --headless --path $palco --import
if ($LASTEXITCODE -ne 0){throw 'Falha ao importar o instalador'}
$destino=Join-Path $build 'LogisticsEmpire_Setup.exe'
& $Godot --headless --path $palco --export-release Windows $destino
if ($LASTEXITCODE -ne 0){throw 'Falha na exportação do instalador'}
$log=Join-Path $build 'teste_instalador.log'
$arg='--headless --log-file "'+$log+'" -- --verificar'
$teste=Start-Process -FilePath $destino -WorkingDirectory $build -WindowStyle Hidden -ArgumentList $arg -Wait -PassThru
if ($teste.ExitCode -ne 0 -or -not (Select-String -LiteralPath $log -SimpleMatch 'Instalador OK')){throw 'Falha ao verificar instalador'}
Get-Content -LiteralPath $log

