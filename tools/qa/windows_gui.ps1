param(
    [Parameter(Mandatory=$true)][string]$Exe,
    [Parameter(Mandatory=$true)][string]$Out,
    [Parameter(Mandatory=$true)][string]$Sha
)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$Exe = (Resolve-Path $Exe).Path
$row = [ordered]@{id='win_gui_smoke';result='NÃO EXECUTADO';method='executável Windows com janela e teclado real';sha=$Sha;exe_sha256=(Get-FileHash $Exe -Algorithm SHA256).Hash.ToLower();evidence='win_gui_menu.png, win_gui_fullscreen.png, win_gui.log';desktop='';window_title='';problem='';seconds=0}
$clock=[Diagnostics.Stopwatch]::StartNew()
$p=$null
try {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class QAWindow {
 [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
 [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
 [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
 [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
 [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
}
'@
    if (-not [Environment]::UserInteractive -or [Diagnostics.Process]::GetCurrentProcess().SessionId -eq 0) { throw 'Sessão sem desktop interativo' }
    $screen=[Windows.Forms.Screen]::PrimaryScreen.Bounds
    $row.desktop="$($screen.Width)x$($screen.Height)"
    if ($screen.Width -lt 1000 -or $screen.Height -lt 620) { throw "Desktop $($row.desktop) abaixo do necessário para a janela mínima de 960x540" }
    # Este programa só deve rodar na VM descartável do CI, com APPDATA/LOCALAPPDATA isolados.
    $log=Join-Path $Out 'win_gui.log'
    $p=Start-Process -FilePath $Exe -ArgumentList "--windowed --resolution 960x540 --audio-driver Dummy --log-file `"$log`"" -PassThru
    $deadline=(Get-Date).AddSeconds(35)
    do {
        Start-Sleep -Milliseconds 500
        $p.Refresh()
        if ($p.HasExited) { $row.result='FALHOU'; throw "Executável terminou antes do menu: $($p.ExitCode)" }
        $h=$p.MainWindowHandle
    } until (($h -ne [IntPtr]::Zero -and [QAWindow]::IsWindowVisible($h)) -or (Get-Date) -gt $deadline)
    if ($h -eq [IntPtr]::Zero) { throw 'Janela não detectada no desktop' }
    [void][QAWindow]::SetForegroundWindow($h)
    Start-Sleep -Seconds 2
    if ([QAWindow]::GetForegroundWindow() -ne $h) { throw 'Não foi possível obter foco exclusivo da janela' }
    function Capture([string]$Name) {
        if ([QAWindow]::GetForegroundWindow() -ne $h) { throw 'Foco perdido durante a captura' }
        $r=New-Object QAWindow+RECT
        if (-not [QAWindow]::GetClientRect($h,[ref]$r)) { throw 'GetClientRect falhou' }
        $pos=New-Object QAWindow+POINT
        if (-not [QAWindow]::ClientToScreen($h,[ref]$pos)) { throw 'ClientToScreen falhou' }
        $w=$r.Right-$r.Left; $height=$r.Bottom-$r.Top
        $left=[Math]::Max($pos.X,$screen.Left)
        $top=[Math]::Max($pos.Y,$screen.Top)
        $right=[Math]::Min($pos.X+$w,$screen.Right)
        $bottom=[Math]::Min($pos.Y+$height,$screen.Bottom)
        # A API Win32 pode informar overscan de poucos pixels no fullscreen.
        # Capture somente a área visível e nunca aceite perda maior que 8 px por eixo.
        if ($w -lt 960 -or $height -lt 540 -or ($w-($right-$left)) -gt 8 -or ($height-($bottom-$top)) -gt 8 -or ($right-$left) -lt 950 -or ($bottom-$top) -lt 530) { throw "Área cliente ${w}x${height} fora da tela $($row.desktop)" }
        if ($w -ne ($right-$left) -or $height -ne ($bottom-$top)) { Write-Host "Captura recortada: ${w}x${height} -> $($right-$left)x$($bottom-$top)" }
        $w=$right-$left; $height=$bottom-$top
        $bmp=[Drawing.Bitmap]::new($w,$height)
        $graphics=[Drawing.Graphics]::FromImage($bmp)
        try {
            $graphics.CopyFromScreen($left,$top,0,0,$bmp.Size)
            $colors=[Collections.Generic.HashSet[int]]::new()
            for ($x=0;$x -lt $w;$x+=32) { for ($y=0;$y -lt $height;$y+=32) { [void]$colors.Add($bmp.GetPixel($x,$y).ToArgb()) } }
            if ($colors.Count -lt 12) { throw 'Captura vazia ou sem variação visual suficiente' }
            $bmp.Save((Join-Path $Out $Name),[Drawing.Imaging.ImageFormat]::Png)
        } finally { $graphics.Dispose(); $bmp.Dispose() }
        return "$w x $height"
    }
    $ready=(Get-Date).AddSeconds(20)
    do {
        $p.Refresh()
        if ($p.HasExited) { $row.result='FALHOU'; throw "Jogo terminou durante inicialização: $($p.ExitCode)" }
        if ($p.MainWindowTitle -match 'Logistics Empire.*Carreira.*Baixada Santista') { break }
        Start-Sleep -Milliseconds 500
    } until ((Get-Date) -gt $ready)
    $row.window_title=$p.MainWindowTitle
    $before=Capture 'win_gui_menu.png'
    [Windows.Forms.SendKeys]::SendWait('{F11}')
    Start-Sleep -Seconds 2
    $after=Capture 'win_gui_fullscreen.png'
    if ($before -eq $after) { throw 'Mudança de tamanho por F11 não observada; requer inspeção' }
    [Windows.Forms.SendKeys]::SendWait('{F11}')
    Start-Sleep -Seconds 1
    $p.Refresh()
    if ($p.HasExited) { $row.result='FALHOU'; throw 'Jogo encerrou durante o teste de teclado' }
    # Encerra a janela para que o log do Godot seja descarregado no disco.
    [void]$p.CloseMainWindow()
    if (-not $p.WaitForExit(5000)) { throw 'Jogo não encerrou normalmente ao fechar a janela' }
    if ($p.ExitCode -ne 0) { $row.result='FALHOU'; throw "Código de saída anormal: $($p.ExitCode)" }
    if ($row.window_title -notmatch 'Logistics Empire.*Carreira.*Baixada Santista') { throw "Título do menu não confirmado: $($row.window_title)" }
    if (-not (Test-Path $log) -or -not (Select-String -LiteralPath $log -Pattern 'CARREIRA.*Aguardando escolha' -Quiet)) {
        throw 'Capturas realizadas, mas marcador do menu não confirmado no log após encerramento'
    }
    $row.result='APROVADO'
    $row.problem="Smoke: menu real, capturas não vazias e mudança de tamanho ($before -> $after); NÃO valida carreira completa, mouse, instalação manual ou FPS."
} catch {
    $row.problem=$_.Exception.Message
} finally {
    if ($null -ne $p) {
        $p.Refresh()
        if (-not $p.HasExited) { [void]$p.CloseMainWindow(); if (-not $p.WaitForExit(5000)) { $p.Kill(); $p.WaitForExit() } }
        $p.Dispose()
    }
    $row.seconds=[Math]::Round($clock.Elapsed.TotalSeconds,2)
    $row | ConvertTo-Json -Depth 4 | Set-Content -Encoding utf8 (Join-Path $Out 'win_gui_smoke.json')
    Write-Host "GUI: $($row.result) - $($row.problem)"
}
