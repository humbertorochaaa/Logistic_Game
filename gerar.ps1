param(
    [string] $Godot = (Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'godotengine\Godot_v4.8-stable_win64_console.exe'),
    [string] $Modelo = "$env:APPDATA\Godot\export_templates\4.8.stable\windows_release_x86_64.exe",
    [switch] $RefazerArte
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Push-Location $root
$roaming = $env:APPDATA
$local = $env:LOCALAPPDATA
try {
    if (-not (Test-Path -LiteralPath $Godot -PathType Leaf)) { throw 'Informe o caminho do Godot 4.8 para Windows com -Godot.' }
    if (-not (Test-Path -LiteralPath $Modelo -PathType Leaf)) { throw 'Informe o modelo de exportação x64 para Windows com -Modelo.' }
    $editor = "$root\build\editor"
    $tpl = "$editor\editor_data\export_templates\4.8.stable"
    $dest = "$tpl\windows_release_x86_64.exe"
    $perfil = "$root\build\perfil"
    New-Item -ItemType Directory -Path $tpl,"$perfil\LogisticsEmpire","$root\build\0.6.0" -Force | Out-Null
    if (-not (Test-Path build\.gdignore)) { New-Item -Type File build\.gdignore | Out-Null }
    New-Item -Type File "$editor\_sc_" -Force | Out-Null
    $console = Split-Path -Leaf $Godot
    $gui = $Godot -replace '_console\.exe$','.exe'
    if ($gui -eq $Godot) { throw 'Use a variante _console.exe do editor.' }
    Copy-Item -LiteralPath $Godot,$gui -Destination $editor -Force
    Copy-Item -LiteralPath $Modelo -Destination $dest -Force
    $env:APPDATA = $perfil
    $env:LOCALAPPDATA = $perfil
    $csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    if ($RefazerArte) {
        $roslyn = Get-Item -Path 'C:\Program Files*\Microsoft Visual Studio\2022\*\MSBuild\Current\Bin\Roslyn\csc.exe' | Select-Object -First 1
        if (-not $roslyn) { throw 'A oficina de arte requer Roslyn do Visual Studio Build Tools 2022.' }
        $fontes = (Get-ChildItem tools\*.cs -Exclude Marca.cs).FullName
        & $roslyn.FullName /nologo /optimize+ /target:exe /out:build\oficina.exe /r:System.Drawing.dll $fontes
        if ($LASTEXITCODE -ne 0) { throw 'Erro ao compilar o gerador de sprites.' }
        & .\build\oficina.exe
        if ($LASTEXITCODE -ne 0) { throw 'Erro ao desenhar os sprites.' }
    }
    & $csc /nologo /out:build\editor\LogisticsEmpire.exe /win32icon:tools\Logistics.ico tools\Marca.cs
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao compilar os recursos.' }
    & .\build\editor\LogisticsEmpire.exe $dest
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao adicionar a marca ao modelo local.' }
    function Invoke-LogisticsGodot([string]$etapa,[string[]]$opcoes) {
        $arquivo = "$root\build\$etapa.log"
        & "$editor\$console" --headless --path $root --log-file $arquivo @opcoes
        if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $arquivo -Pattern '^ERROR:|SCRIPT ERROR:')) { throw "Erro na fase $etapa" }
    }
    if ($RefazerArte) { Invoke-LogisticsGodot "mecanismos" @("--script","res://tools/sprites5.gd") }
    Invoke-LogisticsGodot 'import' @('--import')
    Invoke-LogisticsGodot 'testes' @('--script','res://tests/fluxo.gd')
    Invoke-LogisticsGodot 'controles' @('--script','res://tests/controles.gd')
    foreach ($teste in 'mapa','ciclo','negocio','persistencia','filiais','carreira','inicio','interface4','modalidades','revisao','roteiros','continuidade','build5','guia5','patio5','cadeia','experiencia52','turno53','operacao54','rede60') {
        Invoke-LogisticsGodot $teste @('--quit-after','1150','--script',"res://tests/$teste.gd")
    }
    & "$editor\$console" --path $root --windowed --audio-driver Dummy --log-file "$root\build\telas.log" --quit-after 220 --script res://tests/telas.gd
    if ($LASTEXITCODE -ne 0 -or -not (Select-String -LiteralPath build\telas.log -Pattern 'Telas OK') -or (Select-String -LiteralPath build\telas.log -Pattern '^ERROR:|SCRIPT ERROR:')) { throw 'Erro nas telas' }
    foreach ($passo in 'filiais','carreira','inicio','interface4','modalidades','revisao','roteiros','continuidade','build5','guia5','patio5','cadeia','experiencia52','turno53','operacao54','rede60') {
        if (-not (Select-String -LiteralPath "build\$passo.log" -SimpleMatch ' | falhas 0')) { throw "Teste incompleto em $passo" }
    }
    $area = Join-Path "$root\build" ('export-' + [Guid]::NewGuid().ToString('N'))
    New-Item -Type Directory -Path $area | Out-Null
    Invoke-LogisticsGodot 'export' @('--export-release','Windows',"$area\LogisticsEmpire.exe")
    for ($tentativa = 1; $tentativa -le 8; $tentativa++) {
        try {
            Copy-Item -LiteralPath "$area\LogisticsEmpire.exe" -Destination "$root\build\0.6.0\LogisticsEmpire.exe" -Force
            break
        } catch [System.IO.IOException] {
            if ($tentativa -eq 8) { throw }
            Start-Sleep -Seconds 2
        }
    }
    Remove-Item -LiteralPath "$area\LogisticsEmpire.exe"
    Remove-Item -LiteralPath $area
    $jogo = Start-Process -FilePath "$root\build\0.6.0\LogisticsEmpire.exe" -WorkingDirectory "$root\build\0.6.0" -WindowStyle Hidden -ArgumentList @('--log-file',"`"$root\build\real.log`"",'--','--verificar') -PassThru -Wait
    if ($jogo.ExitCode -ne 0 -or (Select-String -LiteralPath build\real.log -Pattern '^ERROR:|SCRIPT ERROR:')) { throw 'Erro ao testar a build' }
    if (-not (Select-String -LiteralPath build\real.log -Pattern 'CAPTURA Progressao')) {throw 'Verificação gráfica incompleta'}
    & .\setup\empacotar_04.ps1 -Godot "$editor\$console"
    tar.exe -a -cf build\0.6.0\LogisticsEmpire_Godot.zip --exclude=setup/Godot/.godot --exclude=setup/Godot/pacote.bin --exclude=setup/Godot/resumo.txt .gitignore README.md project.godot export_presets.cfg inicio.tscn galpao.tscn gerar.ps1 art data src tests docs prototipo setup tools build/.gdignore
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao compactar os fontes' }
} finally {
    $env:APPDATA = $roaming
    $env:LOCALAPPDATA = $local
    Pop-Location
}



