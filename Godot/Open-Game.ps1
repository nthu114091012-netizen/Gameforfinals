$ErrorActionPreference = 'Stop'
$url = 'http://127.0.0.1:8788/'
$ready = $false
try { $null = Invoke-WebRequest -Uri $url -TimeoutSec 1 -UseBasicParsing; $ready = $true } catch {}

if (-not $ready) {
    $server = Join-Path $PSScriptRoot 'serve_game.ps1'
    try { Start-Process -FilePath 'powershell.exe' -WindowStyle Hidden -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"{0}"' -f $server)) } catch {}
    for ($i=0; $i -lt 24; $i++) {
        Start-Sleep -Milliseconds 250
        try { $null = Invoke-WebRequest -Uri $url -TimeoutSec 1 -UseBasicParsing; $ready = $true; break } catch {}
    }
}

if ($ready) {
    Start-Process $url
} else {
    $godot = 'C:\Godot\Godot_v4.7.2-stable_win64.exe'
    if (Test-Path -LiteralPath $godot) { Start-Process -FilePath $godot -ArgumentList @('--path',$PSScriptRoot) }
    else { throw 'The local web server and Godot desktop application are unavailable.' }
}
